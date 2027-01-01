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

#line 15 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Length_202fffd5a2e1c595(unsigned long long value);

#line 10 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(unsigned long long value);

#line 8 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(unsigned int value);

#line 285 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Begun_5a5194c4d892c6fa(long long* pass, long long* running);

#line 44 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Bits_096528a7d237b0f9(int width);

#line 274 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Built_3fe3ef490ada8f33(unsigned int* a, unsigned int* b, int slot, unsigned int sumA, unsigned int sumB, long long products, long long* pass);

#line 316 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Correlation_f417a74ee02ec46f(long long* totals, int width);

#line 117 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(int left, int right);

#line 257 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distances_719c26dd4bb5f4a3(int* q, int* r, int slot, int from, int to, unsigned int* sumA, unsigned int* sumB);

#line 180 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Enter_7e388025be643d0d(int* q, int* r, unsigned int* a, unsigned int* b, int slot, int newX, int newY, int oldX, int oldY);

#line 59 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(unsigned long long pattern);

#line 126 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Extremes_494ab2a57450f3ec(float* x, float* y, int first, int from, int step, int width, float* extremes);

#line 158 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Lanes_ece008f7a8a29314(int blockSize);

#line 332 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(unsigned long long square, unsigned long long twice, long long pairs, long long low, long long high, unsigned long long first, unsigned long long second);

#line 293 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moments_7d5091d6a1549baa(int width, long long* running, long long* pass, long long* totals);

#line 244 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Place_13b3f5afa0862d1c(float* x, float* y, int row, int slot, int exponentX, int exponentY, int* q, int* r, long long* running);

#line 206 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Products_9fc41f789c63b40d(long long* pass, unsigned int a, unsigned int b);

#line 87 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(float value, int exponent);

#line 173 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_ScratchValues_c0017f4fb8193d2b(long long width, int blockSize);

#line 223 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slid_91982324f5857267(
    unsigned int* a,
    unsigned int* b,
    int slot,
    long long newX,
    long long newY,
    long long oldX,
    long long oldY,
    unsigned int goneA,
    unsigned int goneB,
    long long* pass,
    long long* running);

#line 189 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slot_919e1724f589c9b1(int* q, int* r, unsigned int* a, unsigned int* b, int slot, int newX, int newY, int oldX, int oldY, long long* pass);

#line 165 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slots_f96b15cd3921d4a6(long long width, int blockSize);

#line 213 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Split_1c3461f13244ede3(long long* pass, int place, unsigned long long product);

#line 68 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(float low, float high, int bits);

#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Units_0b382cb50ce7e39c(float* extremes, int bits, int* exponentX, int* exponentY);

#line 341 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Wide_cd5bf30253fea7aa(unsigned long long low, long long high);

#line 78 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(float value);

#line 7 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(bool lastPresent, int width, int count, int maxMissing);

#line 310 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_After_d7b3e01ac0e72549(unsigned long long* words, int* counts, int capacity, int member, int step, int place);

#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Before_1788737137ec6d9e(unsigned long long* words, int* counts, int capacity, int member, int step, int place);

#line 322 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float median,
    int* cursor);

#line 291 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(float value, float median);

#line 270 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(unsigned long long* words, int* counts, int capacity, float* sorted, int width);

#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_GroupRows_046a0de07462e6e1(long long width, long long lanes);

#line 223 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(unsigned long long* words, int capacity, float* sorted, int rank, int width, float probability);

#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(float value, int position);

#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_LastRank_a74026f270174b83(unsigned long long* words, int* counts, int capacity, float* sorted, int rank);

#line 181 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(int kind, int side, int width, float probability);

#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_PoolBytes_75503171c0bfa4b6(long long rows, long long width, int lanes);

#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_PseudomedianOfSamples_85147f585c3661cb(unsigned long long* words, int* counts, int capacity, float* sorted, int width);

#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_ScratchValues_c0017f4fb8193d2b(long long rows, long long width, int lanes);

#line 197 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(unsigned long long* words, int capacity, int* cursor, int side, int place, int width);

#line 43 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_SetBytes_e58becfa0b562696(long long capacity);

#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(int kind, unsigned long long* words, int* counts, int capacity, int width, float probability, int* cursor);

#line 171 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(int* cursor, int changed, int change);

#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(
    int kind,
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float probability,
    int* cursor);

#line 279 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(float left, float right);

#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Count_71a5c9f4b68ef4d4(int width);

#line 274 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_FromOrdinal_f910c9d945ae77b2(int ordinal);

#line 176 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Middle_4101ada154a1b958(float lower, float upper);

#line 268 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Ordinal_1770927dd6118482(float value);

#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Pass_2e422519ed38f7d8(float* samples, int count, float trial, float* nearest);

#line 30 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Rank_9841212bd35bac27(int index, int count, int width);

#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Read_740d542bbe696de5(float* samples, int count, int lower, int upper, float trial);

#line 187 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Select_fc63e31ac7c956ed(float* samples, int count, int rank, float low, float trial);

#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Value_41f7dca46d3f1b4a(
    float* samples,
    int count,
    int width,
    float* sorted,
    unsigned long long* words,
    int capacity,
    int first,
    int last);

#line 105 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Walk_8904bd022d8e7e10(
    float* sorted,
    unsigned long long* words,
    int capacity,
    int first,
    int last,
    int width,
    float pivot,
    long long* tally,
    float* nearest);

#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(unsigned long long* words, int* counts, int capacity, int rank);

#line 155 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Advance_4e03fb68e290ec5d(unsigned long long* words, int capacity, int rank, int count);

#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(unsigned long long* words, int* counts, int capacity);

#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(int capacity);

#line 250 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(unsigned long long* words, int* counts, int capacity, int rank);

#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(long long capacity);

#line 238 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Highest_5e9ecdf1df38c3af(unsigned long long bits);

#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(unsigned long long* words, int* counts, int capacity, int k);

#line 236 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Lowest_bb4ed6daab9b9dfb(unsigned long long bits);

#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_NextWord_726e83fc9baabf48(unsigned long long* words, int capacity, int word);

#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(unsigned long long* words, int capacity, int rank);

#line 16 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PlainWordCount_f66d49f04bcc7f1a(int capacity);

#line 214 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PreviousWord_4adcb25008739428(unsigned long long* words, int capacity, int word);

#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(unsigned long long* words, int capacity, int rank);

#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(unsigned long long* words, int* counts, int capacity, int rank);

#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Retreat_edb94c5fed0ad2d0(unsigned long long* words, int capacity, int rank, int count);

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_SummaryCount_d5973e407a893fb2(int capacity);

#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(long long capacity);

#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Advance_4e03fb68e290ec5d(float* x, float* y, int end, int width, float* held, int* tally);

#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_BadRow_9f00b49f4af44abc(float* x, float* y, int row);

#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Begin_5a4474c4d888063e(float* x, float* y, int end, int width, float* held, int* tally);

#line 368 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Bisect_97475ef32a7550a7(float* x, float* y, int end, int width, int* tally, int low, int high, int target);

#line 180 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Change_2f64461723d3df5d(float* x, float* y, int left, int right, bool enters, float* held, int* tally);

#line 164 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Classify_7b247b575072160f(float* x, float* y, int left, int right, float* slope);

#line 205 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Enter_7e388025be643d0d(float slope, bool collecting, float pivot, float* held, int* tally);

#line 297 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Find_d1fe2584eebc40fa(float value, float* held, int count);

#line 420 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_FromOrdinal_f910c9d945ae77b2(int ordinal);

#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_LagCount_98c470fca4c71aca(int width);

#line 437 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_LagNumerator_1b93d71a4f9855be(int index);

#line 276 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Leave_19bee21a859fbea0(float slope, float* held, int* tally);

#line 425 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_NextLag_30e5fb46b164ae70(int width, int index, int previous);

#line 414 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Ordinal_1770927dd6118482(float value);

#line 328 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Recentre_cfd01a83e61daa93(float* x, float* y, int end, int width, float* held, int* tally);

#line 313 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Remove_ea4f08110bb8f15d(int at, float* held, int* tally);

#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Value_41f7dca46d3f1b4a(float* x, float* y, int end, int width, float* held, int* tally, float* value);

#line 101 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Add_f9aee319a006c9b4(long long* state, int* tally, float value, int sign, bool squares);

#line 369 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Divide_10253b356ad6d310(unsigned int* quotient, unsigned int* words);

#line 229 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Load_4f20edb48a6287c9(long long* chunks, int first, int last, unsigned int* parts);

#line 144 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Read_740d542bbe696de5(long long* state, int* tally, int width, int statistic, unsigned int* divisors, unsigned int* parts, long long* chunks, int* half);

#line 354 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Reciprocal_fa32a392cf2678d5(unsigned int d, unsigned int* words);

#line 263 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Round_43f1ffa8263b3f7b(unsigned int* parts, int first, int last, int unit, unsigned int* divisors, unsigned int* quotient, bool negative, bool root, int* half);

#line 27 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Run_9fbbc819fe7e66aa(float* x, int begin, int end, int width, int statistic, float* rows, unsigned char* computed);

#line 408 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Scale_2706a162264c46f1(float root, int half);

#line 8 "Shared/MathBlockWindowRoot.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockWindowRoot_Of_091d6007b5b342e8(float value);

#line 75 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockWindowSource_HasMaskedForm_eb97d4e41efd1800(int source);

#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_Rows_cace072bef961918(int lanes);

#line 30 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_ScratchValues_c0017f4fb8193d2b(long long rows, long long width, int series, bool counted, int lanes);

#line 21 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_Span_b60bc1250aad44c1(long long rows, long long width, int lanes);

#line 353 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(unsigned long long a, unsigned long long b);

#line 69 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ int cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(unsigned long long x);

#line 415 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(unsigned long long a, unsigned long long b);

#line 242 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(long long v);

#line 214 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(unsigned int f);

#line 135 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ bool cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(unsigned long long x);

#line 189 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ bool cs2cuda_global_namespace_MathBlockSoftDouble_Less_a5ef80b4bb9b39f8(unsigned long long a, unsigned long long b);

#line 109 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(unsigned long long a, unsigned long long b);

#line 126 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_MulHiWords_6ff3435abdfde073(unsigned long long a, unsigned long long b, unsigned long long* lo);

#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(unsigned long long a, unsigned long long b);

#line 440 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_QuotientNewton_803b3f729f6878e7(unsigned long long qa, unsigned long long b);

#line 494 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_RootNewton_f1c525ed628ec4da(unsigned long long mp);

#line 151 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned int cs2cuda_global_namespace_MathBlockSoftDouble_RoundPackSingle_15aba7f2111485ce(unsigned int sign, int ex, unsigned long long sig);

#line 138 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(unsigned long long sign, int ex, unsigned long long sig);

#line 82 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(unsigned long long x, int d);

#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Sqrt_bd3bd0250e546faf(unsigned long long a);

#line 386 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Sub_987abd19fac8cf55(unsigned long long a, unsigned long long b);

#line 230 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned int cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(unsigned long long a);

#line 205 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ long long cs2cuda_global_namespace_MathBlockSoftDouble_TotalOrderKey_4c3a3c576a0c3176(unsigned long long a);

#line 1756 "WindowModule.cs"
__device__ float mathblocks_pseudomedian_of_sorted(float* sorted, int count);

#line 919 "WindowModule.cs"
__device__ void mathblocks_window_accurate_rows(
    int source,
    float* x,
    int count,
    int width,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    int thread,
    int threads,
    MathBlockSlot* output);

#line 656 "WindowModule.cs"
__device__ bool mathblocks_window_central_moment(
    const float* values,
    int count,
    float order_value,
    float* value);

#line 1779 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output);

#line 2046 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 235 "WindowModule.cs"
__device__ void mathblocks_window_distance_rows(
    float* x,
    float* y,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    unsigned int* state,
    int lane,
    int lanes);

#line 1004 "WindowModule.cs"
__device__ void mathblocks_window_group_ranks(
    const float* group,
    int size,
    unsigned char* pool,
    int* rank,
    float* sorted,
    int lane,
    int lanes);

#line 1317 "WindowModule.cs"
__device__ bool mathblocks_window_has_terms(int source);

#line 597 "WindowModule.cs"
__device__ bool mathblocks_window_includes(const int* present, int row);

#line 959 "WindowModule.cs"
__device__ bool mathblocks_window_is_order(int source);

#line 966 "WindowModule.cs"
__device__ void mathblocks_window_key_sort(unsigned long long* keys, int count);

#line 1102 "WindowModule.cs"
__device__ void mathblocks_window_order_rows(
    int source,
    const float* x,
    int count,
    int width,
    float probability,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    unsigned char* pool,
    int lane,
    int lanes,
    int block,
    int blocks,
    bool rolling,
    int* present,
    int missing,
    MathBlockSlot* output);

#line 607 "WindowModule.cs"
__device__ void mathblocks_window_pack(
    int source,
    const float* a,
    const float* b,
    const int* present,
    int count,
    float* packed,
    int* before,
    int lane,
    int lanes);

#line 1581 "WindowModule.cs"
__device__ void mathblocks_window_pair_change(
    int source,
    const float* a,
    const float* b,
    int width,
    float radius,
    int first,
    int row,
    int* change,
    int* left_ties,
    int* right_ties);

#line 1647 "WindowModule.cs"
__device__ void mathblocks_window_pair_count_rows(
    int source,
    const float* a,
    const float* b,
    int count,
    int width,
    float radius,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* shared_scratch,
    int thread,
    int threads,
    MathBlockSlot* output);

#line 1767 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread);

#line 404 "WindowModule.cs"
__device__ int mathblocks_window_rank_count(float value, float member);

#line 726 "WindowModule.cs"
__device__ bool mathblocks_window_relative_decline(
    const float* values,
    int count,
    float* value);

#line 1244 "WindowModule.cs"
__device__ void mathblocks_window_rolling_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 1803 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase);

#line 189 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width);

#line 164 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source);

#line 131 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source);

#line 416 "WindowModule.cs"
__device__ void mathblocks_window_spearman_rows(
    float* x,
    float* y,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    int* state,
    int lane,
    int lanes);

#line 567 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value);

#line 1325 "WindowModule.cs"
__device__ float mathblocks_window_term(
    int source,
    const float* a,
    const int* present,
    int width,
    int row,
    float order);

#line 530 "WindowModule.cs"
__device__ void mathblocks_window_theil_sen_rows(
    float* x,
    float* y,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result);

#line 1366 "WindowModule.cs"
__device__ void mathblocks_window_tile_rows(
    int source,
    const float* a,
    const float* b,
    int* present,
    int count,
    int width,
    int missing,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    int thread,
    int threads,
    float* block_scratch,
    long long capacity,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    MathBlockSlot* output);

#line 775 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    int count,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    float* scratch,
    float* value);

#line 222 "WindowModule.cs"
__device__ float mathblocks_window_warp_shuffle(float value, int offset);

#line 210 "WindowModule.cs"
__device__ long long mathblocks_window_warp_sum(long long value, int lanes);

#line 15 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Length_202fffd5a2e1c595(unsigned long long value)
#line 15 "Shared/MathBlockBitCount.cs"
{
#line 15 "Shared/MathBlockBitCount.cs"
    return csharp2cuda_i32_sub(64, __clzll(value));
#line 15 "Shared/MathBlockBitCount.cs"
}

#line 10 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(unsigned long long value)
#line 10 "Shared/MathBlockBitCount.cs"
{
#line 10 "Shared/MathBlockBitCount.cs"
    return __popcll(value);
#line 10 "Shared/MathBlockBitCount.cs"
}

#line 8 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(unsigned int value)
#line 8 "Shared/MathBlockBitCount.cs"
{
#line 8 "Shared/MathBlockBitCount.cs"
    return __popc(value);
#line 8 "Shared/MathBlockBitCount.cs"
}

#line 285 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Begun_5a5194c4d892c6fa(long long* pass, long long* running)
#line 286 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    long long* csharp2cuda_temp_0 = &((running)[0]);
#line 287 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_1 = (pass)[0];
#line 287 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_2 = csharp2cuda_i64_div(csharp2cuda_temp_1, 2LL);
#line 287 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_2);
    long long* csharp2cuda_temp_3 = &((running)[1]);
#line 288 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_4 = (pass)[1];
#line 288 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
    long long* csharp2cuda_temp_5 = &((running)[2]);
#line 289 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_6 = (pass)[2];
#line 289 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 286 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 44 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Bits_096528a7d237b0f9(int width)
#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    long long pairs = csharp2cuda_i64_mul(((long long)(width)), ((long long)(csharp2cuda_i32_sub(width, 1))));
    int length = 0;
    while (true)
#line 48 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 48 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        if (!(((pairs) > (0LL))))
#line 48 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            break;
        {
            int* csharp2cuda_temp_0 = &(length);
#line 50 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 53 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            long long* csharp2cuda_temp_1 = &(pairs);
#line 53 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 53 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_shr(csharp2cuda_temp_2, 1));
#line 49 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        }
#line 48 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 55 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_i32_div(csharp2cuda_i32_sub(63, length), 2);
#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 274 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Built_3fe3ef490ada8f33(unsigned int* a, unsigned int* b, int slot, unsigned int sumA, unsigned int sumB, long long products, long long* pass)
#line 275 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    unsigned int* csharp2cuda_temp_0 = &((a)[slot]);
#line 276 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_0) = sumA);
    unsigned int* csharp2cuda_temp_1 = &((b)[slot]);
#line 277 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_1) = sumB);
    long long* csharp2cuda_temp_2 = &((pass)[0]);
#line 278 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 278 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_i64_add(csharp2cuda_temp_3, products));
    long long* csharp2cuda_temp_4 = &((pass)[1]);
#line 279 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 279 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, ((long long)(sumA))));
    long long* csharp2cuda_temp_6 = &((pass)[2]);
#line 280 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 280 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_6) = csharp2cuda_i64_add(csharp2cuda_temp_7, ((long long)(sumB))));
    cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Products_9fc41f789c63b40d(pass, sumA, sumB);
#line 275 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 316 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Correlation_f417a74ee02ec46f(long long* totals, int width)
#line 317 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    unsigned long long square = cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_mul(((long long)(width)), ((long long)(width))));
    unsigned long long twice = cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_mul(2LL, ((long long)(width))));
    long long csharp2cuda_temp_0 = (totals)[3];
#line 320 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long sa = cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_temp_0);
    long long csharp2cuda_temp_1 = (totals)[4];
#line 321 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long sb = cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_temp_1);
    long long csharp2cuda_temp_2 = (totals)[0];
#line 322 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_3 = (totals)[5];
#line 322 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_4 = (totals)[6];
#line 322 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long covariance = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(square, twice, csharp2cuda_temp_2, csharp2cuda_temp_3, csharp2cuda_temp_4, sa, sb);
    long long csharp2cuda_temp_5 = (totals)[1];
#line 323 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_6 = (totals)[7];
#line 323 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_7 = (totals)[8];
#line 323 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long varianceX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(square, twice, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7, sa, sa);
    long long csharp2cuda_temp_8 = (totals)[2];
#line 324 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_9 = (totals)[9];
#line 324 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_10 = (totals)[10];
#line 324 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long varianceY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(square, twice, csharp2cuda_temp_8, csharp2cuda_temp_9, csharp2cuda_temp_10, sb, sb);
    unsigned long long* csharp2cuda_temp_11 = &(covariance);
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_12 = cs2cuda_global_namespace_MathBlockSoftDouble_Less_a5ef80b4bb9b39f8(0ull, covariance);
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_13;
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (csharp2cuda_temp_12)
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_13 = covariance;
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    else
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_13 = 0ull;
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 325 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_13);
#line 327 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_14 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(varianceX, varianceY);
#line 327 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_15 = cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(covariance, cs2cuda_global_namespace_MathBlockSoftDouble_Sqrt_bd3bd0250e546faf(csharp2cuda_temp_14));
#line 326 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long ratio = cs2cuda_global_namespace_MathBlockSoftDouble_Sqrt_bd3bd0250e546faf(csharp2cuda_temp_15);
#line 328 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return __int_as_float(csharp2cuda_i32_from_bits(cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(ratio)));
#line 317 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 117 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(int left, int right)
#line 118 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    unsigned int difference = ((((unsigned int)(left))) - (((unsigned int)(right))));
    unsigned int csharp2cuda_temp_0;
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((csharp2cuda_i32_from_bits(difference)) < (0)))
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = ((0u) - (difference));
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    else
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = difference;
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_temp_0;
#line 118 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 257 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distances_719c26dd4bb5f4a3(int* q, int* r, int slot, int from, int to, unsigned int* sumA, unsigned int* sumB)
#line 258 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    int valueX = (q)[slot];
    int valueY = (r)[slot];
    long long products = 0LL;
    {
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int other = from;
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        while (true)
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        {
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            if (!(((other) < (to))))
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                break;
            {
                int csharp2cuda_temp_1 = (q)[other];
#line 264 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int dx = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(csharp2cuda_temp_1, valueX);
                int csharp2cuda_temp_2 = (r)[other];
#line 265 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int dy = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(csharp2cuda_temp_2, valueY);
                unsigned int* csharp2cuda_temp_3 = sumA;
#line 266 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 266 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_3) = ((csharp2cuda_temp_4) + (dx)));
                unsigned int* csharp2cuda_temp_5 = sumB;
#line 267 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 267 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_5) = ((csharp2cuda_temp_6) + (dy)));
                long long* csharp2cuda_temp_7 = &(products);
#line 268 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 268 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_7) = csharp2cuda_i64_add(csharp2cuda_temp_8, csharp2cuda_i64_from_bits(((((unsigned long long)(dx))) * (((unsigned long long)(dy)))))));
#line 263 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            }
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_0 = &(other);
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        }
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 270 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return products;
#line 258 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 180 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Enter_7e388025be643d0d(int* q, int* r, unsigned int* a, unsigned int* b, int slot, int newX, int newY, int oldX, int oldY)
#line 181 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    int* csharp2cuda_temp_0 = &((q)[slot]);
#line 182 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_0) = newX);
    int* csharp2cuda_temp_1 = &((r)[slot]);
#line 183 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_1) = newY);
    unsigned int* csharp2cuda_temp_2 = &((a)[slot]);
#line 184 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_2) = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(newX, oldX));
    unsigned int* csharp2cuda_temp_3 = &((b)[slot]);
#line 185 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_3) = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(newY, oldY));
#line 181 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 59 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(unsigned long long pattern)
#line 60 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 63 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_i32_sub(csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(pattern, 52)) & (2047ull))), 1023);
#line 60 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 126 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Extremes_494ab2a57450f3ec(float* x, float* y, int first, int from, int step, int width, float* extremes)
#line 127 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    float lowX = (x)[first];
    float highX = lowX;
    float lowY = (y)[first];
    float highY = lowY;
    {
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int offset = from;
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        while (true)
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        {
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            if (!(((offset) < (width))))
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                break;
            {
                float valueX = (x)[csharp2cuda_i32_add(first, offset)];
                float valueY = (y)[csharp2cuda_i32_add(first, offset)];
                float* csharp2cuda_temp_2 = &(lowX);
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_3;
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueX) < (lowX)))
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_3 = valueX;
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                else
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_3 = lowX;
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
                float* csharp2cuda_temp_4 = &(highX);
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_5;
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueX) > (highX)))
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_5 = valueX;
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                else
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_5 = highX;
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
                float* csharp2cuda_temp_6 = &(lowY);
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_7;
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueY) < (lowY)))
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_7 = valueY;
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                else
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_7 = lowY;
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
                float* csharp2cuda_temp_8 = &(highY);
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_9;
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueY) > (highY)))
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_9 = valueY;
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                else
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_9 = highY;
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            }
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_0 = &(offset);
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, step));
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        }
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 141 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float* csharp2cuda_temp_10 = &((extremes)[0]);
#line 141 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_10) = lowX);
    float* csharp2cuda_temp_11 = &((extremes)[1]);
#line 142 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_11) = highX);
    float* csharp2cuda_temp_12 = &((extremes)[2]);
#line 143 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_12) = lowY);
    float* csharp2cuda_temp_13 = &((extremes)[3]);
#line 144 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_13) = highY);
#line 127 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 158 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Lanes_ece008f7a8a29314(int blockSize)
#line 159 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    int csharp2cuda_temp_0 = csharp2cuda_i32_rem(blockSize, 32);
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int csharp2cuda_temp_1;
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((csharp2cuda_temp_0) == (0)))
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_1 = 32;
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    else
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_1 = 1;
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_temp_1;
#line 159 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 332 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(unsigned long long square, unsigned long long twice, long long pairs, long long low, long long high, unsigned long long first, unsigned long long second)
#line 333 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    unsigned long long doubled = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(2LL), cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(pairs));
#line 336 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_0 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(square, doubled);
#line 336 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Wide_cd5bf30253fea7aa(((unsigned long long)(low)), high);
#line 336 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_2 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(twice, csharp2cuda_temp_1);
#line 335 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long difference = cs2cuda_global_namespace_MathBlockSoftDouble_Sub_987abd19fac8cf55(csharp2cuda_temp_0, csharp2cuda_temp_2);
#line 337 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_3 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(first, second);
#line 337 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(difference, csharp2cuda_temp_3);
#line 333 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 293 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moments_7d5091d6a1549baa(int width, long long* running, long long* pass, long long* totals)
#line 294 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    long long* csharp2cuda_temp_0 = &((totals)[0]);
#line 295 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_1 = (running)[0];
#line 295 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 297 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_2 = &((totals)[1]);
#line 297 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_3 = (running)[4];
#line 297 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_4 = (running)[3];
#line 297 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_5 = (running)[3];
#line 297 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_i64_from_bits(((((((unsigned long long)(width))) * (((unsigned long long)(csharp2cuda_temp_3))))) - (((((unsigned long long)(csharp2cuda_temp_4))) * (((unsigned long long)(csharp2cuda_temp_5))))))));
    long long* csharp2cuda_temp_6 = &((totals)[2]);
#line 298 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_7 = (running)[6];
#line 298 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_8 = (running)[5];
#line 298 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_9 = (running)[5];
#line 298 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_6) = csharp2cuda_i64_from_bits(((((((unsigned long long)(width))) * (((unsigned long long)(csharp2cuda_temp_7))))) - (((((unsigned long long)(csharp2cuda_temp_8))) * (((unsigned long long)(csharp2cuda_temp_9))))))));
    long long* csharp2cuda_temp_10 = &((totals)[3]);
#line 299 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_11 = (running)[1];
#line 299 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
    long long* csharp2cuda_temp_12 = &((totals)[4]);
#line 300 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_13 = (running)[2];
#line 300 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int sum = 0;
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        while (true)
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        {
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            if (!(((sum) < (3))))
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                break;
            {
                long long csharp2cuda_temp_15 = (pass)[csharp2cuda_i32_add(3, sum)];
#line 305 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long low = ((unsigned long long)(csharp2cuda_temp_15));
                long long csharp2cuda_temp_16 = (pass)[csharp2cuda_i32_add(6, sum)];
#line 306 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long high = ((unsigned long long)(csharp2cuda_temp_16));
                unsigned long long joined = ((low) + (csharp2cuda_u64_shl(high, 32)));
                long long* csharp2cuda_temp_17 = &((totals)[csharp2cuda_i32_add(5, csharp2cuda_i32_mul(2, sum))]);
#line 308 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_17) = csharp2cuda_i64_from_bits(joined));
                long long* csharp2cuda_temp_18 = &((totals)[csharp2cuda_i32_add(6, csharp2cuda_i32_mul(2, sum))]);
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long csharp2cuda_temp_19;
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((joined) < (low)))
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_19 = 1ull;
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                else
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_19 = 0ull;
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 309 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_18) = csharp2cuda_i64_from_bits(((csharp2cuda_u64_shr(high, 32)) + (csharp2cuda_temp_19))));
#line 304 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            }
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_14 = &(sum);
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        }
#line 303 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 294 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 244 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Place_13b3f5afa0862d1c(float* x, float* y, int row, int slot, int exponentX, int exponentY, int* q, int* r, long long* running)
#line 245 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    float csharp2cuda_temp_0 = (x)[row];
#line 246 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long valueX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_0, exponentX);
    float csharp2cuda_temp_1 = (y)[row];
#line 247 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long valueY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_1, exponentY);
    int* csharp2cuda_temp_2 = &((q)[slot]);
#line 248 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_i32_from_bits(valueX));
    int* csharp2cuda_temp_3 = &((r)[slot]);
#line 249 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_3) = csharp2cuda_i32_from_bits(valueY));
    long long* csharp2cuda_temp_4 = &((running)[3]);
#line 250 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_5 = (running)[3];
#line 250 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_from_bits(((((unsigned long long)(csharp2cuda_temp_5))) + (((unsigned long long)(valueX))))));
    long long* csharp2cuda_temp_6 = &((running)[4]);
#line 251 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_7 = (running)[4];
#line 251 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_6) = csharp2cuda_i64_from_bits(((((unsigned long long)(csharp2cuda_temp_7))) + (((((unsigned long long)(valueX))) * (((unsigned long long)(valueX))))))));
    long long* csharp2cuda_temp_8 = &((running)[5]);
#line 252 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_9 = (running)[5];
#line 252 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_8) = csharp2cuda_i64_from_bits(((((unsigned long long)(csharp2cuda_temp_9))) + (((unsigned long long)(valueY))))));
    long long* csharp2cuda_temp_10 = &((running)[6]);
#line 253 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_11 = (running)[6];
#line 253 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_10) = csharp2cuda_i64_from_bits(((((unsigned long long)(csharp2cuda_temp_11))) + (((((unsigned long long)(valueY))) * (((unsigned long long)(valueY))))))));
#line 245 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 206 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Products_9fc41f789c63b40d(long long* pass, unsigned int a, unsigned int b)
#line 207 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Split_1c3461f13244ede3(pass, 3, ((((unsigned long long)(a))) * (((unsigned long long)(b)))));
    cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Split_1c3461f13244ede3(pass, 4, ((((unsigned long long)(a))) * (((unsigned long long)(a)))));
    cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Split_1c3461f13244ede3(pass, 5, ((((unsigned long long)(b))) * (((unsigned long long)(b)))));
#line 207 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 87 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(float value, int exponent)
#line 88 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    int pattern = __float_as_int(value);
    int field = csharp2cuda_i32_and(csharp2cuda_i32_shr(pattern, 23), 255);
#line 93 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int mantissa = ((unsigned int)(csharp2cuda_i32_and(pattern, 8388607)));
    if (((field) == (0)))
#line 94 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
        int* csharp2cuda_temp_0 = &(field);
#line 95 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        (*(csharp2cuda_temp_0) = 1);
#line 94 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 94 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    else
#line 94 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 97 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        unsigned int* csharp2cuda_temp_1 = &(mantissa);
#line 97 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        unsigned int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 97 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        (*(csharp2cuda_temp_1) = ((csharp2cuda_temp_2) | (8388608u)));
#line 94 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 98 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int shift = csharp2cuda_i32_sub(csharp2cuda_i32_sub(field, 150), exponent);
    long long units = 0LL;
    if (((shift) >= (0)))
    {
        long long* csharp2cuda_temp_3 = &(units);
#line 102 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        (*(csharp2cuda_temp_3) = csharp2cuda_i64_shl(((long long)(mantissa)), csharp2cuda_i32_and(shift, 63)));
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 100 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    else
#line 100 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 104 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        if (((shift) > (-25)))
        {
            unsigned int whole = csharp2cuda_u32_shr(mantissa, csharp2cuda_i32_neg(shift));
            unsigned int rest = ((mantissa) & (((csharp2cuda_u32_shl(1u, csharp2cuda_i32_neg(shift))) - (1u))));
            unsigned int half = csharp2cuda_u32_shl(1u, csharp2cuda_i32_sub(csharp2cuda_i32_neg(shift), 1));
            bool csharp2cuda_temp_4;
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            if (!(((rest) > (half))))
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                bool csharp2cuda_temp_5;
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((rest) == (half)))
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_5 = ((((whole) & (1u))) != (0u));
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                else
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_5 = false;
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                }
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                csharp2cuda_temp_4 = csharp2cuda_temp_5;
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            }
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            else
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                csharp2cuda_temp_4 = true;
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            }
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            if (csharp2cuda_temp_4)
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
                unsigned int* csharp2cuda_temp_6 = &(whole);
#line 110 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                (*(csharp2cuda_temp_6))++;
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            }
#line 111 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            long long* csharp2cuda_temp_7 = &(units);
#line 111 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            (*(csharp2cuda_temp_7) = ((long long)(whole)));
#line 105 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        }
#line 100 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_8;
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((pattern) < (0)))
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_8 = csharp2cuda_i64_neg(units);
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    else
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_8 = units;
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_temp_8;
#line 88 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 173 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_ScratchValues_c0017f4fb8193d2b(long long width, int blockSize)
#line 174 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 176 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_i64_add(csharp2cuda_i64_mul(4LL, cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slots_f96b15cd3921d4a6(width, blockSize)), 26LL);
#line 174 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 223 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slid_91982324f5857267(
    unsigned int* a,
    unsigned int* b,
    int slot,
    long long newX,
    long long newY,
    long long oldX,
    long long oldY,
    unsigned int goneA,
    unsigned int goneB,
    long long* pass,
    long long* running)
#line 225 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 227 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_0 = &((pass)[0]);
#line 227 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 227 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_i64_add(csharp2cuda_temp_1, csharp2cuda_i64_from_bits(((((unsigned long long)(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(csharp2cuda_i32_from_bits(newX), csharp2cuda_i32_from_bits(oldX))))) * (((unsigned long long)(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(csharp2cuda_i32_from_bits(newY), csharp2cuda_i32_from_bits(oldY)))))))));
    long long csharp2cuda_temp_2 = (pass)[1];
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int sumA = ((unsigned int)(csharp2cuda_temp_2));
    long long csharp2cuda_temp_3 = (pass)[2];
#line 229 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int sumB = ((unsigned int)(csharp2cuda_temp_3));
    unsigned int* csharp2cuda_temp_4 = &((a)[slot]);
#line 230 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_4) = sumA);
    unsigned int* csharp2cuda_temp_5 = &((b)[slot]);
#line 231 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_5) = sumB);
    cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Products_9fc41f789c63b40d(pass, sumA, sumB);
    long long* csharp2cuda_temp_6 = &((running)[0]);
#line 233 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 233 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_8 = (pass)[0];
#line 233 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_6) = csharp2cuda_i64_add(csharp2cuda_temp_7, csharp2cuda_temp_8));
    long long* csharp2cuda_temp_9 = &((running)[1]);
#line 234 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 234 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, csharp2cuda_i64_mul(2LL, csharp2cuda_i64_sub(((long long)(sumA)), ((long long)(goneA))))));
    long long* csharp2cuda_temp_11 = &((running)[2]);
#line 235 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 235 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_11) = csharp2cuda_i64_add(csharp2cuda_temp_12, csharp2cuda_i64_mul(2LL, csharp2cuda_i64_sub(((long long)(sumB)), ((long long)(goneB))))));
#line 237 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_13 = &((running)[3]);
#line 237 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_14 = (running)[3];
#line 237 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_13) = csharp2cuda_i64_from_bits(((((((unsigned long long)(csharp2cuda_temp_14))) + (((unsigned long long)(newX))))) - (((unsigned long long)(oldX))))));
    long long* csharp2cuda_temp_15 = &((running)[4]);
#line 238 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_16 = (running)[4];
#line 238 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_15) = csharp2cuda_i64_from_bits(((((((unsigned long long)(csharp2cuda_temp_16))) + (((((unsigned long long)(newX))) * (((unsigned long long)(newX))))))) - (((((unsigned long long)(oldX))) * (((unsigned long long)(oldX))))))));
    long long* csharp2cuda_temp_17 = &((running)[5]);
#line 239 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_18 = (running)[5];
#line 239 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_17) = csharp2cuda_i64_from_bits(((((((unsigned long long)(csharp2cuda_temp_18))) + (((unsigned long long)(newY))))) - (((unsigned long long)(oldY))))));
    long long* csharp2cuda_temp_19 = &((running)[6]);
#line 240 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_20 = (running)[6];
#line 240 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_19) = csharp2cuda_i64_from_bits(((((((unsigned long long)(csharp2cuda_temp_20))) + (((((unsigned long long)(newY))) * (((unsigned long long)(newY))))))) - (((((unsigned long long)(oldY))) * (((unsigned long long)(oldY))))))));
#line 225 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 189 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slot_919e1724f589c9b1(int* q, int* r, unsigned int* a, unsigned int* b, int slot, int newX, int newY, int oldX, int oldY, long long* pass)
#line 190 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    int csharp2cuda_temp_0 = (q)[slot];
#line 191 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int dx = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(csharp2cuda_temp_0, newX);
    int csharp2cuda_temp_1 = (r)[slot];
#line 192 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int dy = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(csharp2cuda_temp_1, newY);
    int csharp2cuda_temp_2 = (q)[slot];
#line 193 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int goneX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(csharp2cuda_temp_2, oldX);
    int csharp2cuda_temp_3 = (r)[slot];
#line 194 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int goneY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Difference_b67e0e7c0869f982(csharp2cuda_temp_3, oldY);
    unsigned int csharp2cuda_temp_4 = (a)[slot];
#line 195 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int sumA = ((((csharp2cuda_temp_4) + (dx))) - (goneX));
    unsigned int csharp2cuda_temp_5 = (b)[slot];
#line 196 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int sumB = ((((csharp2cuda_temp_5) + (dy))) - (goneY));
    unsigned int* csharp2cuda_temp_6 = &((a)[slot]);
#line 197 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_6) = sumA);
    unsigned int* csharp2cuda_temp_7 = &((b)[slot]);
#line 198 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_7) = sumB);
    long long* csharp2cuda_temp_8 = &((pass)[0]);
#line 199 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 199 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_8) = csharp2cuda_i64_add(csharp2cuda_temp_9, csharp2cuda_i64_sub(csharp2cuda_i64_from_bits(((((unsigned long long)(dx))) * (((unsigned long long)(dy))))), csharp2cuda_i64_from_bits(((((unsigned long long)(goneX))) * (((unsigned long long)(goneY))))))));
    long long* csharp2cuda_temp_10 = &((pass)[1]);
#line 200 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 200 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, ((long long)(dx))));
    long long* csharp2cuda_temp_12 = &((pass)[2]);
#line 201 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 201 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_12) = csharp2cuda_i64_add(csharp2cuda_temp_13, ((long long)(dy))));
    cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Products_9fc41f789c63b40d(pass, sumA, sumB);
#line 190 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 165 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slots_f96b15cd3921d4a6(long long width, int blockSize)
#line 166 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    int lanes = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Lanes_ece008f7a8a29314(blockSize);
    return csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(width, ((long long)(lanes))), 1LL), ((long long)(lanes)));
#line 166 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 213 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Split_1c3461f13244ede3(long long* pass, int place, unsigned long long product)
#line 214 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 217 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_0 = &((pass)[place]);
#line 217 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 217 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_i64_add(csharp2cuda_temp_1, csharp2cuda_i64_from_bits(((product) & (4294967295ull)))));
    long long* csharp2cuda_temp_2 = &((pass)[csharp2cuda_i32_add(place, 3)]);
#line 218 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 218 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_i64_add(csharp2cuda_temp_3, csharp2cuda_i64_from_bits(csharp2cuda_u64_shr(product, 32))));
#line 214 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 68 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(float low, float high, int bits)
#line 69 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    unsigned long long range = cs2cuda_global_namespace_MathBlockSoftDouble_Sub_987abd19fac8cf55(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(high), cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(low));
    int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_add(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(range), 1), bits);
    float csharp2cuda_temp_0;
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((high) > ((-(low)))))
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = high;
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    else
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = (-(low));
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float largest = csharp2cuda_temp_0;
    int lowest = csharp2cuda_i32_sub(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(largest)), 60);
    int* csharp2cuda_temp_1 = &(exponent);
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int csharp2cuda_temp_2;
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((exponent) > (lowest)))
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = exponent;
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    else
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = lowest;
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
    return csharp2cuda_i32_shl(csharp2cuda_i32_shr(csharp2cuda_i32_add(exponent, 3), 2), 2);
#line 69 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Units_0b382cb50ce7e39c(float* extremes, int bits, int* exponentX, int* exponentY)
#line 149 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    float csharp2cuda_temp_0 = (extremes)[1];
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_1 = (extremes)[0];
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_2;
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (!((!(((csharp2cuda_temp_0) > (csharp2cuda_temp_1))))))
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        float csharp2cuda_temp_3 = (extremes)[3];
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        float csharp2cuda_temp_4 = (extremes)[2];
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = (!(((csharp2cuda_temp_3) > (csharp2cuda_temp_4))));
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    else
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = true;
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (csharp2cuda_temp_2)
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
        return false;
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    }
#line 152 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int* csharp2cuda_temp_5 = exponentX;
#line 152 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_6 = (extremes)[0];
#line 152 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_7 = (extremes)[1];
#line 152 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(csharp2cuda_temp_6, csharp2cuda_temp_7, bits);
#line 152 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_8);
    int* csharp2cuda_temp_9 = exponentY;
#line 153 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_10 = (extremes)[2];
#line 153 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_11 = (extremes)[3];
#line 153 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int csharp2cuda_temp_12 = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(csharp2cuda_temp_10, csharp2cuda_temp_11, bits);
#line 153 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    (*(csharp2cuda_temp_9) = csharp2cuda_temp_12);
    return true;
#line 149 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 341 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Wide_cd5bf30253fea7aa(unsigned long long low, long long high)
#line 342 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 346 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_0 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_from_bits(csharp2cuda_u64_shr(low, 32))), cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_shl(1LL, 32)));
#line 345 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long rounded = cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(csharp2cuda_temp_0, cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_from_bits(((low) & (4294967295ull)))));
#line 348 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long shift = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_shl(1LL, 32)), cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_shl(1LL, 32)));
    unsigned long long csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(high), shift);
#line 349 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(csharp2cuda_temp_1, rounded);
#line 342 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 78 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(float value)
#line 79 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
    return cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(((unsigned int)(__float_as_int(value))));
#line 79 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
}

#line 7 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(bool lastPresent, int width, int count, int maxMissing)
#line 8 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
{
    bool csharp2cuda_temp_0;
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    if (lastPresent)
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    {
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_sub(width, count)) <= (maxMissing));
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    }
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    else
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    {
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_0 = false;
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    }
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    return csharp2cuda_temp_0;
#line 8 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
}

#line 310 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_After_d7b3e01ac0e72549(unsigned long long* words, int* counts, int capacity, int member, int step, int place)
#line 310 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    int csharp2cuda_temp_0;
#line 311 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((step) > (64)))
#line 311 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, place);
#line 311 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 311 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Advance_4e03fb68e290ec5d(words, capacity, member, csharp2cuda_i32_sub(step, 1));
#line 311 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return csharp2cuda_temp_0;
#line 310 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Before_1788737137ec6d9e(unsigned long long* words, int* counts, int capacity, int member, int step, int place)
#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    int csharp2cuda_temp_0;
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((step) > (64)))
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, place);
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Retreat_edb94c5fed0ad2d0(words, capacity, member, csharp2cuda_i32_sub(step, 1));
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return csharp2cuda_temp_0;
#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 322 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float median,
    int* cursor)
#line 324 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    float position = __fmul_rn(0.5f, ((float)(csharp2cuda_i32_sub(width, 1))));
    int lower = csharp2cuda_f64_to_i32(floorf(position));
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
    float weight = __fsub_rn(position, ((float)(lower)));
    int most = csharp2cuda_i32_sub(csharp2cuda_i32_sub(width, 1), lower);
    int csharp2cuda_temp_0 = (cursor)[4];
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_1;
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((csharp2cuda_temp_0) < (most)))
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = (cursor)[4];
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = most;
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int from = csharp2cuda_temp_1;
    int first = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, capacity, cursor, 1, from, width);
    int last = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, capacity, cursor, 2, csharp2cuda_i32_add(from, lower), width);
    float csharp2cuda_temp_2 = (sorted)[first];
#line 333 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float firstDistance = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_2, median);
    float csharp2cuda_temp_3 = (sorted)[last];
#line 334 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float lastDistance = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_3, median);
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_4;
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((from) > (0)))
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, capacity, first);
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_4 = 0;
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int previous = csharp2cuda_temp_4;
    int csharp2cuda_temp_5;
#line 337 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((from) < (most)))
#line 337 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 337 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, capacity, last);
#line 337 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 337 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 337 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 337 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_5 = 0;
#line 337 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 337 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int next = csharp2cuda_temp_5;
    float csharp2cuda_temp_6;
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((from) > (0)))
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_7 = (sorted)[previous];
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_7, median);
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_6 = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u));
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float under = csharp2cuda_temp_6;
    float csharp2cuda_temp_8;
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((from) < (most)))
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_9 = (sorted)[next];
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_9, median);
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_8 = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u));
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float over = csharp2cuda_temp_8;
#line 344 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_10 = (cursor)[0];
#line 344 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float middle = (sorted)[csharp2cuda_temp_10];
    float csharp2cuda_temp_11;
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((upper) != (lower)))
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_12 = (cursor)[0];
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, capacity, csharp2cuda_temp_12);
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_11 = (sorted)[csharp2cuda_temp_13];
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_11 = middle;
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 345 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float above = csharp2cuda_temp_11;
    bool csharp2cuda_temp_14;
#line 346 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (!(((median) < (middle))))
#line 346 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 346 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_14 = ((median) > (above));
#line 346 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 346 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 346 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 346 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_14 = true;
#line 346 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 346 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    bool grows = (!(csharp2cuda_temp_14));
    int step = 1;
    int passed = 0;
    bool growing = true;
    while (true)
#line 350 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 350 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (!(((step) > (0))))
#line 350 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            break;
        {
            if (((step) <= (from)))
            {
#line 356 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int head = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Before_1788737137ec6d9e(words, counts, capacity, previous, step, csharp2cuda_i32_sub(from, step));
                int tail = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Before_1788737137ec6d9e(words, counts, capacity, last, step, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_i32_add(from, lower), step), 1));
                float csharp2cuda_temp_15 = (sorted)[head];
#line 358 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                float headDistance = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_15, median);
                float csharp2cuda_temp_16 = (sorted)[tail];
#line 359 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                float tailDistance = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_16, median);
                if (((headDistance) < (tailDistance)))
                {
                    int* csharp2cuda_temp_17 = &(from);
#line 362 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 362 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_17) = csharp2cuda_i32_sub(csharp2cuda_temp_18, step));
                    int* csharp2cuda_temp_19 = &(passed);
#line 363 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 363 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_19) = csharp2cuda_i32_add(csharp2cuda_temp_20, step));
                    int* csharp2cuda_temp_21 = &(first);
#line 364 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_21) = head);
                    int* csharp2cuda_temp_22 = &(next);
#line 365 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_22) = tail);
                    int* csharp2cuda_temp_23 = &(last);
#line 366 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_24 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, capacity, tail);
#line 366 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
                    float* csharp2cuda_temp_25 = &(over);
#line 367 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_25) = tailDistance);
                    float* csharp2cuda_temp_26 = &(lastDistance);
#line 368 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    float csharp2cuda_temp_27 = (sorted)[last];
#line 368 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_26) = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_27, median));
                    float* csharp2cuda_temp_28 = &(firstDistance);
#line 369 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_28) = headDistance);
                    int* csharp2cuda_temp_29 = &(previous);
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_30;
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    if (((from) > (0)))
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_30 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, capacity, first);
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    else
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_30 = 0;
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 370 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
                    float* csharp2cuda_temp_31 = &(under);
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    float csharp2cuda_temp_32;
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    if (((from) > (0)))
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        float csharp2cuda_temp_33 = (sorted)[previous];
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_32 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_33, median);
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    else
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_32 = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u));
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 371 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
                    int* csharp2cuda_temp_34 = &(step);
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_35;
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    if (growing)
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        int csharp2cuda_temp_36;
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        if (grows)
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        {
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            csharp2cuda_temp_36 = passed;
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        }
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        else
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        {
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            csharp2cuda_temp_36 = 1;
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        }
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_35 = csharp2cuda_temp_36;
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    else
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_35 = csharp2cuda_i32_shr(step, 1);
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
                    continue;
#line 361 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 353 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 376 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            bool* csharp2cuda_temp_37 = &(growing);
#line 376 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            (*(csharp2cuda_temp_37) = false);
#line 379 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_38 = &(step);
#line 379 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
#line 379 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            (*(csharp2cuda_temp_38) = csharp2cuda_i32_shr(csharp2cuda_temp_39, 1));
#line 351 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 350 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int* csharp2cuda_temp_40 = &(step);
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_40) = 1);
    int* csharp2cuda_temp_41 = &(passed);
#line 382 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_41) = 0);
    bool* csharp2cuda_temp_42 = &(growing);
#line 383 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_42) = true);
    while (true)
#line 384 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 384 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (!(((step) > (0))))
#line 384 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            break;
        {
            if (((step) <= (csharp2cuda_i32_sub(most, from))))
            {
#line 390 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int head = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_After_d7b3e01ac0e72549(words, counts, capacity, first, step, csharp2cuda_i32_sub(csharp2cuda_i32_add(from, step), 1));
                int tail = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_After_d7b3e01ac0e72549(words, counts, capacity, next, step, csharp2cuda_i32_add(csharp2cuda_i32_add(from, lower), step));
                float csharp2cuda_temp_43 = (sorted)[head];
#line 392 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                float headDistance = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_43, median);
                float csharp2cuda_temp_44 = (sorted)[tail];
#line 393 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                float tailDistance = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_44, median);
                if ((!(((tailDistance) > (headDistance)))))
                {
                    int* csharp2cuda_temp_45 = &(from);
#line 396 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_46 = *(csharp2cuda_temp_45);
#line 396 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_45) = csharp2cuda_i32_add(csharp2cuda_temp_46, step));
                    int* csharp2cuda_temp_47 = &(passed);
#line 397 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
#line 397 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_47) = csharp2cuda_i32_add(csharp2cuda_temp_48, step));
                    int* csharp2cuda_temp_49 = &(last);
#line 398 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_49) = tail);
                    int* csharp2cuda_temp_50 = &(first);
#line 399 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_51 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, capacity, head);
#line 399 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_50) = csharp2cuda_temp_51);
                    float* csharp2cuda_temp_52 = &(under);
#line 400 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_52) = headDistance);
                    float* csharp2cuda_temp_53 = &(firstDistance);
#line 401 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    float csharp2cuda_temp_54 = (sorted)[first];
#line 401 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_53) = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_54, median));
                    float* csharp2cuda_temp_55 = &(lastDistance);
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_55) = tailDistance);
                    int* csharp2cuda_temp_56 = &(next);
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_57;
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    if (((from) < (most)))
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_57 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, capacity, last);
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    else
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_57 = 0;
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 403 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_56) = csharp2cuda_temp_57);
                    float* csharp2cuda_temp_58 = &(over);
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    float csharp2cuda_temp_59;
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    if (((from) < (most)))
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        float csharp2cuda_temp_60 = (sorted)[next];
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_59 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(csharp2cuda_temp_60, median);
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    else
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_59 = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u));
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_58) = csharp2cuda_temp_59);
                    int* csharp2cuda_temp_61 = &(step);
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_62;
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    if (growing)
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        int csharp2cuda_temp_63;
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        if (grows)
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        {
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            csharp2cuda_temp_63 = passed;
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        }
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        else
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        {
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            csharp2cuda_temp_63 = 1;
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        }
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_62 = csharp2cuda_temp_63;
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    else
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_62 = csharp2cuda_i32_shr(step, 1);
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_61) = csharp2cuda_temp_62);
                    continue;
#line 395 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 387 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 409 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            bool* csharp2cuda_temp_64 = &(growing);
#line 409 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            (*(csharp2cuda_temp_64) = false);
#line 412 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_65 = &(step);
#line 412 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_66 = *(csharp2cuda_temp_65);
#line 412 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            (*(csharp2cuda_temp_65) = csharp2cuda_i32_shr(csharp2cuda_temp_66, 1));
#line 385 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 384 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 414 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int* csharp2cuda_temp_67 = &((cursor)[1]);
#line 414 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_67) = first);
    int* csharp2cuda_temp_68 = &((cursor)[2]);
#line 415 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_68) = last);
    int* csharp2cuda_temp_69 = &((cursor)[4]);
#line 416 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_69) = from);
    int* csharp2cuda_temp_70 = &((cursor)[5]);
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_70) = csharp2cuda_i32_add(from, lower));
    float lowerValue = csharp2cuda_f32_maximum(firstDistance, lastDistance);
    float upperValue = lowerValue;
    if (((upper) != (lower)))
    {
        float* csharp2cuda_temp_71 = &(upperValue);
#line 422 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        (*(csharp2cuda_temp_71) = under);
        if (((from) < (most)))
#line 423 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
            float* csharp2cuda_temp_72 = &(upperValue);
#line 424 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            (*(csharp2cuda_temp_72) = csharp2cuda_f32_minimum(upperValue, over));
#line 423 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 426 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return __fadd_rn(__fmul_rn(lowerValue, __fsub_rn(1.0f, weight)), __fmul_rn(upperValue, weight));
#line 324 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 291 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(float value, float median)
#line 292 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    float difference = __fsub_rn(value, median);
#line 295 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return __int_as_float(csharp2cuda_i32_and(__float_as_int(difference), 2147483647));
#line 292 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 270 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(unsigned long long* words, int* counts, int capacity, float* sorted, int width)
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    int rank = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, csharp2cuda_i32_sub(width, 1));
    float value = (sorted)[rank];
    if (((value) != (0.0f)))
#line 274 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        return value;
#line 274 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 276 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int low = 0;
    int high = rank;
    while (true)
#line 278 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 278 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (!(((low) < (high))))
#line 278 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            break;
        {
            int middle = csharp2cuda_i32_add(low, csharp2cuda_i32_shr(csharp2cuda_i32_sub(high, low), 1));
            float csharp2cuda_temp_0 = (sorted)[middle];
#line 281 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if (((csharp2cuda_temp_0) < (0.0f)))
#line 281 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
                int* csharp2cuda_temp_1 = &(low);
#line 282 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(middle, 1));
#line 281 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 281 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            else
#line 281 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 284 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_2 = &(high);
#line 284 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                (*(csharp2cuda_temp_2) = middle);
#line 281 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 279 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 278 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 286 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int earliest = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(words, counts, capacity, low);
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, earliest);
#line 287 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return (sorted)[csharp2cuda_temp_3];
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_GroupRows_046a0de07462e6e1(long long width, long long lanes)
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    bool csharp2cuda_temp_0;
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((width) > (0LL)))
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = ((width) <= (32LL));
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = false;
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long csharp2cuda_temp_1;
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (csharp2cuda_temp_0)
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = 8LL;
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = 16LL;
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long rowsPerLane = csharp2cuda_temp_1;
    long long byLanes = csharp2cuda_i64_mul(rowsPerLane, lanes);
    long long byWidth = csharp2cuda_i64_mul(4LL, width);
    long long csharp2cuda_temp_2;
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((byLanes) > (byWidth)))
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = byLanes;
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = byWidth;
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return csharp2cuda_temp_2;
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 223 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(unsigned long long* words, int capacity, float* sorted, int rank, int width, float probability)
#line 224 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
    int lower = csharp2cuda_f64_to_i32(floorf(position));
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
    float weight = __fsub_rn(position, ((float)(lower)));
    float lowerValue = (sorted)[rank];
#line 232 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((width) == (1)))
#line 232 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        return lowerValue;
#line 232 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((upper) == (lower)))
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = lowerValue;
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, capacity, rank);
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = (sorted)[csharp2cuda_temp_1];
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float upperValue = csharp2cuda_temp_0;
    return __fadd_rn(__fmul_rn(lowerValue, __fsub_rn(1.0f, weight)), __fmul_rn(upperValue, weight));
#line 224 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(float value, int position)
#line 71 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    int csharp2cuda_temp_0;
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((value) == (0.0f)))
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = 0;
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = __float_as_int(value);
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int bits = csharp2cuda_temp_0;
    unsigned int csharp2cuda_temp_1;
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((bits) < (0)))
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = (~(((unsigned int)(bits))));
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = ((((unsigned int)(bits))) | (2147483648u));
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned int order = csharp2cuda_temp_1;
    if (isnan(value))
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        unsigned int* csharp2cuda_temp_2 = &(order);
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        (*(csharp2cuda_temp_2) = 0u);
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return ((csharp2cuda_u64_shl(((unsigned long long)(order)), 32)) | (((unsigned long long)(((unsigned int)(position))))));
#line 71 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_LastRank_a74026f270174b83(unsigned long long* words, int* counts, int capacity, float* sorted, int rank)
#line 242 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    float value = (sorted)[rank];
    int first = 0;
    int high = rank;
    while (true)
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (!(((first) < (high))))
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            break;
        {
            int middle = csharp2cuda_i32_add(first, csharp2cuda_i32_shr(csharp2cuda_i32_sub(high, first), 1));
            float csharp2cuda_temp_0 = (sorted)[middle];
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if ((!(((csharp2cuda_temp_0) >= (value)))))
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
                int* csharp2cuda_temp_1 = &(first);
#line 250 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(middle, 1));
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            else
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 252 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_2 = &(high);
#line 252 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                (*(csharp2cuda_temp_2) = middle);
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 247 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int after = csharp2cuda_i32_add(rank, 1);
    int end = capacity;
    while (true)
#line 256 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 256 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (!(((after) < (end))))
#line 256 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            break;
        {
            int middle = csharp2cuda_i32_add(after, csharp2cuda_i32_shr(csharp2cuda_i32_sub(end, after), 1));
            float csharp2cuda_temp_3 = (sorted)[middle];
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if ((!(((csharp2cuda_temp_3) > (value)))))
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
                int* csharp2cuda_temp_4 = &(after);
#line 260 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(middle, 1));
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            else
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_5 = &(end);
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                (*(csharp2cuda_temp_5) = middle);
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 257 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 256 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 264 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int lower = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(words, counts, capacity, first);
    int through = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(words, counts, capacity, after);
    return __fdiv_rn(__fadd_rn(__fadd_rn(((float)(lower)), 1.0f), ((float)(through))), 2.0f);
#line 242 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 181 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(int kind, int side, int width, float probability)
#line 182 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    bool csharp2cuda_temp_0;
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (2)))
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = ((side) > (0));
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = false;
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (csharp2cuda_temp_0)
    {
        int lower = csharp2cuda_i32_div(csharp2cuda_i32_sub(width, 1), 2);
        int from = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_sub(width, 1), lower), 2);
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_1;
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((side) == (1)))
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = from;
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        else
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = csharp2cuda_i32_add(from, lower);
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return csharp2cuda_temp_1;
#line 185 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_2;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = probability;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_3;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((kind) == (1)))
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_4;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if (((side) == (0)))
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                csharp2cuda_temp_4 = 0.25f;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            else
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                csharp2cuda_temp_4 = 0.75f;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_3 = csharp2cuda_temp_4;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        else
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_3 = 0.5f;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = csharp2cuda_temp_3;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float at = csharp2cuda_temp_2;
    return csharp2cuda_f64_to_i32(floorf(__fmul_rn(at, ((float)(csharp2cuda_i32_sub(width, 1))))));
#line 182 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_PoolBytes_75503171c0bfa4b6(long long rows, long long width, int lanes)
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    long long capacity = csharp2cuda_i64_sub(csharp2cuda_i64_add(cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_GroupRows_046a0de07462e6e1(width, ((long long)(lanes))), width), 1LL);
    long long* csharp2cuda_temp_0 = &(capacity);
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long csharp2cuda_temp_1;
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((rows) < (capacity)))
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = rows;
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = capacity;
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    long long keys = csharp2cuda_i64_mul(16LL, capacity);
    long long csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_SetBytes_e58becfa0b562696(capacity);
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long sets = csharp2cuda_i64_add(csharp2cuda_i64_mul(8LL, capacity), csharp2cuda_i64_mul(((long long)(lanes)), csharp2cuda_temp_2));
    long long csharp2cuda_temp_3;
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((sets) > (keys)))
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_3 = sets;
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_3 = keys;
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return csharp2cuda_temp_3;
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_PseudomedianOfSamples_85147f585c3661cb(unsigned long long* words, int* counts, int capacity, float* sorted, int width)
#line 101 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    int count = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Count_71a5c9f4b68ef4d4(width);
    float csharp2cuda_temp_0_storage[16] = {};
#line 103 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float* samples = csharp2cuda_temp_0_storage;
    int smallest = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, 0);
    int largest = smallest;
    int word = csharp2cuda_i32_shr(smallest, 6);
    int before = 0;
    unsigned long long csharp2cuda_temp_1 = (words)[word];
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int members = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(csharp2cuda_temp_1)));
    {
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int index = 0;
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        while (true)
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if (!(((index) <= (count))))
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                break;
            {
                int csharp2cuda_temp_3;
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                if (((index) < (count)))
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                {
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Rank_9841212bd35bac27(index, count, width);
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                else
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                {
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    csharp2cuda_temp_3 = csharp2cuda_i32_sub(width, 1);
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int place = csharp2cuda_temp_3;
                while (true)
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                {
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    if (!(((csharp2cuda_i32_add(before, members)) <= (place))))
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        break;
                    {
                        int* csharp2cuda_temp_4 = &(before);
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, members));
                        int* csharp2cuda_temp_6 = &(word);
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                        if (((((void*)(counts))) != (((void*)(nullptr)))))
                        {
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            while (true)
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            {
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                bool csharp2cuda_temp_7;
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                if (((csharp2cuda_i32_and(word, 255)) == (0)))
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                {
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int csharp2cuda_temp_8 = (counts)[csharp2cuda_i32_shr(word, 8)];
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    csharp2cuda_temp_7 = ((csharp2cuda_i32_add(before, csharp2cuda_temp_8)) <= (place));
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                }
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                else
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                {
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    csharp2cuda_temp_7 = false;
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                }
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                if (!(csharp2cuda_temp_7))
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    break;
                                {
                                    int* csharp2cuda_temp_9 = &(before);
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int csharp2cuda_temp_11 = (counts)[csharp2cuda_i32_shr(word, 8)];
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    (*(csharp2cuda_temp_9) = csharp2cuda_i32_add(csharp2cuda_temp_10, csharp2cuda_temp_11));
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int* csharp2cuda_temp_12 = &(word);
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, 256));
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                }
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            }
#line 126 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            int csharp2cuda_temp_14 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 126 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            int* blocks = csharp2cuda_pointer_add(counts, csharp2cuda_temp_14);
                            while (true)
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            {
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                bool csharp2cuda_temp_15;
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                if (((csharp2cuda_i32_and(word, 7)) == (0)))
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                {
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int csharp2cuda_temp_16 = (blocks)[csharp2cuda_i32_shr(word, 3)];
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    csharp2cuda_temp_15 = ((csharp2cuda_i32_add(before, csharp2cuda_temp_16)) <= (place));
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                }
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                else
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                {
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    csharp2cuda_temp_15 = false;
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                }
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                if (!(csharp2cuda_temp_15))
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    break;
                                {
                                    int* csharp2cuda_temp_17 = &(before);
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int csharp2cuda_temp_19 = (blocks)[csharp2cuda_i32_shr(word, 3)];
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    (*(csharp2cuda_temp_17) = csharp2cuda_i32_add(csharp2cuda_temp_18, csharp2cuda_temp_19));
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int* csharp2cuda_temp_20 = &(word);
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    int csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                    (*(csharp2cuda_temp_20) = csharp2cuda_i32_add(csharp2cuda_temp_21, 8));
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                                }
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                            }
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        }
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        int* csharp2cuda_temp_22 = &(members);
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        unsigned long long csharp2cuda_temp_23 = (words)[word];
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        int csharp2cuda_temp_24 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(csharp2cuda_temp_23)));
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        (*(csharp2cuda_temp_22) = csharp2cuda_temp_24);
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int csharp2cuda_temp_25 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(csharp2cuda_pointer_add(words, word), ((int*)(nullptr)), 0, csharp2cuda_i32_sub(place, before));
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int rank = csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), csharp2cuda_temp_25);
                if (((index) < (count)))
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                {
                    float* csharp2cuda_temp_26 = &((samples)[index]);
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    float csharp2cuda_temp_27 = (sorted)[rank];
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_26) = __fadd_rn(csharp2cuda_temp_27, 0.0f));
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                else
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                {
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int* csharp2cuda_temp_28 = &(largest);
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_28) = rank);
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 143 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Value_41f7dca46d3f1b4a(samples, count, width, sorted, words, capacity, smallest, largest);
#line 101 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_ScratchValues_c0017f4fb8193d2b(long long rows, long long width, int lanes)
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    long long csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_PoolBytes_75503171c0bfa4b6(rows, width, lanes);
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long values = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(csharp2cuda_temp_0, csharp2cuda_i64_mul(4LL, ((long long)(lanes)))), 1LL), csharp2cuda_i64_mul(4LL, ((long long)(lanes))));
    long long csharp2cuda_temp_1 = csharp2cuda_i64_div(csharp2cuda_i64_add(values, 1LL), 2LL);
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return csharp2cuda_i64_mul(csharp2cuda_temp_1, 2LL);
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 197 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(unsigned long long* words, int capacity, int* cursor, int side, int place, int width)
#line 198 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    int rank = (cursor)[side];
    int below = (cursor)[csharp2cuda_i32_add(3, side)];
    unsigned long long csharp2cuda_temp_0 = (words)[csharp2cuda_i32_shr(rank, 6)];
#line 201 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((((csharp2cuda_temp_0) & (csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))))) == (0ull)))
    {
        if (((below) < (width)))
        {
            int* csharp2cuda_temp_1 = &(rank);
#line 205 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, capacity, rank);
#line 205 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 203 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        else
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
            int* csharp2cuda_temp_3 = &(rank);
#line 209 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, capacity, rank);
#line 209 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
            int* csharp2cuda_temp_5 = &(below);
#line 210 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 202 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        while (true)
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if (!(((below) < (place))))
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                break;
            int* csharp2cuda_temp_7 = &(rank);
#line 214 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, capacity, rank);
#line 214 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_6 = &(below);
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        while (true)
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if (!(((below) > (place))))
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                break;
            int* csharp2cuda_temp_10 = &(rank);
#line 216 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_11 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, capacity, rank);
#line 216 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_9 = &(below);
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int* csharp2cuda_temp_12 = &((cursor)[side]);
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_12) = rank);
    int* csharp2cuda_temp_13 = &((cursor)[csharp2cuda_i32_add(3, side)]);
#line 218 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    (*(csharp2cuda_temp_13) = below);
    return rank;
#line 198 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 43 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_SetBytes_e58becfa0b562696(long long capacity)
#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    long long words = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(capacity);
    long long counts = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(capacity);
    long long csharp2cuda_temp_0 = csharp2cuda_i64_div(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(8LL, words), csharp2cuda_i64_mul(4LL, csharp2cuda_i64_add(counts, ((long long)(6))))), 7LL), 8LL);
#line 47 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return csharp2cuda_i64_mul(csharp2cuda_temp_0, 8LL);
#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(int kind, unsigned long long* words, int* counts, int capacity, int width, float probability, int* cursor)
#line 154 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int side = 0;
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        while (true)
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_1 = csharp2cuda_i32_div(6, 2);
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if (!(((side) < (csharp2cuda_temp_1))))
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                break;
            {
                int rank = -1;
                int place = 0;
                bool csharp2cuda_temp_2;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                if (!(((side) == (0))))
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    csharp2cuda_temp_2 = ((kind) == (2));
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                else
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    csharp2cuda_temp_2 = true;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                bool csharp2cuda_temp_3;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                if (!(csharp2cuda_temp_2))
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    bool csharp2cuda_temp_4;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    if (((side) == (1)))
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_4 = ((kind) == (1));
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    else
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                        csharp2cuda_temp_4 = false;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    csharp2cuda_temp_3 = csharp2cuda_temp_4;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                else
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    csharp2cuda_temp_3 = true;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                if (csharp2cuda_temp_3)
                {
                    int* csharp2cuda_temp_5 = &(place);
#line 163 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_5) = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, side, width, probability));
                    int* csharp2cuda_temp_6 = &(rank);
#line 164 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, place);
#line 164 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                }
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_8 = &((cursor)[side]);
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                (*(csharp2cuda_temp_8) = rank);
                int csharp2cuda_temp_9 = csharp2cuda_i32_div(6, 2);
#line 167 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_10 = &((cursor)[csharp2cuda_i32_add(csharp2cuda_temp_9, side)]);
#line 167 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                (*(csharp2cuda_temp_10) = place);
#line 158 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            }
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_0 = &(side);
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 154 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 171 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(int* cursor, int changed, int change)
#line 172 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    int csharp2cuda_temp_0 = (cursor)[0];
#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((changed) < (csharp2cuda_temp_0)))
#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        int* csharp2cuda_temp_1 = &((cursor)[3]);
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(csharp2cuda_temp_2, change));
#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_3 = (cursor)[1];
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((changed) < (csharp2cuda_temp_3)))
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        int* csharp2cuda_temp_4 = &((cursor)[4]);
#line 176 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 176 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, change));
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 177 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_6 = (cursor)[2];
#line 177 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((changed) < (csharp2cuda_temp_6)))
#line 177 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        int* csharp2cuda_temp_7 = &((cursor)[5]);
#line 178 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 178 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        (*(csharp2cuda_temp_7) = csharp2cuda_i32_add(csharp2cuda_temp_8, change));
#line 177 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 172 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(
    int kind,
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float probability,
    int* cursor)
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
    if (((kind) == (3)))
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_PseudomedianOfSamples_85147f585c3661cb(words, counts, capacity, sorted, width);
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = probability;
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    else
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_1;
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((kind) == (1)))
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.25f;
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        else
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.5f;
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        }
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float at = csharp2cuda_temp_0;
    int rank = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, capacity, cursor, 0, cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, 0, width, probability), width);
    float first = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(words, capacity, sorted, rank, width, at);
    if (((kind) == (0)))
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        return first;
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (1)))
    {
        int* csharp2cuda_temp_2 = &(rank);
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, capacity, cursor, 1, cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, 1, width, probability), width);
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
        float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(words, capacity, sorted, rank, width, 0.75f);
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return __fsub_rn(csharp2cuda_temp_4, first);
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    }
#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(words, counts, capacity, sorted, width, first, cursor);
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
}

#line 279 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(float left, float right)
#line 279 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 279 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return __fmul_rn(__fadd_rn(left, right), 0.5f);
#line 279 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Count_71a5c9f4b68ef4d4(int width)
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int csharp2cuda_temp_0;
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((width) < (16)))
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = width;
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = 16;
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return csharp2cuda_temp_0;
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 274 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_FromOrdinal_f910c9d945ae77b2(int ordinal)
#line 274 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
    int csharp2cuda_temp_0;
#line 275 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((ordinal) < (0)))
#line 275 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 275 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_or((-2147483647 - 1), csharp2cuda_i32_neg(ordinal));
#line 275 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 275 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 275 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 275 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = ordinal;
#line 275 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 275 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return __int_as_float(csharp2cuda_temp_0);
#line 274 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 176 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Middle_4101ada154a1b958(float lower, float upper)
#line 177 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
    float sum = __fadd_rn(lower, upper);
    float csharp2cuda_temp_0;
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (isfinite(sum))
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = __fmul_rn(sum, 0.5f);
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = __fadd_rn(__fmul_rn(lower, 0.5f), __fmul_rn(upper, 0.5f));
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return csharp2cuda_temp_0;
#line 177 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 268 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Ordinal_1770927dd6118482(float value)
#line 269 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
    int bits = __float_as_int(value);
    int csharp2cuda_temp_0;
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((bits) < (0)))
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_neg(csharp2cuda_i32_and(bits, 2147483647));
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = bits;
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 271 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return csharp2cuda_temp_0;
#line 269 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Pass_2e422519ed38f7d8(float* samples, int count, float trial, float* nearest)
#line 235 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
    int notAbove = 0;
    float largest = __int_as_float(csharp2cuda_i32_from_bits(0xff800000u));
    float smallest = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u));
    int last = csharp2cuda_i32_sub(count, 1);
    {
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        int index = 0;
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        while (true)
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            if (!(((index) < (count))))
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                break;
            {
                float value = (samples)[index];
                while (true)
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    bool csharp2cuda_temp_1;
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (((last) >= (index)))
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        float csharp2cuda_temp_2 = (samples)[last];
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        float csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(value, csharp2cuda_temp_2);
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_3) > (trial));
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    else
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_1 = false;
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (!(csharp2cuda_temp_1))
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        break;
                    int* csharp2cuda_temp_4 = &(last);
#line 244 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 245 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((last) >= (index)))
                {
                    int* csharp2cuda_temp_5 = &(notAbove);
#line 247 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    int csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 247 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    (*(csharp2cuda_temp_5) = csharp2cuda_i32_add(csharp2cuda_temp_6, csharp2cuda_i32_add(csharp2cuda_i32_sub(last, index), 1)));
                    float csharp2cuda_temp_7 = (samples)[last];
#line 248 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float pair = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(value, csharp2cuda_temp_7);
                    if (((pair) > (largest)))
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
                        float* csharp2cuda_temp_8 = &(largest);
#line 250 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        (*(csharp2cuda_temp_8) = pair);
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int csharp2cuda_temp_9;
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((csharp2cuda_i32_add(last, 1)) > (index)))
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_9 = csharp2cuda_i32_add(last, 1);
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                else
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_9 = index;
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int next = csharp2cuda_temp_9;
                if (((next) < (count)))
                {
                    float csharp2cuda_temp_10 = (samples)[next];
#line 257 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float pair = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(value, csharp2cuda_temp_10);
                    if (((pair) < (smallest)))
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
                        float* csharp2cuda_temp_11 = &(smallest);
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        (*(csharp2cuda_temp_11) = pair);
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 256 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            }
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float* csharp2cuda_temp_12 = &((nearest)[0]);
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    (*(csharp2cuda_temp_12) = largest);
    float* csharp2cuda_temp_13 = &((nearest)[1]);
#line 263 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    (*(csharp2cuda_temp_13) = smallest);
    return notAbove;
#line 235 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 30 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Rank_9841212bd35bac27(int index, int count, int width)
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
    if (((count) == (width)))
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
        return index;
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int csharp2cuda_temp_0 = csharp2cuda_i32_div(count, 2);
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int csharp2cuda_temp_1;
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((index) < (csharp2cuda_temp_0)))
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_1 = index;
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_sub(csharp2cuda_i32_sub(count, 1), index);
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int lower = csharp2cuda_temp_1;
    long long csharp2cuda_temp_2 = csharp2cuda_i64_div(csharp2cuda_i64_mul(csharp2cuda_i64_add(csharp2cuda_i64_mul(2LL, ((long long)(lower))), 1LL), ((long long)(width))), csharp2cuda_i64_mul(2LL, ((long long)(count))));
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int rank = csharp2cuda_i32_from_bits(csharp2cuda_temp_2);
    int csharp2cuda_temp_3;
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((lower) == (index)))
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_3 = rank;
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_3 = csharp2cuda_i32_sub(csharp2cuda_i32_sub(width, 1), rank);
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return csharp2cuda_temp_3;
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Read_740d542bbe696de5(float* samples, int count, int lower, int upper, float trial)
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
    float csharp2cuda_temp_0 = (samples)[0];
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_1 = (samples)[0];
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float first = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Select_fc63e31ac7c956ed(samples, count, lower, csharp2cuda_temp_2, trial);
    if (((upper) == (lower)))
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
        return first;
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Select_fc63e31ac7c956ed(samples, count, upper, first, first);
#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Middle_4101ada154a1b958(first, csharp2cuda_temp_3);
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 187 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Select_fc63e31ac7c956ed(float* samples, int count, int rank, float low, float trial)
#line 188 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
    float csharp2cuda_temp_0 = (samples)[csharp2cuda_i32_sub(count, 1)];
#line 189 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_1 = (samples)[csharp2cuda_i32_sub(count, 1)];
#line 189 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(csharp2cuda_temp_0, csharp2cuda_temp_1);
    int lowCount = 0;
    int highCount = csharp2cuda_i32_div(csharp2cuda_i32_mul(count, csharp2cuda_i32_add(count, 1)), 2);
#line 194 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_2_storage[2] = {};
#line 194 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float* nearest = csharp2cuda_temp_2_storage;
    {
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        int step = 0;
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        while (true)
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            bool csharp2cuda_temp_4;
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            if (((step) < (96)))
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            {
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                csharp2cuda_temp_4 = ((low) < (high));
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            }
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            else
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            {
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                csharp2cuda_temp_4 = false;
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            }
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            if (!(csharp2cuda_temp_4))
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                break;
            {
#line 199 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int csharp2cuda_temp_5 = csharp2cuda_i32_rem(step, 3);
#line 199 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((csharp2cuda_temp_5) == (2)))
                {
                    int lowOrdinal = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Ordinal_1770927dd6118482(low);
                    float* csharp2cuda_temp_6 = &(trial);
#line 202 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_FromOrdinal_f910c9d945ae77b2(csharp2cuda_i32_add(lowOrdinal, csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_i64_sub(((long long)(cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Ordinal_1770927dd6118482(high))), ((long long)(lowOrdinal))), 1))));
#line 202 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 200 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 199 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                else
#line 199 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    bool csharp2cuda_temp_8;
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (!(((step) > (0))))
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        bool csharp2cuda_temp_9;
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        if (((trial) >= (low)))
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            csharp2cuda_temp_9 = ((trial) < (high));
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        else
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            csharp2cuda_temp_9 = false;
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_8 = (!(csharp2cuda_temp_9));
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    else
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_8 = true;
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (csharp2cuda_temp_8)
                    {
                        float* csharp2cuda_temp_10 = &(trial);
#line 206 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        float csharp2cuda_temp_11 = __fdiv_rn(__fadd_rn(((float)(csharp2cuda_i32_sub(rank, lowCount))), 0.5f), ((float)(csharp2cuda_i32_sub(highCount, lowCount))));
#line 206 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        (*(csharp2cuda_temp_10) = __fadd_rn(low, __fmul_rn(__fsub_rn(high, low), csharp2cuda_temp_11)));
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        bool csharp2cuda_temp_12;
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        if (((trial) >= (low)))
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            csharp2cuda_temp_12 = ((trial) < (high));
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        else
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            csharp2cuda_temp_12 = false;
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        if ((!(csharp2cuda_temp_12)))
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
                            float* csharp2cuda_temp_13 = &(trial);
#line 209 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            (*(csharp2cuda_temp_13) = low);
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 205 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 199 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 211 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int notAbove = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Pass_2e422519ed38f7d8(samples, count, trial, nearest);
                if (((notAbove) > (rank)))
                {
                    float* csharp2cuda_temp_14 = &(high);
#line 214 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float csharp2cuda_temp_15 = (nearest)[0];
#line 214 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
                    int* csharp2cuda_temp_16 = &(highCount);
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    (*(csharp2cuda_temp_16) = notAbove);
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    bool csharp2cuda_temp_17;
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (((notAbove) == (csharp2cuda_i32_add(rank, 1))))
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_17 = ((high) != (0.0f));
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    else
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_17 = false;
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (csharp2cuda_temp_17)
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
                        return high;
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 212 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                else
#line 221 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
                    float* csharp2cuda_temp_18 = &(low);
#line 222 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float csharp2cuda_temp_19 = (nearest)[1];
#line 222 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
                    int* csharp2cuda_temp_20 = &(lowCount);
#line 223 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    (*(csharp2cuda_temp_20) = notAbove);
#line 225 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (((notAbove) == (rank)))
#line 225 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
                        return low;
#line 225 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 221 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 196 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            }
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            int* csharp2cuda_temp_3 = &(step);
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 229 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return low;
#line 188 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Value_41f7dca46d3f1b4a(
    float* samples,
    int count,
    int width,
    float* sorted,
    unsigned long long* words,
    int capacity,
    int first,
    int last)
#line 46 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
    int pairs = csharp2cuda_i32_div(csharp2cuda_i32_mul(count, csharp2cuda_i32_add(count, 1)), 2);
    int csharp2cuda_temp_0;
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((width) <= (count)))
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_sub(pairs, 1), 2);
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_mul(pairs, 47), 100);
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int lower = csharp2cuda_temp_0;
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int csharp2cuda_temp_1 = csharp2cuda_i32_div(csharp2cuda_i32_sub(count, 1), 2);
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_2 = (samples)[csharp2cuda_temp_1];
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int csharp2cuda_temp_3 = csharp2cuda_i32_div(count, 2);
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_4 = (samples)[csharp2cuda_temp_3];
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(csharp2cuda_temp_2, csharp2cuda_temp_4);
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float estimate = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Read_740d542bbe696de5(samples, count, lower, csharp2cuda_i32_sub(csharp2cuda_i32_sub(pairs, 1), lower), csharp2cuda_temp_5);
    if (((width) <= (count)))
#line 51 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
        return estimate;
#line 51 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long total = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(width)), ((long long)(csharp2cuda_i32_add(width, 1)))), ((long long)(2)));
    long long middle = csharp2cuda_i64_div(csharp2cuda_i64_sub(total, ((long long)(1))), ((long long)(2)));
    long long after = csharp2cuda_i64_div(total, ((long long)(2)));
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long csharp2cuda_temp_6_storage[2] = {};
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long* tally = csharp2cuda_temp_6_storage;
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_7_storage[2] = {};
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float* nearest = csharp2cuda_temp_7_storage;
    cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Walk_8904bd022d8e7e10(sorted, words, capacity, first, last, width, estimate, tally, nearest);
    long long below = (tally)[0];
    long long csharp2cuda_temp_8 = (tally)[1];
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long notAbove = csharp2cuda_i64_add(below, csharp2cuda_temp_8);
    bool csharp2cuda_temp_9;
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((below) <= (middle)))
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_9 = ((after) < (notAbove));
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_9 = false;
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (csharp2cuda_temp_9)
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
        return estimate;
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    bool csharp2cuda_temp_10;
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((notAbove) > (middle)))
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_10 = ((after) >= (below));
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_10 = false;
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (csharp2cuda_temp_10)
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
        float csharp2cuda_temp_11;
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        if (((middle) < (below)))
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_11 = (nearest)[0];
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        else
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_11 = estimate;
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        float csharp2cuda_temp_12;
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        if (((after) >= (notAbove)))
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_12 = (nearest)[1];
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        else
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_12 = estimate;
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        return cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Middle_4101ada154a1b958(csharp2cuda_temp_11, csharp2cuda_temp_12);
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long csharp2cuda_temp_13_storage[2] = {};
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long* sampleTally = csharp2cuda_temp_13_storage;
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_14_storage[2] = {};
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float* sampleNearest = csharp2cuda_temp_14_storage;
    cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Walk_8904bd022d8e7e10(samples, ((unsigned long long*)(nullptr)), 0, 0, csharp2cuda_i32_sub(count, 1), count, estimate, sampleTally, sampleNearest);
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long unit = csharp2cuda_i64_mul(2LL, total);
    long long csharp2cuda_temp_15 = (sampleTally)[0];
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long csharp2cuda_temp_16 = (sampleTally)[1];
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long csharp2cuda_temp_17 = (tally)[1];
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long position = csharp2cuda_i64_sub(csharp2cuda_i64_mul(total, csharp2cuda_i64_sub(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(2LL, csharp2cuda_temp_15), csharp2cuda_temp_16), ((long long)(pairs))), 1LL)), csharp2cuda_i64_mul(((long long)(pairs)), csharp2cuda_i64_add(csharp2cuda_i64_mul(2LL, below), csharp2cuda_temp_17)));
    long long end = csharp2cuda_i64_mul(csharp2cuda_i64_sub(((long long)(pairs)), 1LL), unit);
    long long* csharp2cuda_temp_18 = &(position);
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long csharp2cuda_temp_19;
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((position) < (0LL)))
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_19 = 0LL;
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        long long csharp2cuda_temp_20;
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        if (((position) > (end)))
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_20 = end;
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        else
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_20 = position;
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_19 = csharp2cuda_temp_20;
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
    long long csharp2cuda_temp_21 = csharp2cuda_i64_div(position, unit);
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int lowerIndex = csharp2cuda_i32_from_bits(csharp2cuda_temp_21);
    int csharp2cuda_temp_22;
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((csharp2cuda_i64_mul(((long long)(lowerIndex)), unit)) == (position)))
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_22 = lowerIndex;
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_22 = csharp2cuda_i32_add(lowerIndex, 1);
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int upperIndex = csharp2cuda_temp_22;
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float value = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Read_740d542bbe696de5(samples, count, lowerIndex, upperIndex, estimate);
    if (((notAbove) <= (middle)))
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
        float csharp2cuda_temp_23 = (nearest)[1];
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        float csharp2cuda_temp_24;
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        if (((value) > (csharp2cuda_temp_23)))
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_24 = value;
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        else
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_24 = (nearest)[1];
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        return csharp2cuda_temp_24;
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_25 = (nearest)[0];
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_26;
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((value) < (csharp2cuda_temp_25)))
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_26 = value;
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    else
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_26 = (nearest)[0];
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return csharp2cuda_temp_26;
#line 46 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 105 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Walk_8904bd022d8e7e10(
    float* sorted,
    unsigned long long* words,
    int capacity,
    int first,
    int last,
    int width,
    float pivot,
    long long* tally,
    float* nearest)
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
    long long below = 0LL;
    long long at = 0LL;
    float largest = __int_as_float(csharp2cuda_i32_from_bits(0xff800000u));
    float smallest = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u));
    int rank = first;
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int under = csharp2cuda_i32_sub(width, 1);
    int underRank = last;
    int notAbove = csharp2cuda_i32_sub(width, 1);
    int notAboveRank = last;
    int aboveRank = last;
    {
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        int index = 0;
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        while (true)
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            if (!(((index) < (width))))
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                break;
            {
                float csharp2cuda_temp_1 = (sorted)[rank];
#line 122 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float value = __fadd_rn(csharp2cuda_temp_1, 0.0f);
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float underPair = 0.0f;
                float overPair = 0.0f;
                bool moved = false;
                while (true)
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (!(((under) >= (index))))
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        break;
                    {
                        float* csharp2cuda_temp_2 = &(underPair);
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        float csharp2cuda_temp_3 = (sorted)[underRank];
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(value, __fadd_rn(csharp2cuda_temp_3, 0.0f));
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        (*(csharp2cuda_temp_2) = csharp2cuda_temp_4);
                        if (((underPair) < (pivot)))
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
                            break;
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        int* csharp2cuda_temp_5 = &(under);
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                        if (((under) >= (0)))
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
                            int* csharp2cuda_temp_6 = &(underRank);
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            int csharp2cuda_temp_7;
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            if (((((void*)(words))) == (((void*)(nullptr)))))
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            {
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_sub(underRank, 1);
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            }
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            else
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            {
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, capacity, underRank);
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            }
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                while (true)
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (!(((notAbove) >= (index))))
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        break;
                    {
                        float csharp2cuda_temp_8 = (sorted)[notAboveRank];
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        float pair = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(value, __fadd_rn(csharp2cuda_temp_8, 0.0f));
                        if ((!(((pair) > (pivot)))))
#line 140 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
                            break;
#line 140 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        float* csharp2cuda_temp_9 = &(overPair);
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        (*(csharp2cuda_temp_9) = pair);
                        bool* csharp2cuda_temp_10 = &(moved);
#line 143 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        (*(csharp2cuda_temp_10) = true);
                        int* csharp2cuda_temp_11 = &(notAbove);
#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_11));
                        int* csharp2cuda_temp_12 = &(aboveRank);
#line 145 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        (*(csharp2cuda_temp_12) = notAboveRank);
                        if (((notAbove) >= (0)))
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
                            int* csharp2cuda_temp_13 = &(notAboveRank);
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            int csharp2cuda_temp_14;
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            if (((((void*)(words))) == (((void*)(nullptr)))))
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            {
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                csharp2cuda_temp_14 = csharp2cuda_i32_sub(notAboveRank, 1);
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            }
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            else
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            {
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                csharp2cuda_temp_14 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, capacity, notAboveRank);
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            }
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int csharp2cuda_temp_15;
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((under) >= (index)))
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_15 = csharp2cuda_i32_add(csharp2cuda_i32_sub(under, index), 1);
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                else
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_15 = 0;
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int lower = csharp2cuda_temp_15;
                long long* csharp2cuda_temp_16 = &(below);
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                long long csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                (*(csharp2cuda_temp_16) = csharp2cuda_i64_add(csharp2cuda_temp_17, ((long long)(lower))));
                long long* csharp2cuda_temp_18 = &(at);
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                long long csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int csharp2cuda_temp_20;
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((notAbove) >= (index)))
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_20 = csharp2cuda_i32_add(csharp2cuda_i32_sub(notAbove, index), 1);
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                else
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_20 = 0;
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                (*(csharp2cuda_temp_18) = csharp2cuda_i64_add(csharp2cuda_temp_19, ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_20, lower)))));
                bool csharp2cuda_temp_21;
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((under) >= (index)))
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_21 = ((underPair) > (largest));
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                else
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_21 = false;
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (csharp2cuda_temp_21)
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
                    float* csharp2cuda_temp_22 = &(largest);
#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    (*(csharp2cuda_temp_22) = underPair);
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int csharp2cuda_temp_23;
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((csharp2cuda_i32_add(notAbove, 1)) > (index)))
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_23 = csharp2cuda_i32_add(notAbove, 1);
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                else
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_23 = index;
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int next = csharp2cuda_temp_23;
                if (((next) < (width)))
                {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float csharp2cuda_temp_24;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (moved)
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_24 = overPair;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    else
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        int csharp2cuda_temp_25;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        if (((csharp2cuda_i32_add(notAbove, 1)) > (index)))
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            csharp2cuda_temp_25 = aboveRank;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        else
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            csharp2cuda_temp_25 = rank;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        float csharp2cuda_temp_26 = (sorted)[csharp2cuda_temp_25];
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_24 = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(value, __fadd_rn(csharp2cuda_temp_26, 0.0f));
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float pair = csharp2cuda_temp_24;
                    if (((pair) < (smallest)))
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
                        float* csharp2cuda_temp_27 = &(smallest);
#line 163 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        (*(csharp2cuda_temp_27) = pair);
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 158 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((csharp2cuda_i32_add(index, 1)) < (width)))
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
                    int* csharp2cuda_temp_28 = &(rank);
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    int csharp2cuda_temp_29;
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (((((void*)(words))) == (((void*)(nullptr)))))
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_29 = csharp2cuda_i32_add(rank, 1);
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    else
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_29 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, capacity, rank);
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    }
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                }
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            }
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        }
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    }
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long* csharp2cuda_temp_30 = &((tally)[0]);
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    (*(csharp2cuda_temp_30) = below);
    long long* csharp2cuda_temp_31 = &((tally)[1]);
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    (*(csharp2cuda_temp_31) = at);
    float* csharp2cuda_temp_32 = &((nearest)[0]);
#line 170 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    (*(csharp2cuda_temp_32) = largest);
    float* csharp2cuda_temp_33 = &((nearest)[1]);
#line 171 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    (*(csharp2cuda_temp_33) = smallest);
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
}

#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(unsigned long long* words, int* counts, int capacity, int rank)
#line 41 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    int word = csharp2cuda_i32_shr(rank, 6);
    unsigned long long csharp2cuda_temp_0 = (words)[word];
#line 43 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    if (((csharp2cuda_temp_0) == (0ull)))
    {
        int summary = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PlainWordCount_f66d49f04bcc7f1a(capacity);
        unsigned long long* csharp2cuda_temp_1 = &((words)[csharp2cuda_i32_add(summary, csharp2cuda_i32_shr(word, 6))]);
#line 46 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 46 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_1) = ((csharp2cuda_temp_2) | (csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(word, 63)))));
        int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_SummaryCount_d5973e407a893fb2(capacity);
#line 47 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long* csharp2cuda_temp_4 = &((words)[csharp2cuda_i32_add(csharp2cuda_i32_add(summary, csharp2cuda_temp_3), csharp2cuda_i32_shr(word, 12))]);
#line 47 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 47 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_4) = ((csharp2cuda_temp_5) | (csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(csharp2cuda_i32_shr(word, 6), 63)))));
#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_6 = &((words)[word]);
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    (*(csharp2cuda_temp_6) = ((csharp2cuda_temp_7) | (csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63)))));
    if (((((void*)(counts))) == (((void*)(nullptr)))))
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
        return;
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_8 = &((counts)[csharp2cuda_i32_shr(rank, 14)]);
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
    int csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_10 = &((counts)[csharp2cuda_i32_add(csharp2cuda_temp_9, csharp2cuda_i32_shr(rank, 9))]);
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
#line 41 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 155 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Advance_4e03fb68e290ec5d(unsigned long long* words, int capacity, int rank, int count)
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    if (((count) == (0)))
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
        return rank;
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shr(rank, 6);
    unsigned long long csharp2cuda_temp_0 = (words)[word];
#line 160 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (csharp2cuda_u64_shl((~(1ull)), csharp2cuda_i32_and(rank, 63))));
    int members = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(bits)));
    while (true)
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        if (!(((count) > (members))))
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            break;
        {
            int* csharp2cuda_temp_1 = &(count);
#line 164 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 164 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_i32_sub(csharp2cuda_temp_2, members));
            int* csharp2cuda_temp_3 = &(word);
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_NextWord_726e83fc9baabf48(words, capacity, word);
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
            unsigned long long* csharp2cuda_temp_5 = &(bits);
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_6 = (words)[word];
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
            int* csharp2cuda_temp_7 = &(members);
#line 167 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(bits)));
#line 167 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 163 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_9 = &(bits);
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(csharp2cuda_temp_9, ((int*)(nullptr)), 0, csharp2cuda_i32_sub(count, 1));
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), csharp2cuda_temp_10);
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(unsigned long long* words, int* counts, int capacity)
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    long long csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(((long long)(capacity)));
#line 30 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int wordCount = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
    {
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = 0;
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        while (true)
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((index) < (wordCount))))
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            unsigned long long* csharp2cuda_temp_2 = &((words)[index]);
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_2) = 0ull);
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    if (((((void*)(counts))) == (((void*)(nullptr)))))
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
        return;
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 35 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    long long csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(((long long)(capacity)));
#line 35 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int countLength = csharp2cuda_i32_from_bits(csharp2cuda_temp_3);
    {
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = 0;
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        while (true)
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((index) < (countLength))))
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            int* csharp2cuda_temp_5 = &((counts)[index]);
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_5) = 0);
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_4 = &(index);
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(int capacity)
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_shr(csharp2cuda_i32_add(capacity, 16383), 14);
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 250 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(unsigned long long* words, int* counts, int capacity, int rank)
#line 251 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    int total = 0;
    int coarse = csharp2cuda_i32_shr(rank, 14);
    {
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = 0;
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        while (true)
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((index) < (coarse))))
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            int* csharp2cuda_temp_1 = &(total);
#line 255 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 255 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_3 = (counts)[index];
#line 255 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 256 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 256 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* blocks = csharp2cuda_pointer_add(counts, csharp2cuda_temp_4);
    int block = csharp2cuda_i32_shr(rank, 9);
    {
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = csharp2cuda_i32_shl(coarse, 5);
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        while (true)
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((index) < (block))))
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            int* csharp2cuda_temp_6 = &(total);
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_8 = (blocks)[index];
#line 259 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_6) = csharp2cuda_i32_add(csharp2cuda_temp_7, csharp2cuda_temp_8));
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_5 = &(index);
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 258 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 260 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shr(rank, 6);
    {
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = csharp2cuda_i32_shl(block, 3);
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        while (true)
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((index) < (word))))
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            int* csharp2cuda_temp_10 = &(total);
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_12 = (words)[index];
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(csharp2cuda_temp_12)));
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_temp_11, csharp2cuda_temp_13));
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_9 = &(index);
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 263 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    if (((csharp2cuda_i32_and(rank, 63)) != (0)))
#line 263 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
        int* csharp2cuda_temp_14 = &(total);
#line 264 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 264 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_16 = (words)[word];
#line 264 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(((csharp2cuda_temp_16) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))) - (1ull)))))));
#line 264 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_14) = csharp2cuda_i32_add(csharp2cuda_temp_15, csharp2cuda_temp_17));
#line 263 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 265 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return total;
#line 251 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(long long capacity)
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i64_add(csharp2cuda_i64_shr(csharp2cuda_i64_add(capacity, 16383LL), 14), csharp2cuda_i64_shr(csharp2cuda_i64_add(capacity, 511LL), 9));
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 238 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Highest_5e9ecdf1df38c3af(unsigned long long bits)
#line 239 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    unsigned long long* csharp2cuda_temp_0 = &(bits);
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 240 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    (*(csharp2cuda_temp_0) = ((csharp2cuda_temp_1) | (csharp2cuda_u64_shr(bits, 1))));
    unsigned long long* csharp2cuda_temp_2 = &(bits);
#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) | (csharp2cuda_u64_shr(bits, 2))));
    unsigned long long* csharp2cuda_temp_4 = &(bits);
#line 242 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 242 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    (*(csharp2cuda_temp_4) = ((csharp2cuda_temp_5) | (csharp2cuda_u64_shr(bits, 4))));
    unsigned long long* csharp2cuda_temp_6 = &(bits);
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 243 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    (*(csharp2cuda_temp_6) = ((csharp2cuda_temp_7) | (csharp2cuda_u64_shr(bits, 8))));
    unsigned long long* csharp2cuda_temp_8 = &(bits);
#line 244 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 244 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    (*(csharp2cuda_temp_8) = ((csharp2cuda_temp_9) | (csharp2cuda_u64_shr(bits, 16))));
    unsigned long long* csharp2cuda_temp_10 = &(bits);
#line 245 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 245 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    (*(csharp2cuda_temp_10) = ((csharp2cuda_temp_11) | (csharp2cuda_u64_shr(bits, 32))));
    int csharp2cuda_temp_12 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(bits)));
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_sub(csharp2cuda_temp_12, 1);
#line 239 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(unsigned long long* words, int* counts, int capacity, int k)
#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    int word = 0;
    if (((((void*)(counts))) != (((void*)(nullptr)))))
    {
        int coarse = 0;
        while (true)
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_0 = (counts)[coarse];
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((k) >= (csharp2cuda_temp_0))))
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            {
                int* csharp2cuda_temp_1 = &(k);
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                int csharp2cuda_temp_3 = (counts)[coarse];
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                (*(csharp2cuda_temp_1) = csharp2cuda_i32_sub(csharp2cuda_temp_2, csharp2cuda_temp_3));
                int* csharp2cuda_temp_4 = &(coarse);
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            }
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* blocks = csharp2cuda_pointer_add(counts, csharp2cuda_temp_5);
        int block = csharp2cuda_i32_shl(coarse, 5);
        while (true)
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_6 = (blocks)[block];
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((k) >= (csharp2cuda_temp_6))))
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            {
                int* csharp2cuda_temp_7 = &(k);
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                int csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                int csharp2cuda_temp_9 = (blocks)[block];
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                (*(csharp2cuda_temp_7) = csharp2cuda_i32_sub(csharp2cuda_temp_8, csharp2cuda_temp_9));
                int* csharp2cuda_temp_10 = &(block);
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            }
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* csharp2cuda_temp_11 = &(word);
#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_11) = csharp2cuda_i32_shl(block, 3));
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_12 = (words)[word];
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int members = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(csharp2cuda_temp_12)));
    while (true)
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        if (!(((k) >= (members))))
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            break;
        {
            int* csharp2cuda_temp_13 = &(k);
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_sub(csharp2cuda_temp_14, members));
            int* csharp2cuda_temp_15 = &(word);
#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
            int* csharp2cuda_temp_16 = &(members);
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_17 = (words)[word];
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_18 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(csharp2cuda_temp_17)));
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_16) = csharp2cuda_temp_18);
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 102 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = (words)[word];
    int position = 0;
    unsigned int part = ((unsigned int)(bits));
    int below = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned int)(part)));
    if (((k) >= (below)))
    {
        int* csharp2cuda_temp_19 = &(k);
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_19) = csharp2cuda_i32_sub(csharp2cuda_temp_20, below));
        int* csharp2cuda_temp_21 = &(position);
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_21) = 32);
        unsigned int* csharp2cuda_temp_22 = &(part);
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_22) = ((unsigned int)(csharp2cuda_u64_shr(bits, 32))));
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int size = 16;
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        while (true)
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((size) > (0))))
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            {
                int* csharp2cuda_temp_25 = &(below);
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                int csharp2cuda_temp_26 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned int)(((part) & (((csharp2cuda_u32_shl(1u, size)) - (1u)))))));
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
                if (((k) >= (below)))
                {
                    int* csharp2cuda_temp_27 = &(k);
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    (*(csharp2cuda_temp_27) = csharp2cuda_i32_sub(csharp2cuda_temp_28, below));
                    int* csharp2cuda_temp_29 = &(position);
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    (*(csharp2cuda_temp_29) = csharp2cuda_i32_add(csharp2cuda_temp_30, size));
                    unsigned int* csharp2cuda_temp_31 = &(part);
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    unsigned int csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    (*(csharp2cuda_temp_31) = csharp2cuda_u32_shr(csharp2cuda_temp_32, size));
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                }
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            }
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_23 = &(size);
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_24 = *(csharp2cuda_temp_23);
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_23) = csharp2cuda_i32_shr(csharp2cuda_temp_24, 1));
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), position);
#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 236 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Lowest_bb4ed6daab9b9dfb(unsigned long long bits)
#line 236 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 236 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)((((~(bits))) & (((bits) - (1ull)))))));
#line 236 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_NextWord_726e83fc9baabf48(unsigned long long* words, int capacity, int word)
#line 193 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    int summary = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PlainWordCount_f66d49f04bcc7f1a(capacity);
    int at = csharp2cuda_i32_shr(word, 6);
    unsigned long long csharp2cuda_temp_0 = (words)[csharp2cuda_i32_add(summary, at)];
#line 196 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (csharp2cuda_u64_shl((~(1ull)), csharp2cuda_i32_and(word, 63))));
    if (((bits) == (0ull)))
    {
        int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_SummaryCount_d5973e407a893fb2(capacity);
#line 199 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int top = csharp2cuda_i32_add(summary, csharp2cuda_temp_1);
        int high = csharp2cuda_i32_shr(at, 6);
        unsigned long long csharp2cuda_temp_2 = (words)[csharp2cuda_i32_add(top, high)];
#line 201 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long above = ((csharp2cuda_temp_2) & (csharp2cuda_u64_shl((~(1ull)), csharp2cuda_i32_and(at, 63))));
        while (true)
#line 202 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 202 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((above) == (0ull))))
#line 202 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            {
                int* csharp2cuda_temp_3 = &(high);
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                unsigned long long* csharp2cuda_temp_4 = &(above);
#line 205 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                unsigned long long csharp2cuda_temp_5 = (words)[csharp2cuda_i32_add(top, high)];
#line 205 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 203 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            }
#line 202 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 207 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* csharp2cuda_temp_6 = &(at);
#line 207 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Lowest_bb4ed6daab9b9dfb(above);
#line 207 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_i32_add(csharp2cuda_i32_shl(high, 6), csharp2cuda_temp_7));
        unsigned long long* csharp2cuda_temp_8 = &(bits);
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_9 = (words)[csharp2cuda_i32_add(summary, at)];
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 198 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 210 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Lowest_bb4ed6daab9b9dfb(bits);
#line 210 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(at, 6), csharp2cuda_temp_10);
#line 193 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(unsigned long long* words, int capacity, int rank)
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    int word = csharp2cuda_i32_shr(rank, 6);
    unsigned long long csharp2cuda_temp_0 = (words)[word];
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (csharp2cuda_u64_shl((~(1ull)), csharp2cuda_i32_and(rank, 63))));
    if (((bits) == (0ull)))
    {
        int* csharp2cuda_temp_1 = &(word);
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_NextWord_726e83fc9baabf48(words, capacity, word);
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
        unsigned long long* csharp2cuda_temp_3 = &(bits);
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_4 = (words)[word];
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Lowest_bb4ed6daab9b9dfb(bits);
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), csharp2cuda_temp_5);
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 16 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PlainWordCount_f66d49f04bcc7f1a(int capacity)
#line 16 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 16 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_shr(csharp2cuda_i32_add(capacity, 63), 6);
#line 16 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 214 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PreviousWord_4adcb25008739428(unsigned long long* words, int capacity, int word)
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    int summary = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PlainWordCount_f66d49f04bcc7f1a(capacity);
    int at = csharp2cuda_i32_shr(word, 6);
    unsigned long long csharp2cuda_temp_0 = (words)[csharp2cuda_i32_add(summary, at)];
#line 218 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(word, 63))) - (1ull))));
    if (((bits) == (0ull)))
    {
        int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_SummaryCount_d5973e407a893fb2(capacity);
#line 221 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int top = csharp2cuda_i32_add(summary, csharp2cuda_temp_1);
        int high = csharp2cuda_i32_shr(at, 6);
        unsigned long long csharp2cuda_temp_2 = (words)[csharp2cuda_i32_add(top, high)];
#line 223 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long below = ((csharp2cuda_temp_2) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(at, 63))) - (1ull))));
        while (true)
#line 224 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 224 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            if (!(((below) == (0ull))))
#line 224 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                break;
            {
                int* csharp2cuda_temp_3 = &(high);
#line 226 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_3));
                unsigned long long* csharp2cuda_temp_4 = &(below);
#line 227 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                unsigned long long csharp2cuda_temp_5 = (words)[csharp2cuda_i32_add(top, high)];
#line 227 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 225 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            }
#line 224 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 229 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* csharp2cuda_temp_6 = &(at);
#line 229 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Highest_5e9ecdf1df38c3af(below);
#line 229 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_i32_add(csharp2cuda_i32_shl(high, 6), csharp2cuda_temp_7));
        unsigned long long* csharp2cuda_temp_8 = &(bits);
#line 230 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_9 = (words)[csharp2cuda_i32_add(summary, at)];
#line 230 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 220 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 232 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Highest_5e9ecdf1df38c3af(bits);
#line 232 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(at, 6), csharp2cuda_temp_10);
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(unsigned long long* words, int capacity, int rank)
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    int word = csharp2cuda_i32_shr(rank, 6);
    unsigned long long csharp2cuda_temp_0 = (words)[word];
#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))) - (1ull))));
    if (((bits) == (0ull)))
    {
        int* csharp2cuda_temp_1 = &(word);
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PreviousWord_4adcb25008739428(words, capacity, word);
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
        unsigned long long* csharp2cuda_temp_3 = &(bits);
#line 148 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_4 = (words)[word];
#line 148 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Highest_5e9ecdf1df38c3af(bits);
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), csharp2cuda_temp_5);
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(unsigned long long* words, int* counts, int capacity, int rank)
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    int word = csharp2cuda_i32_shr(rank, 6);
    unsigned long long* csharp2cuda_temp_0 = &((words)[word]);
#line 59 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 59 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    (*(csharp2cuda_temp_0) = ((csharp2cuda_temp_1) & ((~(csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63)))))));
    unsigned long long csharp2cuda_temp_2 = (words)[word];
#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    if (((csharp2cuda_temp_2) == (0ull)))
    {
        int summary = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PlainWordCount_f66d49f04bcc7f1a(capacity);
        int at = csharp2cuda_i32_add(summary, csharp2cuda_i32_shr(word, 6));
        unsigned long long* csharp2cuda_temp_3 = &((words)[at]);
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        (*(csharp2cuda_temp_3) = ((csharp2cuda_temp_4) & ((~(csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(word, 63)))))));
        unsigned long long csharp2cuda_temp_5 = (words)[at];
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        if (((csharp2cuda_temp_5) == (0ull)))
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
            int csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_SummaryCount_d5973e407a893fb2(capacity);
#line 66 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long* csharp2cuda_temp_7 = &((words)[csharp2cuda_i32_add(csharp2cuda_i32_add(summary, csharp2cuda_temp_6), csharp2cuda_i32_shr(word, 12))]);
#line 66 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 66 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_7) = ((csharp2cuda_temp_8) & ((~(csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(csharp2cuda_i32_shr(word, 6), 63)))))));
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    if (((((void*)(counts))) == (((void*)(nullptr)))))
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
        return;
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_9 = &((counts)[csharp2cuda_i32_shr(rank, 14)]);
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
    int csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 71 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_11 = &((counts)[csharp2cuda_i32_add(csharp2cuda_temp_10, csharp2cuda_i32_shr(rank, 9))]);
#line 71 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_11));
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Retreat_edb94c5fed0ad2d0(unsigned long long* words, int capacity, int rank, int count)
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    if (((count) == (0)))
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
        return rank;
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 177 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shr(rank, 6);
    unsigned long long csharp2cuda_temp_0 = (words)[word];
#line 178 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))) - (1ull))));
    int members = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(bits)));
    while (true)
#line 180 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 180 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        if (!(((count) > (members))))
#line 180 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            break;
        {
            int* csharp2cuda_temp_1 = &(count);
#line 182 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 182 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_i32_sub(csharp2cuda_temp_2, members));
            int* csharp2cuda_temp_3 = &(word);
#line 183 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_PreviousWord_4adcb25008739428(words, capacity, word);
#line 183 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
            unsigned long long* csharp2cuda_temp_5 = &(bits);
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_6 = (words)[word];
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
            int* csharp2cuda_temp_7 = &(members);
#line 185 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((unsigned long long)(bits)));
#line 185 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 181 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        }
#line 180 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    }
#line 187 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_9 = &(bits);
#line 187 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(csharp2cuda_temp_9, ((int*)(nullptr)), 0, csharp2cuda_i32_sub(members, count));
#line 187 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), csharp2cuda_temp_10);
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_SummaryCount_d5973e407a893fb2(int capacity)
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_shr(csharp2cuda_i32_add(capacity, 4095), 12);
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(long long capacity)
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
    return csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_shr(csharp2cuda_i64_add(capacity, 63LL), 6), csharp2cuda_i64_shr(csharp2cuda_i64_add(capacity, 4095LL), 12)), csharp2cuda_i64_shr(csharp2cuda_i64_add(capacity, 262143LL), 18));
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
}

#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Advance_4e03fb68e290ec5d(float* x, float* y, int end, int width, float* held, int* tally)
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    int gone = csharp2cuda_i32_sub(end, width);
    int* csharp2cuda_temp_0 = &((tally)[68]);
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_BadRow_9f00b49f4af44abc(x, y, end);
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_BadRow_9f00b49f4af44abc(x, y, gone);
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, csharp2cuda_i32_sub(csharp2cuda_temp_2, csharp2cuda_temp_3)));
    int distances = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_LagCount_98c470fca4c71aca(width);
    {
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int index = 0;
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        while (true)
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (!(((index) < (distances))))
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                break;
            {
                int lag = (tally)[csharp2cuda_i32_add(70, index)];
                cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Change_2f64461723d3df5d(x, y, gone, csharp2cuda_i32_add(gone, lag), false, held, tally);
                cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Change_2f64461723d3df5d(x, y, csharp2cuda_i32_sub(end, lag), end, true, held, tally);
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int* csharp2cuda_temp_4 = &(index);
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_BadRow_9f00b49f4af44abc(float* x, float* y, int row)
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float csharp2cuda_temp_0 = (x)[row];
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    bool csharp2cuda_temp_1;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (isfinite(csharp2cuda_temp_0))
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        float csharp2cuda_temp_2 = (y)[row];
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_1 = isfinite(csharp2cuda_temp_2);
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_1 = false;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int csharp2cuda_temp_3;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (csharp2cuda_temp_1)
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_3 = 0;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_3 = 1;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    return csharp2cuda_temp_3;
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Begin_5a4474c4d888063e(float* x, float* y, int end, int width, float* held, int* tally)
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    int distances = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_LagCount_98c470fca4c71aca(width);
    int previous = 0;
    {
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int index = 0;
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        while (true)
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (!(((index) < (distances))))
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                break;
            {
                int* csharp2cuda_temp_1 = &(previous);
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_1) = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_NextLag_30e5fb46b164ae70(width, index, previous));
                int* csharp2cuda_temp_2 = &((tally)[csharp2cuda_i32_add(70, index)]);
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_2) = previous);
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int* csharp2cuda_temp_3 = &((tally)[64]);
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_3) = 0);
    int* csharp2cuda_temp_4 = &((tally)[65]);
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_4) = 0);
    int* csharp2cuda_temp_5 = &((tally)[66]);
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_5) = 0);
    int* csharp2cuda_temp_6 = &((tally)[67]);
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_6) = 0);
    int* csharp2cuda_temp_7 = &((tally)[68]);
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_7) = 0);
    int* csharp2cuda_temp_8 = &((tally)[69]);
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_8) = 0);
    float* csharp2cuda_temp_9 = &((held)[64]);
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_9) = __int_as_float(csharp2cuda_i32_from_bits(0xff800000u)));
    float* csharp2cuda_temp_10 = &((held)[65]);
#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_10) = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u)));
    int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
    {
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int row = first;
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        while (true)
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (!(((row) <= (end))))
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                break;
            int* csharp2cuda_temp_12 = &((tally)[68]);
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int csharp2cuda_temp_14 = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_BadRow_9f00b49f4af44abc(x, y, row);
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, csharp2cuda_temp_14));
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int* csharp2cuda_temp_11 = &(row);
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int index = 0;
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        while (true)
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (!(((index) < (distances))))
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                break;
            {
                int lag = (tally)[csharp2cuda_i32_add(70, index)];
                {
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    int right = csharp2cuda_i32_add(first, lag);
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    while (true)
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    {
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        if (!(((right) <= (end))))
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            break;
                        cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Change_2f64461723d3df5d(x, y, csharp2cuda_i32_sub(right, lag), right, true, held, tally);
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        int* csharp2cuda_temp_16 = &(right);
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    }
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                }
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int* csharp2cuda_temp_15 = &(index);
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 368 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Bisect_97475ef32a7550a7(float* x, float* y, int end, int width, int* tally, int low, int high, int target)
#line 369 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
    int distances = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_LagCount_98c470fca4c71aca(width);
    while (true)
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (!(((low) < (high))))
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            break;
        {
            float trial = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_FromOrdinal_f910c9d945ae77b2(csharp2cuda_i32_add(low, csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_i64_sub(((long long)(high)), ((long long)(low))), 1))));
            int notAbove = 0;
            float largest = __int_as_float(csharp2cuda_i32_from_bits(0xff800000u));
            float smallest = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u));
            {
#line 378 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int index = 0;
#line 378 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                while (true)
#line 378 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                {
#line 378 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    if (!(((index) < (distances))))
#line 378 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        break;
                    {
                        int lag = (tally)[csharp2cuda_i32_add(70, index)];
                        {
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            int right = csharp2cuda_i32_add(first, lag);
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            while (true)
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            {
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                if (!(((right) <= (end))))
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    break;
                                {
                                    float slope = 0.0f;
                                    float* csharp2cuda_temp_2 = &(slope);
#line 384 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Classify_7b247b575072160f(x, y, csharp2cuda_i32_sub(right, lag), right, csharp2cuda_temp_2);
#line 384 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    if (((csharp2cuda_temp_3) != (0)))
#line 384 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    {
                                        goto csharp2cuda_for_continue_0;
#line 384 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    }
#line 386 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    if (((slope) <= (trial)))
                                    {
                                        int* csharp2cuda_temp_4 = &(notAbove);
#line 388 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                                        if (((slope) > (largest)))
#line 389 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                        {
                                            float* csharp2cuda_temp_5 = &(largest);
#line 390 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                            (*(csharp2cuda_temp_5) = slope);
#line 389 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                        }
#line 387 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    }
#line 386 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    else
#line 386 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    {
#line 392 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                        if (((slope) < (smallest)))
                                        {
                                            float* csharp2cuda_temp_6 = &(smallest);
#line 394 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                            (*(csharp2cuda_temp_6) = slope);
#line 393 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                        }
#line 386 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                    }
#line 382 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                }
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                csharp2cuda_for_continue_0:
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                int* csharp2cuda_temp_1 = &(right);
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            }
#line 381 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        }
#line 379 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    }
#line 378 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    int* csharp2cuda_temp_0 = &(index);
#line 378 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 378 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                }
#line 378 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 399 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int distance = csharp2cuda_i32_sub(csharp2cuda_i32_sub(notAbove, 1), target);
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int csharp2cuda_temp_7 = csharp2cuda_i32_div(64, 4);
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            bool csharp2cuda_temp_8;
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (((distance) >= (csharp2cuda_i32_neg(csharp2cuda_temp_7))))
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_9 = csharp2cuda_i32_div(64, 4);
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_temp_8 = ((distance) <= (csharp2cuda_temp_9));
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            else
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_temp_8 = false;
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (csharp2cuda_temp_8)
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
                return trial;
#line 402 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (((notAbove) > (target)))
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
                int* csharp2cuda_temp_10 = &(high);
#line 405 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_10) = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Ordinal_1770927dd6118482(largest));
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            else
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
#line 407 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int* csharp2cuda_temp_11 = &(low);
#line 407 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_11) = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Ordinal_1770927dd6118482(smallest));
#line 404 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 373 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 372 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 410 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_FromOrdinal_f910c9d945ae77b2(low);
#line 369 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 180 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Change_2f64461723d3df5d(float* x, float* y, int left, int right, bool enters, float* held, int* tally)
#line 181 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    float slope = 0.0f;
    float* csharp2cuda_temp_0 = &(slope);
#line 183 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int kind = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Classify_7b247b575072160f(x, y, left, right, csharp2cuda_temp_0);
    if (((kind) == (2)))
    {
        int* csharp2cuda_temp_1 = &((tally)[69]);
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int csharp2cuda_temp_3;
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (enters)
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_3 = 1;
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        else
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_3 = csharp2cuda_i32_neg(1);
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 185 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 188 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (((kind) == (0)))
        {
            if (enters)
            {
                int* csharp2cuda_temp_4 = &((tally)[67]);
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Enter_7e388025be643d0d(slope, false, 0.0f, held, tally);
#line 191 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            else
#line 196 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
                int* csharp2cuda_temp_5 = &((tally)[67]);
#line 197 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Leave_19bee21a859fbea0(slope, held, tally);
#line 196 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 189 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 181 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 164 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Classify_7b247b575072160f(float* x, float* y, int left, int right, float* slope)
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    float csharp2cuda_temp_0 = (x)[right];
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float csharp2cuda_temp_1 = (x)[left];
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float difference = __fsub_rn(csharp2cuda_temp_0, csharp2cuda_temp_1);
    if ((!(isfinite(difference))))
#line 167 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 2;
#line 167 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((difference) == (0.0f)))
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 1;
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 171 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float csharp2cuda_temp_2 = (y)[right];
#line 171 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float csharp2cuda_temp_3 = (y)[left];
#line 171 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float rise = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
    float quotient = __fdiv_rn(rise, difference);
    if ((!(isfinite(quotient))))
#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 2;
#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float* csharp2cuda_temp_4 = slope;
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_4) = __fadd_rn(quotient, 0.0f));
    return 0;
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 205 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Enter_7e388025be643d0d(float slope, bool collecting, float pivot, float* held, int* tally)
#line 206 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    while (true)
#line 207 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 207 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (!(true))
#line 207 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            break;
        {
            float csharp2cuda_temp_0 = (held)[64];
#line 209 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (((slope) <= (csharp2cuda_temp_0)))
            {
                int* csharp2cuda_temp_1 = &((tally)[64]);
#line 211 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                return;
#line 210 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            float csharp2cuda_temp_2 = (held)[65];
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (((slope) >= (csharp2cuda_temp_2)))
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
                return;
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int count = (tally)[65];
            int at = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Find_d1fe2584eebc40fa(slope, held, count);
            bool csharp2cuda_temp_3;
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (((at) < (count)))
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                float csharp2cuda_temp_4 = (held)[at];
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_temp_3 = ((csharp2cuda_temp_4) == (slope));
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            else
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_temp_3 = false;
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (csharp2cuda_temp_3)
            {
                int* csharp2cuda_temp_5 = &((tally)[at]);
#line 221 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
                int* csharp2cuda_temp_6 = &((tally)[66]);
#line 222 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                return;
#line 220 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 226 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            bool full;
            bool top;
            if (collecting)
            {
                int notAbove = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Find_d1fe2584eebc40fa(pivot, held, count);
                bool csharp2cuda_temp_7;
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                if (((notAbove) < (count)))
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                {
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    float csharp2cuda_temp_8 = (held)[notAbove];
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    csharp2cuda_temp_7 = ((csharp2cuda_temp_8) == (pivot));
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                }
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                else
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                {
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    csharp2cuda_temp_7 = false;
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                }
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                if (csharp2cuda_temp_7)
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                {
                    int* csharp2cuda_temp_9 = &(notAbove);
#line 232 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                }
#line 233 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                bool* csharp2cuda_temp_10 = &(top);
#line 233 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_10) = ((slope) > (pivot)));
                bool* csharp2cuda_temp_11 = &(full);
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_12;
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                if (top)
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                {
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    csharp2cuda_temp_12 = csharp2cuda_i32_sub(count, notAbove);
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                }
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                else
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                {
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    csharp2cuda_temp_12 = notAbove;
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                }
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_13 = csharp2cuda_i32_div(64, 2);
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_11) = ((csharp2cuda_temp_12) == (csharp2cuda_temp_13)));
#line 229 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 228 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            else
#line 237 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
                bool* csharp2cuda_temp_14 = &(full);
#line 238 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_14) = ((count) == (64)));
#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                bool* csharp2cuda_temp_15 = &(top);
#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_16 = (tally)[67];
#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_17 = (tally)[64];
#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_18 = (tally)[66];
#line 241 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_15) = ((csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(csharp2cuda_i32_shr(csharp2cuda_i32_sub(csharp2cuda_temp_16, 1), 1), csharp2cuda_temp_17))) < (csharp2cuda_temp_18)));
#line 237 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 244 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if ((!(full)))
            {
                {
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    int index = count;
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    while (true)
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    {
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        if (!(((index) > (at))))
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            break;
                        {
                            float* csharp2cuda_temp_20 = &((held)[index]);
#line 248 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            float csharp2cuda_temp_21 = (held)[csharp2cuda_i32_sub(index, 1)];
#line 248 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            (*(csharp2cuda_temp_20) = csharp2cuda_temp_21);
                            int* csharp2cuda_temp_22 = &((tally)[index]);
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            int csharp2cuda_temp_23 = (tally)[csharp2cuda_i32_sub(index, 1)];
#line 249 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            (*(csharp2cuda_temp_22) = csharp2cuda_temp_23);
#line 247 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        }
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        int* csharp2cuda_temp_19 = &(index);
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_19));
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    }
#line 246 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                }
#line 252 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                float* csharp2cuda_temp_24 = &((held)[at]);
#line 252 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_24) = slope);
                int* csharp2cuda_temp_25 = &((tally)[at]);
#line 253 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_25) = 1);
                int* csharp2cuda_temp_26 = &((tally)[65]);
#line 254 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_26) = csharp2cuda_i32_add(count, 1));
                int* csharp2cuda_temp_27 = &((tally)[66]);
#line 255 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
                return;
#line 245 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 260 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (top)
            {
                float* csharp2cuda_temp_28 = &((held)[65]);
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                float csharp2cuda_temp_29 = (held)[csharp2cuda_i32_sub(count, 1)];
#line 262 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
                int* csharp2cuda_temp_30 = &((tally)[66]);
#line 263 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
#line 263 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_32 = (tally)[csharp2cuda_i32_sub(count, 1)];
#line 263 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_30) = csharp2cuda_i32_sub(csharp2cuda_temp_31, csharp2cuda_temp_32));
                int* csharp2cuda_temp_33 = &((tally)[65]);
#line 264 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_33) = csharp2cuda_i32_sub(count, 1));
#line 261 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 260 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            else
#line 267 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
                float* csharp2cuda_temp_34 = &((held)[64]);
#line 268 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                float csharp2cuda_temp_35 = (held)[0];
#line 268 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
                int* csharp2cuda_temp_36 = &((tally)[64]);
#line 269 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
#line 269 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_38 = (tally)[0];
#line 269 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_36) = csharp2cuda_i32_add(csharp2cuda_temp_37, csharp2cuda_temp_38));
                int* csharp2cuda_temp_39 = &((tally)[66]);
#line 270 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 270 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_41 = (tally)[0];
#line 270 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_39) = csharp2cuda_i32_sub(csharp2cuda_temp_40, csharp2cuda_temp_41));
                cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Remove_ea4f08110bb8f15d(0, held, tally);
#line 267 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 207 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 206 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 297 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Find_d1fe2584eebc40fa(float value, float* held, int count)
#line 298 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    int first = 0;
    int last = count;
    while (true)
#line 301 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 301 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (!(((first) < (last))))
#line 301 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            break;
        {
            int middle = csharp2cuda_i32_shr(csharp2cuda_i32_add(first, last), 1);
            float csharp2cuda_temp_0 = (held)[middle];
#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (((csharp2cuda_temp_0) < (value)))
#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
                int* csharp2cuda_temp_1 = &(first);
#line 305 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(middle, 1));
#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            else
#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            {
#line 307 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int* csharp2cuda_temp_2 = &(last);
#line 307 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_2) = middle);
#line 304 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 302 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 301 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 310 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    return first;
#line 298 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 420 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_FromOrdinal_f910c9d945ae77b2(int ordinal)
#line 420 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    int csharp2cuda_temp_0;
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((ordinal) < (0)))
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_or((-2147483647 - 1), csharp2cuda_i32_neg(ordinal));
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_0 = ordinal;
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 421 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    return __int_as_float(csharp2cuda_temp_0);
#line 420 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_LagCount_98c470fca4c71aca(int width)
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int csharp2cuda_temp_0;
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((width) <= (9)))
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(width, 1);
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_0 = 8;
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    return csharp2cuda_temp_0;
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 437 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_LagNumerator_1b93d71a4f9855be(int index)
#line 438 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    if (((index) == (0)))
#line 439 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 125;
#line 439 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 443 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((index) == (1)))
#line 443 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 207;
#line 443 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 447 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((index) == (2)))
#line 447 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 295;
#line 447 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 451 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((index) == (3)))
#line 451 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 373;
#line 451 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 455 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((index) == (4)))
#line 455 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 449;
#line 455 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 459 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((index) == (5)))
#line 459 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 536;
#line 459 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 463 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((index) == (6)))
#line 463 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return 627;
#line 463 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 465 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    return 731;
#line 438 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 276 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Leave_19bee21a859fbea0(float slope, float* held, int* tally)
#line 277 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    float csharp2cuda_temp_0 = (held)[64];
#line 278 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((slope) <= (csharp2cuda_temp_0)))
    {
        int* csharp2cuda_temp_1 = &((tally)[64]);
#line 280 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_1));
        return;
#line 279 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 287 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float csharp2cuda_temp_2 = (held)[65];
#line 287 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((slope) >= (csharp2cuda_temp_2)))
#line 287 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return;
#line 287 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 289 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int csharp2cuda_temp_3 = (tally)[65];
#line 289 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int at = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Find_d1fe2584eebc40fa(slope, held, csharp2cuda_temp_3);
    int* csharp2cuda_temp_4 = &((tally)[at]);
#line 290 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
    int* csharp2cuda_temp_5 = &((tally)[66]);
#line 291 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
    int csharp2cuda_temp_6 = (tally)[at];
#line 292 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((csharp2cuda_temp_6) == (0)))
#line 292 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Remove_ea4f08110bb8f15d(at, held, tally);
#line 292 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 277 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 425 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_NextLag_30e5fb46b164ae70(int width, int index, int previous)
#line 426 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    if (((width) <= (9)))
#line 427 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return csharp2cuda_i32_add(index, 1);
#line 427 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 429 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    long long numerator = ((long long)(cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_LagNumerator_1b93d71a4f9855be(index)));
    int raw = csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(width)), numerator), 512LL), 10));
    int csharp2cuda_temp_0;
#line 431 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((raw) > (previous)))
#line 431 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 431 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_0 = raw;
#line 431 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 431 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 431 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 431 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_add(previous, 1);
#line 431 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 431 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int lag = csharp2cuda_temp_0;
    bool csharp2cuda_temp_1;
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((csharp2cuda_i32_and(lag, 1)) != (csharp2cuda_i32_and(index, 1))))
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_i32_add(lag, 1)) < (csharp2cuda_i32_sub(width, csharp2cuda_i32_sub(csharp2cuda_i32_sub(8, 1), index))));
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_1 = false;
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (csharp2cuda_temp_1)
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        int* csharp2cuda_temp_2 = &(lag);
#line 433 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 432 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 434 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    return lag;
#line 426 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 414 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Ordinal_1770927dd6118482(float value)
#line 415 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    int bits = __float_as_int(value);
    int csharp2cuda_temp_0;
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((bits) < (0)))
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_neg(csharp2cuda_i32_and(bits, 2147483647));
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_0 = bits;
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 417 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    return csharp2cuda_temp_0;
#line 415 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 328 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Recentre_cfd01a83e61daa93(float* x, float* y, int end, int width, float* held, int* tally)
#line 329 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    int csharp2cuda_temp_0 = (tally)[67];
#line 330 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int target = csharp2cuda_i32_shr(csharp2cuda_i32_sub(csharp2cuda_temp_0, 1), 1);
    int csharp2cuda_temp_1 = (tally)[64];
#line 331 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int lower = csharp2cuda_i32_sub(target, csharp2cuda_temp_1);
    int csharp2cuda_temp_2 = (tally)[67];
#line 332 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int csharp2cuda_temp_3 = (tally)[64];
#line 332 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int upper = csharp2cuda_i32_sub(csharp2cuda_i32_shr(csharp2cuda_temp_2, 1), csharp2cuda_temp_3);
#line 334 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    bool above = ((lower) >= (0));
    int csharp2cuda_temp_4;
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (above)
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int csharp2cuda_temp_5 = (tally)[66];
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_4 = csharp2cuda_i32_add(csharp2cuda_i32_sub(upper, csharp2cuda_temp_5), 1);
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_4 = csharp2cuda_i32_neg(lower);
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 335 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int missing = csharp2cuda_temp_4;
    float csharp2cuda_temp_6;
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (above)
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_6 = (held)[65];
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_6 = (held)[64];
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 336 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float pivot = csharp2cuda_temp_6;
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int csharp2cuda_temp_7 = csharp2cuda_i32_div(64, 4);
#line 339 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((missing) > (csharp2cuda_temp_7)))
    {
        int count = (tally)[65];
        bool csharp2cuda_temp_8;
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (above)
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_8 = ((count) > (0));
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        else
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_8 = false;
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int csharp2cuda_temp_9;
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (csharp2cuda_temp_8)
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            float csharp2cuda_temp_10 = (held)[csharp2cuda_i32_sub(count, 1)];
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Ordinal_1770927dd6118482(csharp2cuda_temp_10);
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        else
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_9 = csharp2cuda_i32_neg(2139095039);
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 342 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int low = csharp2cuda_temp_9;
        bool csharp2cuda_temp_11;
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if ((!(above)))
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_11 = ((count) > (0));
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        else
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_11 = false;
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int csharp2cuda_temp_12;
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (csharp2cuda_temp_11)
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            float csharp2cuda_temp_13 = (held)[0];
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_12 = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Ordinal_1770927dd6118482(csharp2cuda_temp_13);
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        else
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_temp_12 = 2139095039;
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 343 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int high = csharp2cuda_temp_12;
        float* csharp2cuda_temp_14 = &(pivot);
#line 344 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        float csharp2cuda_temp_15 = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Bisect_97475ef32a7550a7(x, y, end, width, tally, low, high, target);
#line 344 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 340 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 347 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int* csharp2cuda_temp_16 = &((tally)[64]);
#line 347 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_16) = 0);
    int* csharp2cuda_temp_17 = &((tally)[65]);
#line 348 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_17) = 0);
    int* csharp2cuda_temp_18 = &((tally)[66]);
#line 349 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_18) = 0);
    float* csharp2cuda_temp_19 = &((held)[64]);
#line 350 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_19) = __int_as_float(csharp2cuda_i32_from_bits(0xff800000u)));
    float* csharp2cuda_temp_20 = &((held)[65]);
#line 351 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_20) = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u)));
    int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
    int distances = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_LagCount_98c470fca4c71aca(width);
    {
#line 354 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int index = 0;
#line 354 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        while (true)
#line 354 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 354 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (!(((index) < (distances))))
#line 354 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                break;
            {
                int lag = (tally)[csharp2cuda_i32_add(70, index)];
                {
#line 357 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    int right = csharp2cuda_i32_add(first, lag);
#line 357 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    while (true)
#line 357 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    {
#line 357 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        if (!(((right) <= (end))))
#line 357 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            break;
                        {
                            float slope = 0.0f;
                            float* csharp2cuda_temp_23 = &(slope);
#line 360 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            int csharp2cuda_temp_24 = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Classify_7b247b575072160f(x, y, csharp2cuda_i32_sub(right, lag), right, csharp2cuda_temp_23);
#line 360 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            if (((csharp2cuda_temp_24) == (0)))
#line 360 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            {
                                cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Enter_7e388025be643d0d(slope, true, pivot, held, tally);
#line 360 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                            }
#line 358 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        }
#line 357 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        int* csharp2cuda_temp_22 = &(right);
#line 357 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 357 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                    }
#line 357 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                }
#line 355 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 354 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int* csharp2cuda_temp_21 = &(index);
#line 354 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 354 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 354 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 329 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 313 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Remove_ea4f08110bb8f15d(int at, float* held, int* tally)
#line 314 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    int csharp2cuda_temp_0 = (tally)[65];
#line 315 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int count = csharp2cuda_i32_sub(csharp2cuda_temp_0, 1);
    {
#line 316 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int index = at;
#line 316 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        while (true)
#line 316 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        {
#line 316 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            if (!(((index) < (count))))
#line 316 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                break;
            {
                float* csharp2cuda_temp_2 = &((held)[index]);
#line 318 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                float csharp2cuda_temp_3 = (held)[csharp2cuda_i32_add(index, 1)];
#line 318 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
                int* csharp2cuda_temp_4 = &((tally)[index]);
#line 319 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                int csharp2cuda_temp_5 = (tally)[csharp2cuda_i32_add(index, 1)];
#line 319 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 317 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            }
#line 316 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 316 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 316 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 316 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 322 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int* csharp2cuda_temp_6 = &((tally)[65]);
#line 322 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_6) = count);
#line 314 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Value_41f7dca46d3f1b4a(float* x, float* y, int end, int width, float* held, int* tally, float* value)
#line 122 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
{
    int slopes = (tally)[67];
    int csharp2cuda_temp_0 = (tally)[68];
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    bool csharp2cuda_temp_1;
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (!(((csharp2cuda_temp_0) != (0))))
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int csharp2cuda_temp_2 = (tally)[69];
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) != (0));
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_1 = true;
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    bool csharp2cuda_temp_3;
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (!(csharp2cuda_temp_1))
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_3 = ((slopes) <= (0));
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_3 = true;
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (csharp2cuda_temp_3)
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return false;
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int csharp2cuda_temp_4 = (tally)[64];
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int lower = csharp2cuda_i32_sub(csharp2cuda_i32_shr(csharp2cuda_i32_sub(slopes, 1), 1), csharp2cuda_temp_4);
    int csharp2cuda_temp_5 = (tally)[64];
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int upper = csharp2cuda_i32_sub(csharp2cuda_i32_shr(slopes, 1), csharp2cuda_temp_5);
    bool csharp2cuda_temp_6;
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (!(((lower) < (0))))
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int csharp2cuda_temp_7 = (tally)[66];
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_6 = ((upper) >= (csharp2cuda_temp_7));
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    else
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        csharp2cuda_temp_6 = true;
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (csharp2cuda_temp_6)
    {
        cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Recentre_cfd01a83e61daa93(x, y, end, width, held, tally);
        int* csharp2cuda_temp_8 = &(lower);
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int csharp2cuda_temp_9 = (tally)[64];
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        (*(csharp2cuda_temp_8) = csharp2cuda_i32_sub(csharp2cuda_i32_shr(csharp2cuda_i32_sub(slopes, 1), 1), csharp2cuda_temp_9));
        int* csharp2cuda_temp_10 = &(upper);
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        int csharp2cuda_temp_11 = (tally)[64];
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        (*(csharp2cuda_temp_10) = csharp2cuda_i32_sub(csharp2cuda_i32_shr(slopes, 1), csharp2cuda_temp_11));
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    int at = 0;
    int passed = (tally)[0];
    while (true)
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (!(((passed) <= (lower))))
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            break;
        {
            int* csharp2cuda_temp_12 = &(at);
#line 140 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
            int* csharp2cuda_temp_13 = &(passed);
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int csharp2cuda_temp_15 = (tally)[at];
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, csharp2cuda_temp_15));
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float median = (held)[at];
    while (true)
#line 145 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
#line 145 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        if (!(((passed) <= (upper))))
#line 145 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            break;
        {
            int* csharp2cuda_temp_16 = &(at);
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
            int* csharp2cuda_temp_17 = &(passed);
#line 148 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 148 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            int csharp2cuda_temp_19 = (tally)[at];
#line 148 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
            (*(csharp2cuda_temp_17) = csharp2cuda_i32_add(csharp2cuda_temp_18, csharp2cuda_temp_19));
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        }
#line 145 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if (((csharp2cuda_i32_and(slopes, 1)) == (0)))
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        float* csharp2cuda_temp_20 = &(median);
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        float csharp2cuda_temp_21 = (held)[at];
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
        (*(csharp2cuda_temp_20) = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Middle_4101ada154a1b958(median, csharp2cuda_temp_21));
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    if ((!(isfinite(median))))
#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    {
        return false;
#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    }
#line 155 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    float* csharp2cuda_temp_22 = value;
#line 155 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
    (*(csharp2cuda_temp_22) = median);
    return true;
#line 122 "../../Supprocom.MathBlocks/Core/Order/MathBlockTheilSen.cs"
}

#line 101 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Add_f9aee319a006c9b4(long long* state, int* tally, float value, int sign, bool squares)
#line 102 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
{
    int bits = __float_as_int(value);
    int biased = csharp2cuda_i32_and(csharp2cuda_i32_shr(bits, 23), 255);
#line 107 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((biased) == (255)))
    {
        int* csharp2cuda_temp_0 = &((tally)[0]);
#line 109 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 109 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, sign));
        return;
#line 108 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int csharp2cuda_temp_2;
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((biased) != (0)))
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_2 = 8388608u;
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_2 = 0u;
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 115 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int significand = ((((unsigned int)(csharp2cuda_i32_and(bits, 8388607)))) | (csharp2cuda_temp_2));
    if (((significand) == (0u)))
#line 116 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        return;
#line 116 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int csharp2cuda_temp_3;
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((biased) == (0)))
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_3 = 0;
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_3 = csharp2cuda_i32_sub(biased, 1);
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 118 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int shift = csharp2cuda_temp_3;
    int chunk = csharp2cuda_i32_shr(shift, 5);
    int csharp2cuda_temp_4 = (tally)[1];
#line 120 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((chunk) < (csharp2cuda_temp_4)))
#line 120 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        int* csharp2cuda_temp_5 = &((tally)[1]);
#line 121 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_5) = chunk);
#line 120 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 122 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int csharp2cuda_temp_6 = (tally)[2];
#line 122 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((chunk) > (csharp2cuda_temp_6)))
#line 122 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        int* csharp2cuda_temp_7 = &((tally)[2]);
#line 123 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_7) = chunk);
#line 122 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 124 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned long long wide = csharp2cuda_u64_shl(((unsigned long long)(significand)), csharp2cuda_i32_and(shift, 31));
    int csharp2cuda_temp_8;
#line 125 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((bits) < (0)))
#line 125 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 125 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_8 = csharp2cuda_i32_neg(sign);
#line 125 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 125 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 125 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 125 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_8 = sign;
#line 125 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 125 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long direction = ((long long)(csharp2cuda_temp_8));
    long long* csharp2cuda_temp_9 = &((state)[chunk]);
#line 126 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 126 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, csharp2cuda_i64_mul(direction, ((long long)(((unsigned int)(wide)))))));
    long long* csharp2cuda_temp_11 = &((state)[csharp2cuda_i32_add(chunk, 1)]);
#line 127 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 127 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_11) = csharp2cuda_i64_add(csharp2cuda_temp_12, csharp2cuda_i64_mul(direction, csharp2cuda_i64_from_bits(csharp2cuda_u64_shr(wide, 32)))));
    if ((!(squares)))
#line 128 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        return;
#line 128 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 131 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned long long square = ((((unsigned long long)(significand))) * (((unsigned long long)(significand))));
    int position = csharp2cuda_i32_add(shift, shift);
    int offset = csharp2cuda_i32_and(position, 31);
#line 135 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int target = csharp2cuda_i32_add(10, csharp2cuda_i32_shr(position, 5));
    unsigned long long rest = csharp2cuda_u64_shr(square, csharp2cuda_i32_sub(32, offset));
    long long* csharp2cuda_temp_13 = &((state)[target]);
#line 137 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 137 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_13) = csharp2cuda_i64_add(csharp2cuda_temp_14, csharp2cuda_i64_mul(((long long)(sign)), ((long long)(((unsigned int)(csharp2cuda_u64_shl(square, offset))))))));
    long long* csharp2cuda_temp_15 = &((state)[csharp2cuda_i32_add(target, 1)]);
#line 138 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 138 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_15) = csharp2cuda_i64_add(csharp2cuda_temp_16, csharp2cuda_i64_mul(((long long)(sign)), ((long long)(((unsigned int)(rest)))))));
    long long* csharp2cuda_temp_17 = &((state)[csharp2cuda_i32_add(target, 2)]);
#line 139 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 139 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_17) = csharp2cuda_i64_add(csharp2cuda_temp_18, csharp2cuda_i64_mul(((long long)(sign)), csharp2cuda_i64_from_bits(csharp2cuda_u64_shr(rest, 32)))));
#line 102 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
}

#line 369 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Divide_10253b356ad6d310(unsigned int* quotient, unsigned int* words)
#line 370 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
{
#line 373 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int csharp2cuda_temp_0 = (words)[0];
#line 373 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((csharp2cuda_temp_0) == (1u)))
#line 373 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        return false;
#line 373 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 375 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int csharp2cuda_temp_1 = (words)[1];
#line 375 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int shift = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
    unsigned int divisor = (words)[2];
#line 378 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int reciprocal = (words)[3];
#line 380 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int csharp2cuda_temp_2 = (quotient)[3];
#line 380 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int rest = ((unsigned int)(csharp2cuda_u64_shr(((unsigned long long)(csharp2cuda_temp_2)), csharp2cuda_i32_sub(32, shift))));
    {
#line 381 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int index = 3;
#line 381 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 381 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 381 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((index) >= (0))))
#line 381 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            {
                unsigned int csharp2cuda_temp_4 = (quotient)[index];
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                unsigned int csharp2cuda_temp_5;
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                if (((index) > (0)))
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                {
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    csharp2cuda_temp_5 = (quotient)[csharp2cuda_i32_sub(index, 1)];
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                }
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                else
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                {
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    csharp2cuda_temp_5 = 0u;
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                }
#line 383 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                unsigned long long pair = ((csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_4)), 32)) | (((unsigned long long)(csharp2cuda_temp_5))));
                unsigned int part = ((unsigned int)(csharp2cuda_u64_shr(pair, csharp2cuda_i32_sub(32, shift))));
                unsigned long long estimate = ((((((unsigned long long)(reciprocal))) * (((unsigned long long)(rest))))) + (((csharp2cuda_u64_shl(((unsigned long long)(rest)), 32)) | (((unsigned long long)(part))))));
                unsigned int digit = ((((unsigned int)(csharp2cuda_u64_shr(estimate, 32)))) + (1u));
                unsigned int next = ((part) - (((digit) * (divisor))));
                if (((next) > (((unsigned int)(estimate)))))
                {
                    unsigned int* csharp2cuda_temp_6 = &(digit);
#line 390 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    unsigned int csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 390 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    (*(csharp2cuda_temp_6) = ((csharp2cuda_temp_7) - (1u)));
                    unsigned int* csharp2cuda_temp_8 = &(next);
#line 391 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    unsigned int csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 391 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    (*(csharp2cuda_temp_8) = ((csharp2cuda_temp_9) + (divisor)));
#line 389 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                }
#line 394 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                if (((next) >= (divisor)))
                {
                    unsigned int* csharp2cuda_temp_10 = &(digit);
#line 396 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    unsigned int csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 396 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    (*(csharp2cuda_temp_10) = ((csharp2cuda_temp_11) + (1u)));
                    unsigned int* csharp2cuda_temp_12 = &(next);
#line 397 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    unsigned int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 397 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    (*(csharp2cuda_temp_12) = ((csharp2cuda_temp_13) - (divisor)));
#line 395 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                }
#line 400 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                unsigned int* csharp2cuda_temp_14 = &((quotient)[index]);
#line 400 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                (*(csharp2cuda_temp_14) = digit);
                unsigned int* csharp2cuda_temp_15 = &(rest);
#line 401 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                (*(csharp2cuda_temp_15) = next);
#line 382 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 381 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_3 = &(index);
#line 381 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_3));
#line 381 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 381 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 404 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    return ((rest) != (0u));
#line 370 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
}

#line 229 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Load_4f20edb48a6287c9(long long* chunks, int first, int last, unsigned int* parts)
#line 230 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
{
    long long carry = 0LL;
    {
#line 232 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int index = first;
#line 232 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 232 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 232 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((index) <= (last))))
#line 232 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            {
                long long csharp2cuda_temp_1 = (chunks)[index];
#line 234 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                long long current = csharp2cuda_i64_add(csharp2cuda_temp_1, carry);
                unsigned int* csharp2cuda_temp_2 = &((parts)[index]);
#line 235 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                (*(csharp2cuda_temp_2) = ((unsigned int)(current)));
                long long* csharp2cuda_temp_3 = &(carry);
#line 236 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                (*(csharp2cuda_temp_3) = csharp2cuda_i64_shr(current, 32));
#line 233 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 232 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 232 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 232 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 232 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 239 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int* csharp2cuda_temp_4 = &((parts)[csharp2cuda_i32_add(last, 1)]);
#line 239 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_4) = ((unsigned int)(carry)));
    if (((carry) >= (0LL)))
#line 240 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        return false;
#line 240 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 242 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned long long borrow = 1ull;
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int index = first;
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((index) <= (csharp2cuda_i32_add(last, 1)))))
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            {
                unsigned int csharp2cuda_temp_6 = (parts)[index];
#line 247 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                unsigned long long current = ((((unsigned long long)((~(csharp2cuda_temp_6))))) + (borrow));
                unsigned int* csharp2cuda_temp_7 = &((parts)[index]);
#line 248 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                (*(csharp2cuda_temp_7) = ((unsigned int)(current)));
                unsigned long long* csharp2cuda_temp_8 = &(borrow);
#line 249 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                (*(csharp2cuda_temp_8) = csharp2cuda_u64_shr(current, 32));
#line 246 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_5 = &(index);
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 245 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 252 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    return true;
#line 230 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
}

#line 144 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Read_740d542bbe696de5(long long* state, int* tally, int width, int statistic, unsigned int* divisors, unsigned int* parts, long long* chunks, int* half)
#line 145 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
{
    int csharp2cuda_temp_0 = (tally)[0];
#line 146 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((csharp2cuda_temp_0) != (0)))
#line 146 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        return __int_as_float(2143289344);
#line 146 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 148 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int low = (tally)[1];
    int high = (tally)[2];
    if (((low) > (high)))
    {
        int* csharp2cuda_temp_1 = &(low);
#line 152 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_1) = 0);
        int* csharp2cuda_temp_2 = &(high);
#line 153 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_2) = 0);
#line 151 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 160 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long* squareChunks = csharp2cuda_pointer_add(state, 10);
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    while (true)
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        bool csharp2cuda_temp_3;
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (((high) > (low)))
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            long long csharp2cuda_temp_4 = (state)[csharp2cuda_i32_add(high, 1)];
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_3 = ((csharp2cuda_temp_4) == (0LL));
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_3 = false;
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        bool csharp2cuda_temp_5;
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (csharp2cuda_temp_3)
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            long long csharp2cuda_temp_6 = (squareChunks)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, high), 2)];
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_5 = ((csharp2cuda_temp_6) == (0LL));
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_5 = false;
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        bool csharp2cuda_temp_7;
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (csharp2cuda_temp_5)
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            long long csharp2cuda_temp_8 = (squareChunks)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, high), 3)];
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_7 = ((csharp2cuda_temp_8) == (0LL));
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_7 = false;
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (!(csharp2cuda_temp_7))
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            break;
        int* csharp2cuda_temp_9 = &(high);
#line 163 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
#line 162 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    while (true)
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        bool csharp2cuda_temp_10;
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (((low) < (high)))
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            long long csharp2cuda_temp_11 = (state)[low];
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_10 = ((csharp2cuda_temp_11) == (0LL));
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_10 = false;
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        bool csharp2cuda_temp_12;
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (csharp2cuda_temp_10)
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            long long csharp2cuda_temp_13 = (squareChunks)[csharp2cuda_i32_mul(2, low)];
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_12 = ((csharp2cuda_temp_13) == (0LL));
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_12 = false;
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        bool csharp2cuda_temp_14;
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (csharp2cuda_temp_12)
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            long long csharp2cuda_temp_15 = (squareChunks)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, low), 1)];
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_14 = ((csharp2cuda_temp_15) == (0LL));
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_14 = false;
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (!(csharp2cuda_temp_14))
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            break;
        int* csharp2cuda_temp_16 = &(low);
#line 165 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 164 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 166 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int csharp2cuda_temp_17 = (tally)[1];
#line 166 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int csharp2cuda_temp_18 = (tally)[2];
#line 166 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((csharp2cuda_temp_17) <= (csharp2cuda_temp_18)))
    {
        int* csharp2cuda_temp_19 = &((tally)[1]);
#line 168 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_19) = low);
        int* csharp2cuda_temp_20 = &((tally)[2]);
#line 169 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_20) = high);
#line 167 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 172 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int* sum = parts;
#line 174 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int* quotient = csharp2cuda_pointer_add(parts, 50);
    bool negative = cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Load_4f20edb48a6287c9(state, low, csharp2cuda_i32_add(high, 1), sum);
#line 179 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((statistic) < (2)))
#line 179 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Round_43f1ffa8263b3f7b(sum, low, csharp2cuda_i32_add(high, 2), csharp2cuda_i32_neg(149), divisors, quotient, negative, false, half);
#line 179 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 183 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int* squares = csharp2cuda_pointer_add(parts, 10);
#line 185 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Load_4f20edb48a6287c9(squareChunks, csharp2cuda_i32_mul(2, low), csharp2cuda_i32_add(csharp2cuda_i32_mul(2, high), 3), squares);
#line 190 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int* numerator = csharp2cuda_pointer_add(parts, 29);
    int first = csharp2cuda_i32_mul(2, low);
#line 193 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int last = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, high), 5);
    {
#line 194 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int index = first;
#line 194 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 194 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 194 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((index) <= (last))))
#line 194 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            long long* csharp2cuda_temp_22 = &((chunks)[index]);
#line 195 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            (*(csharp2cuda_temp_22) = 0LL);
#line 194 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_21 = &(index);
#line 194 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 194 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 194 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int index = first;
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((index) < (last))))
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            {
                unsigned int csharp2cuda_temp_24 = (squares)[index];
#line 198 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                unsigned long long product = ((((unsigned long long)(width))) * (((unsigned long long)(csharp2cuda_temp_24))));
                long long* csharp2cuda_temp_25 = &((chunks)[index]);
#line 199 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                long long csharp2cuda_temp_26 = *(csharp2cuda_temp_25);
#line 199 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                (*(csharp2cuda_temp_25) = csharp2cuda_i64_add(csharp2cuda_temp_26, ((long long)(((unsigned int)(product))))));
                long long* csharp2cuda_temp_27 = &((chunks)[csharp2cuda_i32_add(index, 1)]);
#line 200 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                long long csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
#line 200 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                (*(csharp2cuda_temp_27) = csharp2cuda_i64_add(csharp2cuda_temp_28, csharp2cuda_i64_from_bits(csharp2cuda_u64_shr(product, 32))));
#line 197 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_23 = &(index);
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 196 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int left = low;
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((left) <= (csharp2cuda_i32_add(high, 2)))))
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            {
#line 208 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                long long times = 1LL;
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                {
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    int right = left;
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    while (true)
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    {
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        if (!(((right) <= (csharp2cuda_i32_add(high, 2)))))
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            break;
                        {
                            unsigned int csharp2cuda_temp_31 = (sum)[left];
#line 213 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            unsigned int csharp2cuda_temp_32 = (sum)[right];
#line 213 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            unsigned long long product = ((((unsigned long long)(csharp2cuda_temp_31))) * (((unsigned long long)(csharp2cuda_temp_32))));
                            long long* csharp2cuda_temp_33 = &((chunks)[csharp2cuda_i32_add(left, right)]);
#line 214 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            long long csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 214 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            (*(csharp2cuda_temp_33) = csharp2cuda_i64_sub(csharp2cuda_temp_34, csharp2cuda_i64_mul(times, ((long long)(((unsigned int)(product)))))));
                            long long* csharp2cuda_temp_35 = &((chunks)[csharp2cuda_i32_add(csharp2cuda_i32_add(left, right), 1)]);
#line 215 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            long long csharp2cuda_temp_36 = *(csharp2cuda_temp_35);
#line 215 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            (*(csharp2cuda_temp_35) = csharp2cuda_i64_sub(csharp2cuda_temp_36, csharp2cuda_i64_mul(times, csharp2cuda_i64_from_bits(csharp2cuda_u64_shr(product, 32)))));
                            long long* csharp2cuda_temp_37 = &(times);
#line 216 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            (*(csharp2cuda_temp_37) = 2LL);
#line 212 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        }
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        int* csharp2cuda_temp_30 = &(right);
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    }
#line 211 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                }
#line 206 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_29 = &(left);
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 205 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 220 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Load_4f20edb48a6287c9(chunks, first, last, numerator);
#line 224 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Round_43f1ffa8263b3f7b(numerator, first, csharp2cuda_i32_add(last, 1), csharp2cuda_i32_neg(298), divisors, quotient, false, ((statistic) >= (4)), half);
#line 145 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
}

#line 354 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Reciprocal_fa32a392cf2678d5(unsigned int d, unsigned int* words)
#line 355 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
{
#line 357 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Length_202fffd5a2e1c595(((unsigned long long)(d)));
#line 357 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int shift = csharp2cuda_i32_sub(32, csharp2cuda_temp_0);
    unsigned int shifted = csharp2cuda_u32_shl(d, shift);
    unsigned int* csharp2cuda_temp_1 = &((words)[0]);
#line 359 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_1) = d);
    unsigned int* csharp2cuda_temp_2 = &((words)[1]);
#line 360 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_2) = ((unsigned int)(shift)));
    unsigned int* csharp2cuda_temp_3 = &((words)[2]);
#line 361 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_3) = shifted);
#line 363 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int* csharp2cuda_temp_4 = &((words)[3]);
#line 363 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned long long csharp2cuda_temp_5 = csharp2cuda_u64_div((~(0ull)), ((unsigned long long)(shifted)));
#line 363 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_4) = ((unsigned int)(((csharp2cuda_temp_5) - (csharp2cuda_u64_shl(1ull, 32))))));
#line 355 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
}

#line 263 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Round_43f1ffa8263b3f7b(unsigned int* parts, int first, int last, int unit, unsigned int* divisors, unsigned int* quotient, bool negative, bool root, int* half)
#line 264 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
{
    int top = last;
    while (true)
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        bool csharp2cuda_temp_0;
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (((top) >= (first)))
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            unsigned int csharp2cuda_temp_1 = (parts)[top];
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_0 = ((csharp2cuda_temp_1) == (0u));
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_0 = false;
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (!(csharp2cuda_temp_0))
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            break;
        int* csharp2cuda_temp_2 = &(top);
#line 267 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
#line 266 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 268 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((top) < (first)))
#line 268 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        return 0.0f;
#line 268 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 271 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int start = csharp2cuda_i32_sub(top, 3);
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int index = 0;
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((index) < (4))))
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            unsigned int* csharp2cuda_temp_4 = &((quotient)[index]);
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            unsigned int csharp2cuda_temp_5;
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (((csharp2cuda_i32_add(start, index)) >= (first)))
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            {
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                csharp2cuda_temp_5 = (parts)[csharp2cuda_i32_add(start, index)];
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            else
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            {
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                csharp2cuda_temp_5 = 0u;
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 275 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_3 = &(index);
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 274 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 276 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    bool sticky = false;
    {
#line 277 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int index = first;
#line 277 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 277 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 277 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((index) < (start))))
#line 277 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            bool* csharp2cuda_temp_7 = &(sticky);
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            bool csharp2cuda_temp_8;
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(sticky))
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            {
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                unsigned int csharp2cuda_temp_9 = (parts)[index];
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                csharp2cuda_temp_8 = ((csharp2cuda_temp_9) != (0u));
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            else
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            {
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                csharp2cuda_temp_8 = true;
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 278 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 277 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_6 = &(index);
#line 277 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 277 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 277 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 279 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Divide_10253b356ad6d310(quotient, divisors))
#line 279 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        bool* csharp2cuda_temp_10 = &(sticky);
#line 280 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_10) = true);
#line 279 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 282 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Divide_10253b356ad6d310(quotient, csharp2cuda_pointer_add(divisors, 4)))
#line 282 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        bool* csharp2cuda_temp_11 = &(sticky);
#line 283 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_11) = true);
#line 282 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 286 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int csharp2cuda_temp_12 = (quotient)[3];
#line 286 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int csharp2cuda_temp_13 = (quotient)[2];
#line 286 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned long long upper = ((csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_12)), 32)) | (((unsigned long long)(csharp2cuda_temp_13))));
    unsigned int csharp2cuda_temp_14 = (quotient)[1];
#line 287 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int csharp2cuda_temp_15 = (quotient)[0];
#line 287 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned long long lower = ((csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_14)), 32)) | (((unsigned long long)(csharp2cuda_temp_15))));
    int csharp2cuda_temp_16;
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((upper) != (0ull)))
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Length_202fffd5a2e1c595(upper);
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_16 = csharp2cuda_i32_add(64, csharp2cuda_temp_17);
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_16 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Length_202fffd5a2e1c595(lower);
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 288 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int length = csharp2cuda_temp_16;
    int bottom = csharp2cuda_i32_add(csharp2cuda_i32_mul(32, start), unit);
#line 293 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int drop = csharp2cuda_i32_sub(length, 24);
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    bool csharp2cuda_temp_18;
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if ((!(root)))
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_18 = ((csharp2cuda_i32_add(bottom, drop)) < (csharp2cuda_i32_neg(149)));
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_18 = false;
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (csharp2cuda_temp_18)
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        int* csharp2cuda_temp_19 = &(drop);
#line 297 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_19) = csharp2cuda_i32_sub(csharp2cuda_i32_neg(149), bottom));
#line 296 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 298 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned long long kept = 0ull;
#line 301 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((drop) < (64)))
#line 301 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        unsigned long long* csharp2cuda_temp_20 = &(kept);
#line 302 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_20) = ((csharp2cuda_u64_shr(lower, drop)) | (csharp2cuda_u64_shl(upper, csharp2cuda_i32_sub(64, drop)))));
#line 301 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 301 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 301 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 305 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (((drop) < (128)))
#line 305 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
            unsigned long long* csharp2cuda_temp_21 = &(kept);
#line 306 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            (*(csharp2cuda_temp_21) = csharp2cuda_u64_shr(upper, csharp2cuda_i32_sub(drop, 64)));
#line 305 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 301 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 307 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int position = csharp2cuda_i32_sub(drop, 1);
    bool roundBit = false;
#line 311 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((position) < (64)))
    {
        bool* csharp2cuda_temp_22 = &(roundBit);
#line 313 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_22) = ((((csharp2cuda_u64_shr(lower, position)) & (1ull))) != (0ull)));
        bool* csharp2cuda_temp_23 = &(sticky);
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        bool csharp2cuda_temp_24;
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (!(sticky))
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_24 = ((((lower) & (((csharp2cuda_u64_shl(1ull, position)) - (1ull))))) != (0ull));
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_24 = true;
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 314 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
#line 312 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 311 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 318 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (((position) < (128)))
        {
            bool* csharp2cuda_temp_25 = &(roundBit);
#line 320 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            (*(csharp2cuda_temp_25) = ((((csharp2cuda_u64_shr(upper, csharp2cuda_i32_sub(position, 64))) & (1ull))) != (0ull)));
            bool* csharp2cuda_temp_26 = &(sticky);
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            bool csharp2cuda_temp_27;
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(sticky))
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            {
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                csharp2cuda_temp_27 = ((lower) != (0ull));
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            else
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            {
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                csharp2cuda_temp_27 = true;
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            bool csharp2cuda_temp_28;
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(csharp2cuda_temp_27))
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            {
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                csharp2cuda_temp_28 = ((((upper) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_sub(position, 64))) - (1ull))))) != (0ull));
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            else
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            {
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                csharp2cuda_temp_28 = true;
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 321 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            (*(csharp2cuda_temp_26) = csharp2cuda_temp_28);
#line 319 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 311 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    bool csharp2cuda_temp_29;
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (roundBit)
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        bool csharp2cuda_temp_30;
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (!(sticky))
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_30 = ((((kept) & (1ull))) != (0ull));
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_30 = true;
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_29 = csharp2cuda_temp_30;
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_29 = false;
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (csharp2cuda_temp_29)
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        unsigned long long* csharp2cuda_temp_31 = &(kept);
#line 325 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        unsigned long long csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
#line 325 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_31) = ((csharp2cuda_temp_32) + (1ull)));
#line 324 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 326 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int exponent = csharp2cuda_i32_add(bottom, drop);
    if (root)
    {
        if (((csharp2cuda_i32_and(exponent, 1)) != (0)))
        {
            unsigned long long* csharp2cuda_temp_33 = &(kept);
#line 331 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            unsigned long long csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 331 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            (*(csharp2cuda_temp_33) = csharp2cuda_u64_shl(csharp2cuda_temp_34, 1));
            int* csharp2cuda_temp_35 = &(exponent);
#line 332 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int csharp2cuda_temp_36 = *(csharp2cuda_temp_35);
#line 332 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            (*(csharp2cuda_temp_35) = csharp2cuda_i32_sub(csharp2cuda_temp_36, 1));
#line 330 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 335 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int* csharp2cuda_temp_37 = half;
#line 335 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int csharp2cuda_temp_38 = csharp2cuda_i32_div(exponent, 2);
#line 335 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_37) = csharp2cuda_temp_38);
        return ((float)(((unsigned int)(kept))));
#line 328 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 342 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int result = ((csharp2cuda_u32_shl(((unsigned int)(csharp2cuda_i32_add(exponent, 149))), 23)) + (((unsigned int)(kept))));
#line 345 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((result) >= (2139095040u)))
#line 345 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        unsigned int* csharp2cuda_temp_39 = &(result);
#line 346 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_39) = 2139095040u);
#line 345 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 347 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (negative)
#line 347 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
        unsigned int* csharp2cuda_temp_40 = &(result);
#line 348 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        unsigned int csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
#line 348 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        (*(csharp2cuda_temp_40) = ((csharp2cuda_temp_41) | (2147483648u)));
#line 347 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 349 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    return __int_as_float(csharp2cuda_i32_from_bits(result));
#line 264 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
}

#line 27 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Run_9fbbc819fe7e66aa(float* x, int begin, int end, int width, int statistic, float* rows, unsigned char* computed)
#line 28 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
{
#line 31 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long csharp2cuda_temp_0_storage[29] = {};
#line 31 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long* state = csharp2cuda_temp_0_storage;
#line 34 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int csharp2cuda_temp_1_storage[3] = {};
#line 34 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int* tally = csharp2cuda_temp_1_storage;
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int index = 0;
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((index) < (29))))
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            long long* csharp2cuda_temp_3 = &((state)[index]);
#line 38 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            (*(csharp2cuda_temp_3) = 0LL);
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 37 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 39 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int* csharp2cuda_temp_4 = &((tally)[0]);
#line 39 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_4) = 0);
#line 41 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int* csharp2cuda_temp_5 = &((tally)[1]);
#line 41 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_5) = 8);
    int* csharp2cuda_temp_6 = &((tally)[2]);
#line 42 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    (*(csharp2cuda_temp_6) = csharp2cuda_i32_neg(1));
#line 48 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int csharp2cuda_temp_7_storage[54] = {};
#line 48 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int* parts = csharp2cuda_temp_7_storage;
#line 51 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long csharp2cuda_temp_8_storage[21] = {};
#line 51 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    long long* chunks = csharp2cuda_temp_8_storage;
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int csharp2cuda_temp_9;
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((statistic) == (0)))
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_9 = 1;
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_9 = width;
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 55 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int first = csharp2cuda_temp_9;
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int csharp2cuda_temp_10;
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((statistic) < (2)))
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_10 = 1;
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int csharp2cuda_temp_11;
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (((csharp2cuda_i32_and(statistic, 1)) != (0)))
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_11 = csharp2cuda_i32_sub(width, 1);
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_11 = width;
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_10 = csharp2cuda_temp_11;
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 58 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    int second = csharp2cuda_temp_10;
#line 61 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int csharp2cuda_temp_12_storage[8] = {};
#line 61 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    unsigned int* divisors = csharp2cuda_temp_12_storage;
    cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Reciprocal_fa32a392cf2678d5(((unsigned int)(first)), divisors);
    unsigned int csharp2cuda_temp_13;
#line 63 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    if (((second) > (0)))
#line 63 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 63 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_13 = ((unsigned int)(second));
#line 63 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 63 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    else
#line 63 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 63 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        csharp2cuda_temp_13 = 1u;
#line 63 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 63 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Reciprocal_fa32a392cf2678d5(csharp2cuda_temp_13, csharp2cuda_pointer_add(divisors, 4));
#line 68 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    bool squares = ((statistic) >= (2));
    {
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int csharp2cuda_temp_14;
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(begin, width), 1)) > (0)))
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_14 = csharp2cuda_i32_add(csharp2cuda_i32_sub(begin, width), 1);
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        else
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_temp_14 = 0;
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int index = csharp2cuda_temp_14;
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((index) < (begin))))
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            float csharp2cuda_temp_16 = (x)[index];
#line 70 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Add_f9aee319a006c9b4(state, tally, csharp2cuda_temp_16, 1, squares);
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_15 = &(index);
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 69 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    {
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        int row = begin;
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        while (true)
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        {
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            if (!(((row) < (end))))
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                break;
            {
                float csharp2cuda_temp_18 = (x)[row];
#line 73 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Add_f9aee319a006c9b4(state, tally, csharp2cuda_temp_18, 1, squares);
                float value = __int_as_float(2143289344);
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
                {
                    if (((second) != (0)))
                    {
                        int half = 0;
                        float* csharp2cuda_temp_19 = &(value);
#line 80 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        int* csharp2cuda_temp_20 = &(half);
#line 80 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        float csharp2cuda_temp_21 = cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Read_740d542bbe696de5(state, tally, width, statistic, divisors, parts, chunks, csharp2cuda_temp_20);
#line 80 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        (*(csharp2cuda_temp_19) = csharp2cuda_temp_21);
#line 84 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        if (((statistic) >= (4)))
#line 84 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        {
                            float* csharp2cuda_temp_22 = &(value);
#line 85 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            float csharp2cuda_temp_23 = cs2cuda_Supprocom_MathBlocks_MathBlockWindowRoot_Of_091d6007b5b342e8(value);
#line 85 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                            (*(csharp2cuda_temp_22) = cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Scale_2706a162264c46f1(csharp2cuda_temp_23, half));
#line 84 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        }
#line 78 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    }
#line 88 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    float csharp2cuda_temp_24 = (x)[csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1)];
#line 88 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Add_f9aee319a006c9b4(state, tally, csharp2cuda_temp_24, csharp2cuda_i32_neg(1), squares);
#line 76 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                }
#line 91 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                bool finite = isfinite(value);
                if (((((void*)(rows))) != (((void*)(nullptr)))))
#line 92 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                {
                    float* csharp2cuda_temp_25 = &((rows)[csharp2cuda_i32_sub(row, begin)]);
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    float csharp2cuda_temp_26;
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    if (finite)
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    {
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        csharp2cuda_temp_26 = value;
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    }
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    else
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    {
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        csharp2cuda_temp_26 = __int_as_float(2143289344);
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    }
#line 93 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
#line 92 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                }
#line 94 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                if (((((void*)(computed))) != (((void*)(nullptr)))))
#line 94 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                {
                    unsigned char* csharp2cuda_temp_27 = &((computed)[csharp2cuda_i32_sub(row, begin)]);
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    int csharp2cuda_temp_28;
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    if (finite)
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    {
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        csharp2cuda_temp_28 = 1;
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    }
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    else
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    {
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                        csharp2cuda_temp_28 = 0;
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    }
#line 95 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                    (*(csharp2cuda_temp_27) = ((unsigned char)(csharp2cuda_temp_28)));
#line 94 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
                }
#line 72 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            }
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            int* csharp2cuda_temp_17 = &(row);
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
        }
#line 71 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    }
#line 28 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
}

#line 408 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Scale_2706a162264c46f1(float root, int half)
#line 409 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
{
    int first = csharp2cuda_i32_div(half, 2);
#line 412 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
    float lower = __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, first), 23));
    float upper = __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_sub(csharp2cuda_i32_add(127, half), first), 23));
    return __fmul_rn(__fmul_rn(root, lower), upper);
#line 409 "../../Supprocom.MathBlocks/Core/Accurate/MathBlockWindowAccurateSum.cs"
}

#line 8 "Shared/MathBlockWindowRoot.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockWindowRoot_Of_091d6007b5b342e8(float value)
#line 8 "Shared/MathBlockWindowRoot.cs"
{
#line 8 "Shared/MathBlockWindowRoot.cs"
    return mathblocks_square_root(value);
#line 8 "Shared/MathBlockWindowRoot.cs"
}

#line 75 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockWindowSource_HasMaskedForm_eb97d4e41efd1800(int source)
#line 76 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
{
    switch (source)
#line 77 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
    {
#line 79 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
        case 2:
#line 79 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
        case 4:
#line 79 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
        case 15:
#line 79 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
        case 21:
#line 79 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
        case 22:
#line 79 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
        case 30:
#line 79 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
        case 34:
#line 86 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
            return false;
        default:
            return ((source) < (53));
#line 77 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
    }
#line 76 "../../Supprocom.MathBlocks/Core/MathBlockWindowSource.cs"
}

#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_Rows_cace072bef961918(int lanes)
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
{
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    int csharp2cuda_temp_0;
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    if (((lanes) > (128)))
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    {
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
        csharp2cuda_temp_0 = lanes;
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    }
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    else
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    {
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
        csharp2cuda_temp_0 = 128;
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    }
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    return csharp2cuda_temp_0;
#line 17 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
}

#line 30 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_ScratchValues_c0017f4fb8193d2b(long long rows, long long width, int series, bool counted, int lanes)
#line 31 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
{
    long long span = cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_Span_b60bc1250aad44c1(rows, width, lanes);
    long long values = csharp2cuda_i64_mul(((long long)(series)), span);
    if (counted)
#line 34 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    {
        long long* csharp2cuda_temp_0 = &(values);
#line 35 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
        long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 35 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_i64_add(csharp2cuda_temp_1, csharp2cuda_i64_add(csharp2cuda_i64_add(span, ((long long)(1))), ((long long)(128)))));
#line 34 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    }
#line 36 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    return csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(values, ((long long)(lanes))), ((long long)(1))), ((long long)(lanes)));
#line 31 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
}

#line 21 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_Span_b60bc1250aad44c1(long long rows, long long width, int lanes)
#line 22 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
{
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_Rows_cace072bef961918(lanes);
#line 23 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    long long span = csharp2cuda_i64_add(((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_0, 1))), width);
    long long csharp2cuda_temp_1;
#line 24 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    if (((span) < (rows)))
#line 24 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    {
#line 24 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
        csharp2cuda_temp_1 = span;
#line 24 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    }
#line 24 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    else
#line 24 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    {
#line 24 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
        csharp2cuda_temp_1 = rows;
#line 24 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    }
#line 24 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
    return csharp2cuda_temp_1;
#line 22 "../../Supprocom.MathBlocks/Core/MathBlockWindowTile.cs"
}

#line 353 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(unsigned long long a, unsigned long long b)
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned long long sa = ((a) & (9223372036854775808ull));
#line 355 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sb = ((b) & (9223372036854775808ull));
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
#line 356 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int eb = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(b, 52)) & (((unsigned long long)(2047)))));
    unsigned long long fa = ((a) & (4503599627370495ull));
#line 357 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fb = ((b) & (4503599627370495ull));
    bool csharp2cuda_temp_0;
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(((ea) == (2047))))
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = ((eb) == (2047));
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = true;
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_0)
    {
        bool csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(a);
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_2;
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (!(csharp2cuda_temp_1))
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_2 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(b);
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_2 = true;
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (csharp2cuda_temp_2)
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
        bool csharp2cuda_temp_3;
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (2047)))
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_3 = ((eb) == (2047));
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_3 = false;
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (csharp2cuda_temp_3)
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            unsigned long long csharp2cuda_temp_4;
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            if (((sa) == (sb)))
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            {
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                csharp2cuda_temp_4 = a;
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            }
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            else
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            {
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                csharp2cuda_temp_4 = 9221120237041090560ull;
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            }
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return csharp2cuda_temp_4;
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
        unsigned long long csharp2cuda_temp_5;
#line 362 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (2047)))
#line 362 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 362 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = a;
#line 362 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 362 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 362 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 362 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = b;
#line 362 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 362 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return csharp2cuda_temp_5;
#line 359 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_6;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_6 = ((fa) == (0ull));
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_6 = false;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_7;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_6)
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_7 = ((eb) == (0));
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_7 = false;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_8;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_7)
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_8 = ((fb) == (0ull));
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_8 = false;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_8)
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_9;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((sa) == (sb)))
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_9 = sa;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_9 = 0ull;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return csharp2cuda_temp_9;
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((ea) == (0)))
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_10 = &(ea);
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_10) = 1);
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_11 = &(fa);
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_11) = ((csharp2cuda_temp_12) | (4503599627370496ull)));
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((eb) == (0)))
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_13 = &(eb);
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_13) = 1);
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_14 = &(fb);
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_14) = ((csharp2cuda_temp_15) | (4503599627370496ull)));
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    unsigned long long ma = csharp2cuda_u64_shl(fa, 10);
#line 367 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long mb = csharp2cuda_u64_shl(fb, 10);
    bool csharp2cuda_temp_16;
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(((ea) < (eb))))
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_17;
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (eb)))
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_17 = ((ma) < (mb));
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_17 = false;
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_16 = csharp2cuda_temp_17;
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_16 = true;
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_16)
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long t = ma;
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_18 = &(ma);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_18) = mb);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_19 = &(mb);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_19) = t);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int te = ea;
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_20 = &(ea);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_20) = eb);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_21 = &(eb);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_21) = te);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long ts = sa;
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_22 = &(sa);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_22) = sb);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_23 = &(sb);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_23) = ts);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    unsigned long long* csharp2cuda_temp_24 = &(mb);
#line 369 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    (*(csharp2cuda_temp_24) = cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(mb, csharp2cuda_i32_sub(ea, eb)));
    int xe = ea;
    unsigned long long m;
    if (((sa) == (sb)))
    {
        unsigned long long* csharp2cuda_temp_25 = &(m);
#line 374 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_25) = ((ma) + (mb)));
        if (((csharp2cuda_u64_shr(m, 63)) != (0ull)))
#line 375 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 375 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            unsigned long long* csharp2cuda_temp_26 = &(m);
#line 375 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            (*(csharp2cuda_temp_26) = cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(m, 1));
#line 375 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_27 = &(xe);
#line 375 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
#line 375 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            (*(csharp2cuda_temp_27) = csharp2cuda_i32_add(csharp2cuda_temp_28, 1));
#line 375 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 373 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 372 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 378 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
        unsigned long long* csharp2cuda_temp_29 = &(m);
#line 379 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_29) = ((ma) - (mb)));
        if (((m) == (0ull)))
#line 380 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 380 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 0ull;
#line 380 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 378 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((m) < (4611686018427387904ull)))
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(m), 1);
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_30 = &(m);
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_30) = csharp2cuda_u64_shl(csharp2cuda_temp_31, lz));
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_32 = &(xe);
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_32) = csharp2cuda_i32_sub(csharp2cuda_temp_33, lz));
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(sa, xe, m);
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 69 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ int cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(unsigned long long x)
#line 70 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    int n = 0;
    if (((csharp2cuda_u64_shr(x, 32)) == (0ull)))
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_0 = &(n);
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, 32));
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(x);
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_2) = csharp2cuda_u64_shl(csharp2cuda_temp_3, 32));
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((csharp2cuda_u64_shr(x, 48)) == (0ull)))
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_4 = &(n);
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, 16));
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_6 = &(x);
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_u64_shl(csharp2cuda_temp_7, 16));
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((csharp2cuda_u64_shr(x, 56)) == (0ull)))
#line 74 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 74 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_8 = &(n);
#line 74 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 74 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_8) = csharp2cuda_i32_add(csharp2cuda_temp_9, 8));
#line 74 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_10 = &(x);
#line 74 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 74 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_10) = csharp2cuda_u64_shl(csharp2cuda_temp_11, 8));
#line 74 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((csharp2cuda_u64_shr(x, 60)) == (0ull)))
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_12 = &(n);
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, 4));
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_14 = &(x);
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_14) = csharp2cuda_u64_shl(csharp2cuda_temp_15, 4));
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((csharp2cuda_u64_shr(x, 62)) == (0ull)))
#line 76 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 76 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_16 = &(n);
#line 76 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 76 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_16) = csharp2cuda_i32_add(csharp2cuda_temp_17, 2));
#line 76 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_18 = &(x);
#line 76 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
#line 76 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_18) = csharp2cuda_u64_shl(csharp2cuda_temp_19, 2));
#line 76 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((csharp2cuda_u64_shr(x, 63)) == (0ull)))
#line 77 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 77 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_20 = &(n);
#line 77 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 77 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_20) = csharp2cuda_i32_add(csharp2cuda_temp_21, 1));
#line 77 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    return n;
#line 70 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 415 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(unsigned long long a, unsigned long long b)
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned long long s = ((((a) ^ (b))) & (9223372036854775808ull));
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
#line 418 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int eb = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(b, 52)) & (((unsigned long long)(2047)))));
    unsigned long long fa = ((a) & (4503599627370495ull));
#line 419 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fb = ((b) & (4503599627370495ull));
    bool csharp2cuda_temp_0;
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = ((fa) == (0ull));
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = false;
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool za = csharp2cuda_temp_0;
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_1;
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((eb) == (0)))
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((fb) == (0ull));
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = false;
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool zb = csharp2cuda_temp_1;
    bool csharp2cuda_temp_2;
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(((ea) == (2047))))
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_2 = ((eb) == (2047));
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_2 = true;
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_2)
    {
        bool csharp2cuda_temp_3 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(a);
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_4;
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (!(csharp2cuda_temp_3))
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_4 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(b);
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_4 = true;
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (csharp2cuda_temp_4)
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
#line 423 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
        bool csharp2cuda_temp_5;
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (2047)))
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = ((eb) == (2047));
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = false;
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (csharp2cuda_temp_5)
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
#line 424 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
        if (((ea) == (2047)))
#line 425 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 425 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return ((s) | (9218868437227405312ull));
#line 425 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
        return s;
#line 422 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 428 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (zb)
#line 428 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 428 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (za)
#line 428 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 428 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
#line 428 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 428 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((s) | (9218868437227405312ull));
#line 428 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (za)
#line 429 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 429 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return s;
#line 429 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((ea) == (0)))
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fa), 11);
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_6 = &(fa);
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_u64_shl(csharp2cuda_temp_7, lz));
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_8 = &(ea);
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_8) = csharp2cuda_i32_sub(1, lz));
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_9 = &(fa);
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_9) = ((csharp2cuda_temp_10) | (4503599627370496ull)));
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((eb) == (0)))
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fb), 11);
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_11 = &(fb);
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_11) = csharp2cuda_u64_shl(csharp2cuda_temp_12, lz));
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_13 = &(eb);
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_13) = csharp2cuda_i32_sub(1, lz));
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_14 = &(fb);
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_14) = ((csharp2cuda_temp_15) | (4503599627370496ull)));
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    int xe = csharp2cuda_i32_add(csharp2cuda_i32_sub(ea, eb), 1023);
    unsigned long long qa = fa;
    if (((qa) < (fb)))
#line 434 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 434 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_16 = &(qa);
#line 434 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 434 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_16) = csharp2cuda_u64_shl(csharp2cuda_temp_17, 1));
#line 434 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_18 = &(xe);
#line 434 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
#line 434 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_18) = csharp2cuda_i32_sub(csharp2cuda_temp_19, 1));
#line 434 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    unsigned long long sig = cs2cuda_global_namespace_MathBlockSoftDouble_QuotientNewton_803b3f729f6878e7(qa, fb);
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(s, xe, sig);
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 242 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(long long v)
#line 243 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    if (((v) == (0LL)))
#line 244 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 244 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return 0ull;
#line 244 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    unsigned long long csharp2cuda_temp_0;
#line 245 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((v) < (0LL)))
#line 245 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 245 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = 9223372036854775808ull;
#line 245 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 245 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 245 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 245 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = 0ull;
#line 245 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 245 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sign = csharp2cuda_temp_0;
    unsigned long long csharp2cuda_temp_1;
#line 246 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((v) < (0LL)))
#line 246 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 246 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((0ull) - (((unsigned long long)(v))));
#line 246 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 246 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 246 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 246 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((unsigned long long)(v));
#line 246 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 246 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long m = csharp2cuda_temp_1;
    int lz = cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(m);
    unsigned long long csharp2cuda_temp_2;
#line 248 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((lz) >= (1)))
#line 248 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 248 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_2 = csharp2cuda_u64_shl(m, csharp2cuda_i32_sub(lz, 1));
#line 248 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 248 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 248 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 248 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_u64_shr(m, 1)) | (((m) & (1ull))));
#line 248 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 248 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sig = csharp2cuda_temp_2;
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(sign, csharp2cuda_i32_sub(csharp2cuda_i32_add(1023, 63), lz), sig);
#line 243 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 214 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(unsigned int f)
#line 215 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned long long sign = csharp2cuda_u64_shl(((unsigned long long)(((f) & (2147483648u)))), 32);
    int e = csharp2cuda_i32_from_bits(((csharp2cuda_u32_shr(f, 23)) & (255u)));
    unsigned long long m = ((((unsigned long long)(f))) & (8388607ull));
    if (((e) == (255)))
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_0;
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((m) == (0ull)))
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = ((sign) | (9218868437227405312ull));
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 9221120237041090560ull;
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return csharp2cuda_temp_0;
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((e) == (0)))
    {
        if (((m) == (0ull)))
#line 222 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 222 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return sign;
#line 222 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
        int lz = cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(m);
        return ((((sign) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_i32_sub(937, lz))), 52)))) | (((csharp2cuda_u64_shl(m, csharp2cuda_i32_sub(lz, 11))) & (4503599627370495ull))));
#line 221 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 226 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((((sign) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_i32_add(e, 896))), 52)))) | (csharp2cuda_u64_shl(m, 29)));
#line 215 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 135 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ bool cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(unsigned long long x)
#line 135 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 135 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((((x) & (9223372036854775807ull))) > (9218868437227405312ull));
#line 135 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 189 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ bool cs2cuda_global_namespace_MathBlockSoftDouble_Less_a5ef80b4bb9b39f8(unsigned long long a, unsigned long long b)
#line 190 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    bool csharp2cuda_temp_0 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(a);
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_1;
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(csharp2cuda_temp_0))
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(b);
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = true;
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_1)
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return false;
#line 191 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((((((a) | (b))) & (9223372036854775807ull))) == (0ull)))
#line 192 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 192 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return false;
#line 192 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    return ((cs2cuda_global_namespace_MathBlockSoftDouble_TotalOrderKey_4c3a3c576a0c3176(a)) < (cs2cuda_global_namespace_MathBlockSoftDouble_TotalOrderKey_4c3a3c576a0c3176(b)));
#line 190 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 109 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(unsigned long long a, unsigned long long b)
#line 110 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned long long a0 = ((a) & (4294967295ull));
#line 111 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long a1 = csharp2cuda_u64_shr(a, 32);
#line 111 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long b0 = ((b) & (4294967295ull));
#line 111 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long b1 = csharp2cuda_u64_shr(b, 32);
    unsigned long long p00 = ((a0) * (b0));
#line 112 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p01 = ((a0) * (b1));
#line 112 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p10 = ((a1) * (b0));
#line 112 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p11 = ((a1) * (b1));
    unsigned long long mid = ((((csharp2cuda_u64_shr(p00, 32)) + (((p01) & (4294967295ull))))) + (((p10) & (4294967295ull))));
    return ((((((p11) + (csharp2cuda_u64_shr(p01, 32)))) + (csharp2cuda_u64_shr(p10, 32)))) + (csharp2cuda_u64_shr(mid, 32)));
#line 110 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 126 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_MulHiWords_6ff3435abdfde073(unsigned long long a, unsigned long long b, unsigned long long* lo)
#line 127 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned int a0 = ((unsigned int)(a));
#line 128 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int a1 = ((unsigned int)(csharp2cuda_u64_shr(a, 32)));
#line 128 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int b0 = ((unsigned int)(b));
#line 128 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int b1 = ((unsigned int)(csharp2cuda_u64_shr(b, 32)));
    unsigned long long p00 = ((((unsigned long long)(a0))) * (((unsigned long long)(b0))));
#line 129 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p01 = ((((unsigned long long)(a0))) * (((unsigned long long)(b1))));
#line 129 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p10 = ((((unsigned long long)(a1))) * (((unsigned long long)(b0))));
#line 129 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p11 = ((((unsigned long long)(a1))) * (((unsigned long long)(b1))));
    unsigned long long mid = ((((csharp2cuda_u64_shr(p00, 32)) + (((unsigned long long)(((unsigned int)(p01))))))) + (((unsigned long long)(((unsigned int)(p10))))));
    unsigned long long* csharp2cuda_temp_0 = lo;
#line 131 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    (*(csharp2cuda_temp_0) = ((csharp2cuda_u64_shl(mid, 32)) | (((unsigned long long)(((unsigned int)(p00)))))));
    return ((((((p11) + (csharp2cuda_u64_shr(p01, 32)))) + (csharp2cuda_u64_shr(p10, 32)))) + (csharp2cuda_u64_shr(mid, 32)));
#line 127 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(unsigned long long a, unsigned long long b)
#line 390 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned long long s = ((((a) ^ (b))) & (9223372036854775808ull));
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
#line 392 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int eb = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(b, 52)) & (((unsigned long long)(2047)))));
    unsigned long long fa = ((a) & (4503599627370495ull));
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fb = ((b) & (4503599627370495ull));
    bool csharp2cuda_temp_0;
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(((ea) == (2047))))
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = ((eb) == (2047));
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = true;
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_0)
    {
        bool csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(a);
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_2;
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (!(csharp2cuda_temp_1))
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_2 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(b);
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_2 = true;
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (csharp2cuda_temp_2)
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
#line 396 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
        bool csharp2cuda_temp_3;
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (0)))
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_3 = ((fa) == (0ull));
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_3 = false;
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool za = csharp2cuda_temp_3;
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_4;
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((eb) == (0)))
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_4 = ((fb) == (0ull));
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_4 = false;
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 397 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool zb = csharp2cuda_temp_4;
        bool csharp2cuda_temp_5;
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (!(za))
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = zb;
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = true;
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (csharp2cuda_temp_5)
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
#line 398 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
        return ((s) | (9218868437227405312ull));
#line 395 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_6;
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_6 = ((fa) == (0ull));
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_6 = false;
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_7;
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(csharp2cuda_temp_6))
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_8;
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((eb) == (0)))
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_8 = ((fb) == (0ull));
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_8 = false;
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_7 = csharp2cuda_temp_8;
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_7 = true;
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_7)
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return s;
#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((ea) == (0)))
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fa), 11);
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_9 = &(fa);
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_9) = csharp2cuda_u64_shl(csharp2cuda_temp_10, lz));
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_11 = &(ea);
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_11) = csharp2cuda_i32_sub(1, lz));
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_12 = &(fa);
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_12) = ((csharp2cuda_temp_13) | (4503599627370496ull)));
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((eb) == (0)))
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fb), 11);
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_14 = &(fb);
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_14) = csharp2cuda_u64_shl(csharp2cuda_temp_15, lz));
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_16 = &(eb);
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_16) = csharp2cuda_i32_sub(1, lz));
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_17 = &(fb);
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_17) = ((csharp2cuda_temp_18) | (4503599627370496ull)));
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    unsigned long long lo;
    unsigned long long* csharp2cuda_temp_19 = &(lo);
#line 405 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long hi = cs2cuda_global_namespace_MathBlockSoftDouble_MulHiWords_6ff3435abdfde073(csharp2cuda_u64_shl(fa, 10), csharp2cuda_u64_shl(fb, 11), csharp2cuda_temp_19);
    int xe;
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sig;
    if (((csharp2cuda_u64_shr(hi, 62)) != (0ull)))
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_20 = &(sig);
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_21;
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((lo) != (0ull)))
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_21 = 1ull;
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_21 = 0ull;
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_20) = ((hi) | (csharp2cuda_temp_21)));
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_22 = &(xe);
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_22) = csharp2cuda_i32_sub(csharp2cuda_i32_add(ea, eb), 1022));
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
    {
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_23 = &(sig);
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_24;
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((csharp2cuda_u64_shl(lo, 1)) != (0ull)))
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_24 = 1ull;
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_24 = 0ull;
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_23) = ((((csharp2cuda_u64_shl(hi, 1)) | (csharp2cuda_u64_shr(lo, 63)))) | (csharp2cuda_temp_24)));
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_25 = &(xe);
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_25) = csharp2cuda_i32_sub(csharp2cuda_i32_add(ea, eb), 1023));
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(s, xe, sig);
#line 390 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 440 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_QuotientNewton_803b3f729f6878e7(unsigned long long qa, unsigned long long b)
#line 441 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned int d = ((unsigned int)(csharp2cuda_u64_shr(b, 21)));
    unsigned long long x = ((6063483241ull) - (csharp2cuda_u64_shr(((4042322161ull) * (((unsigned long long)(d)))), 32)));
    {
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        while (true)
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            if (!(((i) < (3))))
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                break;
            {
                long long e = csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, 31), csharp2cuda_i64_from_bits(csharp2cuda_u64_shr(((((unsigned long long)(d))) * (x)), 32)));
                unsigned long long* csharp2cuda_temp_1 = &(x);
#line 447 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_1) = ((unsigned long long)(csharp2cuda_i64_add(csharp2cuda_i64_from_bits(x), csharp2cuda_i64_shr(csharp2cuda_i64_mul(csharp2cuda_i64_from_bits(x), e), 31)))));
#line 445 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            }
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_0 = &(i);
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 449 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long xw = csharp2cuda_u64_shl(x, 31);
    unsigned long long y = csharp2cuda_u64_shl(b, 11);
    long long ew = csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, 62), csharp2cuda_i64_from_bits(cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(y, xw)));
    long long ew4 = csharp2cuda_i64_shl(ew, 2);
    unsigned long long* csharp2cuda_temp_2 = &(xw);
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_4;
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ew4) < (0LL)))
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_4 = xw;
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_4 = 0ull;
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) + (((cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(xw, ((unsigned long long)(ew4)))) - (csharp2cuda_temp_4)))));
    unsigned long long q = csharp2cuda_u64_shr(cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(csharp2cuda_u64_shl(qa, 10), xw), 6);
    long long rem = csharp2cuda_i64_from_bits(((csharp2cuda_u64_shl(qa, 55)) - (((q) * (b)))));
    long long bs = csharp2cuda_i64_from_bits(b);
    {
#line 457 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
#line 457 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        while (true)
#line 457 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 457 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            if (!(((i) < (3))))
#line 457 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                break;
            {
                bool low = ((rem) < (0LL));
                unsigned long long* csharp2cuda_temp_6 = &(q);
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_8;
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (low)
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_8 = 1ull;
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                else
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_8 = 0ull;
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_6) = ((csharp2cuda_temp_7) - (csharp2cuda_temp_8)));
                long long* csharp2cuda_temp_9 = &(rem);
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_11;
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (low)
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_11 = bs;
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                else
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_11 = 0LL;
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, csharp2cuda_temp_11));
#line 458 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            }
#line 457 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_5 = &(i);
#line 457 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 457 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 457 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        while (true)
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            if (!(((i) < (3))))
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                break;
            {
                bool high = ((rem) >= (bs));
                unsigned long long* csharp2cuda_temp_13 = &(q);
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_15;
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (high)
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_15 = 1ull;
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                else
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_15 = 0ull;
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_13) = ((csharp2cuda_temp_14) + (csharp2cuda_temp_15)));
                long long* csharp2cuda_temp_16 = &(rem);
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_18;
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (high)
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_18 = bs;
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                else
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_18 = 0LL;
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_16) = csharp2cuda_i64_sub(csharp2cuda_temp_17, csharp2cuda_temp_18));
#line 464 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            }
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_12 = &(i);
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_19;
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((rem) != (0LL)))
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_19 = 1ull;
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_19 = 0ull;
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 469 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((csharp2cuda_u64_shl(q, 7)) | (csharp2cuda_temp_19));
#line 441 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 494 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_RootNewton_f1c525ed628ec4da(unsigned long long mp)
#line 495 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned int m = ((unsigned int)(csharp2cuda_u64_shr(mp, 22)));
    unsigned long long y = ((2276332667ull) - (csharp2cuda_u64_shr(((323196289ull) * (((unsigned long long)(m)))), 30)));
    {
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        while (true)
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            if (!(((i) < (4))))
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                break;
            {
                unsigned long long sq = csharp2cuda_u64_shr(((y) * (y)), 31);
                unsigned long long t = csharp2cuda_u64_shr(((((unsigned long long)(m))) * (sq)), 30);
                unsigned long long* csharp2cuda_temp_1 = &(y);
#line 502 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_1) = csharp2cuda_u64_shr(((y) * (((csharp2cuda_u64_shl(3ull, 31)) - (t)))), 32));
#line 499 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            }
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_0 = &(i);
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 504 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long yw = csharp2cuda_u64_shl(y, 32);
    unsigned long long mw = csharp2cuda_u64_shl(mp, 10);
    long long ew = csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, 60), csharp2cuda_i64_from_bits(cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(mw, cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(yw, yw))));
    long long ew3 = csharp2cuda_i64_shl(ew, 3);
    unsigned long long* csharp2cuda_temp_2 = &(yw);
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_4;
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ew3) < (0LL)))
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_4 = yw;
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_4 = 0ull;
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 508 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) + (((cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(yw, ((unsigned long long)(ew3)))) - (csharp2cuda_temp_4)))));
    unsigned long long root = csharp2cuda_u64_shr(cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(mw, yw), 7);
    long long rem = csharp2cuda_i64_from_bits(((csharp2cuda_u64_shl(mp, 56)) - (((root) * (root)))));
    {
#line 511 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
#line 511 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        while (true)
#line 511 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 511 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            if (!(((i) < (3))))
#line 511 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                break;
            {
                bool low = ((rem) < (0LL));
                long long* csharp2cuda_temp_6 = &(rem);
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_8;
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (low)
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_8 = csharp2cuda_i64_from_bits(((csharp2cuda_u64_shl(root, 1)) - (1ull)));
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                else
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_8 = 0LL;
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 514 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_6) = csharp2cuda_i64_add(csharp2cuda_temp_7, csharp2cuda_temp_8));
                unsigned long long* csharp2cuda_temp_9 = &(root);
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_11;
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (low)
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_11 = 1ull;
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                else
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_11 = 0ull;
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 515 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_9) = ((csharp2cuda_temp_10) - (csharp2cuda_temp_11)));
#line 512 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            }
#line 511 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_5 = &(i);
#line 511 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 511 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 511 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        while (true)
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            if (!(((i) < (3))))
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                break;
            {
                bool high = ((rem) > (csharp2cuda_i64_from_bits(csharp2cuda_u64_shl(root, 1))));
                long long* csharp2cuda_temp_13 = &(rem);
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_15;
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (high)
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_15 = csharp2cuda_i64_from_bits(((csharp2cuda_u64_shl(root, 1)) + (1ull)));
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                else
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_15 = 0LL;
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 520 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_13) = csharp2cuda_i64_sub(csharp2cuda_temp_14, csharp2cuda_temp_15));
                unsigned long long* csharp2cuda_temp_16 = &(root);
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_18;
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (high)
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_18 = 1ull;
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                else
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                {
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_18 = 0ull;
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                }
#line 521 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                (*(csharp2cuda_temp_16) = ((csharp2cuda_temp_17) + (csharp2cuda_temp_18)));
#line 518 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            }
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_12 = &(i);
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 517 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_19;
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((rem) != (0LL)))
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_19 = 1ull;
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_19 = 0ull;
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 523 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((csharp2cuda_u64_shl(root, 8)) | (csharp2cuda_temp_19));
#line 495 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 151 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned int cs2cuda_global_namespace_MathBlockSoftDouble_RoundPackSingle_15aba7f2111485ce(unsigned int sign, int ex, unsigned long long sig)
#line 152 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    if (((ex) >= (255)))
#line 153 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 153 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((sign) | (2139095040u));
#line 153 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    bool sub = ((ex) <= (0));
    if (sub)
#line 155 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 155 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_0 = &(sig);
#line 155 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_0) = cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(sig, csharp2cuda_i32_sub(1, ex)));
#line 155 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    unsigned long long rb = ((sig) & (549755813887ull));
    unsigned long long* csharp2cuda_temp_1 = &(sig);
#line 157 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    (*(csharp2cuda_temp_1) = csharp2cuda_u64_shr(((sig) + (274877906944ull)), 39));
    if (((rb) == (274877906944ull)))
#line 158 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 158 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(sig);
#line 158 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 158 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) & ((~(1ull)))));
#line 158 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (sub)
#line 159 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 159 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((sign) | (((unsigned int)(sig))));
#line 159 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    return ((sign) | (((csharp2cuda_u32_shl(((unsigned int)(csharp2cuda_i32_sub(ex, 1))), 23)) + (((unsigned int)(sig))))));
#line 152 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 138 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(unsigned long long sign, int ex, unsigned long long sig)
#line 139 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    if (((ex) >= (2047)))
#line 140 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 140 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((sign) | (9218868437227405312ull));
#line 140 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    bool sub = ((ex) <= (0));
    if (sub)
#line 142 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 142 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_0 = &(sig);
#line 142 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_0) = cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(sig, csharp2cuda_i32_sub(1, ex)));
#line 142 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    unsigned long long rb = ((sig) & (1023ull));
    unsigned long long* csharp2cuda_temp_1 = &(sig);
#line 144 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    (*(csharp2cuda_temp_1) = csharp2cuda_u64_shr(((sig) + (512ull)), 10));
    if (((rb) == (512ull)))
#line 145 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 145 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(sig);
#line 145 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 145 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) & ((~(1ull)))));
#line 145 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (sub)
#line 146 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 146 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((sign) | (sig));
#line 146 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    return ((sign) | (((csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_i32_sub(ex, 1))), 52)) + (sig))));
#line 139 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 82 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(unsigned long long x, int d)
#line 83 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    if (((d) <= (0)))
#line 84 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 84 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return x;
#line 84 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((d) >= (63)))
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_0;
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((x) != (0ull)))
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 1ull;
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 0ull;
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return csharp2cuda_temp_0;
#line 85 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    unsigned long long lost = ((x) & (((csharp2cuda_u64_shl(1ull, d)) - (1ull))));
    unsigned long long csharp2cuda_temp_1;
#line 87 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((lost) != (0ull)))
#line 87 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 87 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = 1ull;
#line 87 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 87 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 87 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 87 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = 0ull;
#line 87 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 87 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((csharp2cuda_u64_shr(x, d)) | (csharp2cuda_temp_1));
#line 83 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Sqrt_bd3bd0250e546faf(unsigned long long a)
#line 475 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned long long s = ((a) & (9223372036854775808ull));
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
    unsigned long long fa = ((a) & (4503599627370495ull));
    if (((ea) == (2047)))
    {
        if (((fa) != (0ull)))
#line 481 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 481 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
#line 481 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
        unsigned long long csharp2cuda_temp_0;
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((s) != (0ull)))
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 9221120237041090560ull;
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = a;
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return csharp2cuda_temp_0;
#line 480 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_1;
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((fa) == (0ull));
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = false;
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_1)
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return a;
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((s) != (0ull)))
#line 485 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 485 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return 9221120237041090560ull;
#line 485 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((ea) == (0)))
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fa), 11);
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(fa);
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_2) = csharp2cuda_u64_shl(csharp2cuda_temp_3, lz));
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_4 = &(ea);
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_sub(1, lz));
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_5 = &(fa);
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_5) = ((csharp2cuda_temp_6) | (4503599627370496ull)));
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    int e = csharp2cuda_i32_sub(ea, 1023);
    if (((csharp2cuda_i32_and(e, 1)) != (0)))
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_7 = &(fa);
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_7) = csharp2cuda_u64_shl(csharp2cuda_temp_8, 1));
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_9 = &(e);
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_9) = csharp2cuda_i32_sub(csharp2cuda_temp_10, 1));
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    unsigned long long sig = cs2cuda_global_namespace_MathBlockSoftDouble_RootNewton_f1c525ed628ec4da(fa);
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(0ull, csharp2cuda_i32_add(csharp2cuda_i32_shr(e, 1), 1023), sig);
#line 475 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 386 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Sub_987abd19fac8cf55(unsigned long long a, unsigned long long b)
#line 386 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 386 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(a, ((b) ^ (9223372036854775808ull)));
#line 386 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 230 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned int cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(unsigned long long a)
#line 231 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    unsigned int sign = ((((unsigned int)(csharp2cuda_u64_shr(a, 32)))) & (2147483648u));
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
    unsigned long long fa = ((a) & (4503599627370495ull));
    if (((ea) == (2047)))
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned int csharp2cuda_temp_0;
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((fa) != (0ull)))
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 2143289344u;
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        else
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = ((sign) | (2139095040u));
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        }
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return csharp2cuda_temp_0;
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    bool csharp2cuda_temp_1;
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((fa) == (0ull));
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = false;
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_1)
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return sign;
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    if (((ea) == (0)))
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fa), 11);
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(fa);
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_2) = csharp2cuda_u64_shl(csharp2cuda_temp_3, lz));
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_4 = &(ea);
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_sub(1, lz));
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_5 = &(fa);
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        (*(csharp2cuda_temp_5) = ((csharp2cuda_temp_6) | (4503599627370496ull)));
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPackSingle_15aba7f2111485ce(sign, csharp2cuda_i32_sub(ea, 896), csharp2cuda_u64_shl(fa, 10));
#line 231 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 205 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ long long cs2cuda_global_namespace_MathBlockSoftDouble_TotalOrderKey_4c3a3c576a0c3176(unsigned long long a)
#line 206 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
    long long bits = csharp2cuda_i64_from_bits(a);
    long long csharp2cuda_temp_0;
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((bits) >= (0LL)))
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = bits;
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    else
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_xor(bits, 9223372036854775807LL);
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    }
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return csharp2cuda_temp_0;
#line 206 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
}

#line 1756 "WindowModule.cs"
__device__ float mathblocks_pseudomedian_of_sorted(float* sorted, int count)
#line 1758 "WindowModule.cs"
{
    int sample_count = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Count_71a5c9f4b68ef4d4(count);
    float csharp2cuda_temp_0_storage[16] = {};
#line 1760 "WindowModule.cs"
    float* samples = csharp2cuda_temp_0_storage;
    {
#line 1761 "WindowModule.cs"
        int index = 0;
#line 1761 "WindowModule.cs"
        while (true)
#line 1761 "WindowModule.cs"
        {
#line 1761 "WindowModule.cs"
            if (!(((index) < (sample_count))))
#line 1761 "WindowModule.cs"
                break;
            float* csharp2cuda_temp_2 = &((samples)[index]);
#line 1762 "WindowModule.cs"
            float csharp2cuda_temp_3 = (sorted)[cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Rank_9841212bd35bac27(index, sample_count, count)];
#line 1762 "WindowModule.cs"
            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 1761 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 1761 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 1761 "WindowModule.cs"
        }
#line 1761 "WindowModule.cs"
    }
#line 1763 "WindowModule.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Value_41f7dca46d3f1b4a(samples, sample_count, count, sorted, ((unsigned long long*)(nullptr)), 0, 0, csharp2cuda_i32_sub(count, 1));
#line 1758 "WindowModule.cs"
}

#line 919 "WindowModule.cs"
__device__ void mathblocks_window_accurate_rows(
    int source,
    float* x,
    int count,
    int width,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    int thread,
    int threads,
    MathBlockSlot* output)
#line 932 "WindowModule.cs"
{
    long long csharp2cuda_temp_0 = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 933 "WindowModule.cs"
    int share = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
    int csharp2cuda_temp_1 = csharp2cuda_i32_div(width, 8);
#line 934 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 934 "WindowModule.cs"
    if (((share) > (csharp2cuda_temp_1)))
#line 934 "WindowModule.cs"
    {
#line 934 "WindowModule.cs"
        csharp2cuda_temp_2 = share;
#line 934 "WindowModule.cs"
    }
#line 934 "WindowModule.cs"
    else
#line 934 "WindowModule.cs"
    {
#line 934 "WindowModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_div(width, 8);
#line 934 "WindowModule.cs"
    }
#line 934 "WindowModule.cs"
    int stretch = csharp2cuda_temp_2;
    long long start = csharp2cuda_i64_mul(((long long)(thread)), ((long long)(stretch)));
    if (((start) >= (((long long)(count)))))
#line 936 "WindowModule.cs"
    {
        return;
#line 936 "WindowModule.cs"
    }
#line 938 "WindowModule.cs"
    int begin = csharp2cuda_i32_from_bits(start);
    int csharp2cuda_temp_3;
#line 939 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(count, begin)) < (stretch)))
#line 939 "WindowModule.cs"
    {
#line 939 "WindowModule.cs"
        csharp2cuda_temp_3 = count;
#line 939 "WindowModule.cs"
    }
#line 939 "WindowModule.cs"
    else
#line 939 "WindowModule.cs"
    {
#line 939 "WindowModule.cs"
        csharp2cuda_temp_3 = csharp2cuda_i32_add(begin, stretch);
#line 939 "WindowModule.cs"
    }
#line 939 "WindowModule.cs"
    int end = csharp2cuda_temp_3;
    cs2cuda_Supprocom_MathBlocks_MathBlockWindowAccurateSum_Run_9fbbc819fe7e66aa(x, begin, end, width, csharp2cuda_i32_sub(source, 53), csharp2cuda_pointer_add(result, begin), ((unsigned char*)(nullptr)));
#line 942 "WindowModule.cs"
    {
#line 942 "WindowModule.cs"
        int row = begin;
#line 942 "WindowModule.cs"
        while (true)
#line 942 "WindowModule.cs"
        {
#line 942 "WindowModule.cs"
            if (!(((row) < (end))))
#line 942 "WindowModule.cs"
                break;
            {
                float value = (result)[row];
                bool computed = isfinite(value);
                if (sibling)
#line 946 "WindowModule.cs"
                {
                    int* csharp2cuda_temp_5 = &((boolean_result)[row]);
#line 947 "WindowModule.cs"
                    (*(csharp2cuda_temp_5) = computed);
#line 946 "WindowModule.cs"
                }
#line 946 "WindowModule.cs"
                else
#line 946 "WindowModule.cs"
                {
#line 949 "WindowModule.cs"
                    float* csharp2cuda_temp_6 = &((result)[row]);
#line 949 "WindowModule.cs"
                    float csharp2cuda_temp_7;
#line 949 "WindowModule.cs"
                    if (computed)
#line 949 "WindowModule.cs"
                    {
#line 949 "WindowModule.cs"
                        csharp2cuda_temp_7 = value;
#line 949 "WindowModule.cs"
                    }
#line 949 "WindowModule.cs"
                    else
#line 949 "WindowModule.cs"
                    {
#line 949 "WindowModule.cs"
                        csharp2cuda_temp_7 = fill;
#line 949 "WindowModule.cs"
                    }
#line 949 "WindowModule.cs"
                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 946 "WindowModule.cs"
                }
#line 943 "WindowModule.cs"
            }
#line 942 "WindowModule.cs"
            int* csharp2cuda_temp_4 = &(row);
#line 942 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 942 "WindowModule.cs"
        }
#line 942 "WindowModule.cs"
    }
#line 951 "WindowModule.cs"
    mathblocks_window_clear_owned(x, begin, end, output);
#line 932 "WindowModule.cs"
}

#line 656 "WindowModule.cs"
__device__ bool mathblocks_window_central_moment(
    const float* values,
    int count,
    float order_value,
    float* value)
#line 662 "WindowModule.cs"
{
    int order = 0;
    bool csharp2cuda_temp_0;
#line 664 "WindowModule.cs"
    if (!(((count) <= (0))))
#line 664 "WindowModule.cs"
    {
#line 664 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 664 "WindowModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 664 "WindowModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
#line 664 "WindowModule.cs"
    }
#line 664 "WindowModule.cs"
    else
#line 664 "WindowModule.cs"
    {
#line 664 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
#line 664 "WindowModule.cs"
    }
#line 664 "WindowModule.cs"
    if (csharp2cuda_temp_0)
#line 664 "WindowModule.cs"
    {
        return false;
#line 664 "WindowModule.cs"
    }
#line 666 "WindowModule.cs"
    float mean = __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
    float sum = 0.0f;
    if (((order) == (0)))
    {
        {
#line 670 "WindowModule.cs"
            int index = 0;
#line 670 "WindowModule.cs"
            while (true)
#line 670 "WindowModule.cs"
            {
#line 670 "WindowModule.cs"
                if (!(((index) < (count))))
#line 670 "WindowModule.cs"
                    break;
                float* csharp2cuda_temp_4 = &(sum);
#line 671 "WindowModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 671 "WindowModule.cs"
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, 1.0f));
#line 670 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(index);
#line 670 "WindowModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 670 "WindowModule.cs"
            }
#line 670 "WindowModule.cs"
        }
#line 669 "WindowModule.cs"
    }
#line 668 "WindowModule.cs"
    else
#line 668 "WindowModule.cs"
    {
#line 673 "WindowModule.cs"
        if (((order) == (1)))
        {
            {
#line 675 "WindowModule.cs"
                int index = 0;
#line 675 "WindowModule.cs"
                while (true)
#line 675 "WindowModule.cs"
                {
#line 675 "WindowModule.cs"
                    if (!(((index) < (count))))
#line 675 "WindowModule.cs"
                        break;
                    float* csharp2cuda_temp_7 = &(sum);
#line 676 "WindowModule.cs"
                    float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 676 "WindowModule.cs"
                    float csharp2cuda_temp_9 = (values)[index];
#line 676 "WindowModule.cs"
                    (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, __fsub_rn(csharp2cuda_temp_9, mean)));
#line 675 "WindowModule.cs"
                    int* csharp2cuda_temp_6 = &(index);
#line 675 "WindowModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 675 "WindowModule.cs"
                }
#line 675 "WindowModule.cs"
            }
#line 674 "WindowModule.cs"
        }
#line 673 "WindowModule.cs"
        else
#line 673 "WindowModule.cs"
        {
#line 678 "WindowModule.cs"
            if (((order) == (2)))
            {
                {
#line 680 "WindowModule.cs"
                    int index = 0;
#line 680 "WindowModule.cs"
                    while (true)
#line 680 "WindowModule.cs"
                    {
#line 680 "WindowModule.cs"
                        if (!(((index) < (count))))
#line 680 "WindowModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_11 = (values)[index];
#line 682 "WindowModule.cs"
                            float change = __fsub_rn(csharp2cuda_temp_11, mean);
                            float* csharp2cuda_temp_12 = &(sum);
#line 683 "WindowModule.cs"
                            float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 683 "WindowModule.cs"
                            (*(csharp2cuda_temp_12) = __fadd_rn(csharp2cuda_temp_13, __fmul_rn(change, change)));
#line 681 "WindowModule.cs"
                        }
#line 680 "WindowModule.cs"
                        int* csharp2cuda_temp_10 = &(index);
#line 680 "WindowModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
#line 680 "WindowModule.cs"
                    }
#line 680 "WindowModule.cs"
                }
#line 679 "WindowModule.cs"
            }
#line 678 "WindowModule.cs"
            else
#line 678 "WindowModule.cs"
            {
#line 686 "WindowModule.cs"
                if (((order) == (3)))
                {
                    {
#line 688 "WindowModule.cs"
                        int index = 0;
#line 688 "WindowModule.cs"
                        while (true)
#line 688 "WindowModule.cs"
                        {
#line 688 "WindowModule.cs"
                            if (!(((index) < (count))))
#line 688 "WindowModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_15 = (values)[index];
#line 690 "WindowModule.cs"
                                float change = __fsub_rn(csharp2cuda_temp_15, mean);
                                float* csharp2cuda_temp_16 = &(sum);
#line 691 "WindowModule.cs"
                                float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 691 "WindowModule.cs"
                                (*(csharp2cuda_temp_16) = __fadd_rn(csharp2cuda_temp_17, __fmul_rn(change, __fmul_rn(change, change))));
#line 689 "WindowModule.cs"
                            }
#line 688 "WindowModule.cs"
                            int* csharp2cuda_temp_14 = &(index);
#line 688 "WindowModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 688 "WindowModule.cs"
                        }
#line 688 "WindowModule.cs"
                    }
#line 687 "WindowModule.cs"
                }
#line 686 "WindowModule.cs"
                else
#line 686 "WindowModule.cs"
                {
#line 694 "WindowModule.cs"
                    if (((order) == (4)))
                    {
                        {
#line 696 "WindowModule.cs"
                            int index = 0;
#line 696 "WindowModule.cs"
                            while (true)
#line 696 "WindowModule.cs"
                            {
#line 696 "WindowModule.cs"
                                if (!(((index) < (count))))
#line 696 "WindowModule.cs"
                                    break;
                                {
                                    float csharp2cuda_temp_19 = (values)[index];
#line 698 "WindowModule.cs"
                                    float change = __fsub_rn(csharp2cuda_temp_19, mean);
                                    float square = __fmul_rn(change, change);
                                    float* csharp2cuda_temp_20 = &(sum);
#line 700 "WindowModule.cs"
                                    float csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 700 "WindowModule.cs"
                                    (*(csharp2cuda_temp_20) = __fadd_rn(csharp2cuda_temp_21, __fmul_rn(square, square)));
#line 697 "WindowModule.cs"
                                }
#line 696 "WindowModule.cs"
                                int* csharp2cuda_temp_18 = &(index);
#line 696 "WindowModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 696 "WindowModule.cs"
                            }
#line 696 "WindowModule.cs"
                        }
#line 695 "WindowModule.cs"
                    }
#line 694 "WindowModule.cs"
                    else
#line 704 "WindowModule.cs"
                    {
                        {
#line 705 "WindowModule.cs"
                            int index = 0;
#line 705 "WindowModule.cs"
                            while (true)
#line 705 "WindowModule.cs"
                            {
#line 705 "WindowModule.cs"
                                if (!(((index) < (count))))
#line 705 "WindowModule.cs"
                                    break;
                                {
                                    float csharp2cuda_temp_23 = (values)[index];
#line 707 "WindowModule.cs"
                                    float power_base = __fsub_rn(csharp2cuda_temp_23, mean);
                                    float result = 1.0f;
                                    {
#line 709 "WindowModule.cs"
                                        int remaining = order;
#line 709 "WindowModule.cs"
                                        while (true)
#line 709 "WindowModule.cs"
                                        {
#line 709 "WindowModule.cs"
                                            if (!(((remaining) != (0))))
#line 709 "WindowModule.cs"
                                                break;
                                            {
                                                if (((csharp2cuda_i32_and(remaining, 1)) != (0)))
#line 711 "WindowModule.cs"
                                                {
                                                    float* csharp2cuda_temp_26 = &(result);
#line 712 "WindowModule.cs"
                                                    float csharp2cuda_temp_27 = *(csharp2cuda_temp_26);
#line 712 "WindowModule.cs"
                                                    (*(csharp2cuda_temp_26) = __fmul_rn(csharp2cuda_temp_27, power_base));
#line 711 "WindowModule.cs"
                                                }
#line 713 "WindowModule.cs"
                                                if (((remaining) > (1)))
#line 713 "WindowModule.cs"
                                                {
                                                    float* csharp2cuda_temp_28 = &(power_base);
#line 714 "WindowModule.cs"
                                                    float csharp2cuda_temp_29 = *(csharp2cuda_temp_28);
#line 714 "WindowModule.cs"
                                                    (*(csharp2cuda_temp_28) = __fmul_rn(csharp2cuda_temp_29, power_base));
#line 713 "WindowModule.cs"
                                                }
#line 710 "WindowModule.cs"
                                            }
#line 709 "WindowModule.cs"
                                            int* csharp2cuda_temp_24 = &(remaining);
#line 709 "WindowModule.cs"
                                            int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 709 "WindowModule.cs"
                                            (*(csharp2cuda_temp_24) = csharp2cuda_i32_shr(csharp2cuda_temp_25, 1));
#line 709 "WindowModule.cs"
                                        }
#line 709 "WindowModule.cs"
                                    }
#line 716 "WindowModule.cs"
                                    float* csharp2cuda_temp_30 = &(sum);
#line 716 "WindowModule.cs"
                                    float csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
#line 716 "WindowModule.cs"
                                    (*(csharp2cuda_temp_30) = __fadd_rn(csharp2cuda_temp_31, result));
#line 706 "WindowModule.cs"
                                }
#line 705 "WindowModule.cs"
                                int* csharp2cuda_temp_22 = &(index);
#line 705 "WindowModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 705 "WindowModule.cs"
                            }
#line 705 "WindowModule.cs"
                        }
#line 704 "WindowModule.cs"
                    }
#line 686 "WindowModule.cs"
                }
#line 678 "WindowModule.cs"
            }
#line 673 "WindowModule.cs"
        }
#line 668 "WindowModule.cs"
    }
#line 719 "WindowModule.cs"
    float* csharp2cuda_temp_32 = value;
#line 719 "WindowModule.cs"
    float csharp2cuda_temp_33 = __fdiv_rn(sum, ((float)(count)));
#line 719 "WindowModule.cs"
    (*(csharp2cuda_temp_32) = csharp2cuda_temp_33);
    float csharp2cuda_temp_34 = *(value);
#line 720 "WindowModule.cs"
    return isfinite(csharp2cuda_temp_34);
#line 662 "WindowModule.cs"
}

#line 1779 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output)
#line 1785 "WindowModule.cs"
{
    bool finite = true;
    {
#line 1787 "WindowModule.cs"
        int row = first_row;
#line 1787 "WindowModule.cs"
        while (true)
#line 1787 "WindowModule.cs"
        {
#line 1787 "WindowModule.cs"
            if (!(((row) < (last_row))))
#line 1787 "WindowModule.cs"
                break;
            bool* csharp2cuda_temp_1 = &(finite);
#line 1788 "WindowModule.cs"
            bool csharp2cuda_temp_2;
#line 1788 "WindowModule.cs"
            if (finite)
#line 1788 "WindowModule.cs"
            {
#line 1788 "WindowModule.cs"
                float csharp2cuda_temp_3 = (a)[row];
#line 1788 "WindowModule.cs"
                csharp2cuda_temp_2 = isfinite(csharp2cuda_temp_3);
#line 1788 "WindowModule.cs"
            }
#line 1788 "WindowModule.cs"
            else
#line 1788 "WindowModule.cs"
            {
#line 1788 "WindowModule.cs"
                csharp2cuda_temp_2 = false;
#line 1788 "WindowModule.cs"
            }
#line 1788 "WindowModule.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 1787 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 1787 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 1787 "WindowModule.cs"
        }
#line 1787 "WindowModule.cs"
    }
#line 1789 "WindowModule.cs"
    if ((!(finite)))
#line 1789 "WindowModule.cs"
    {
        atomicExch(&((output)->valid), 0);
#line 1789 "WindowModule.cs"
    }
#line 1785 "WindowModule.cs"
}

#line 2046 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 2052 "WindowModule.cs"
{
#line 2058 "WindowModule.cs"
    int csharp2cuda_temp_0 = threadIdx.x;
#line 2053 "WindowModule.cs"
    mathblocks_window_run(opcode, inputs, input_count, output, csharp2cuda_temp_0, blockDim.x, csharp2cuda_i32_neg(1), 0);
#line 2052 "WindowModule.cs"
}

#line 235 "WindowModule.cs"
__device__ void mathblocks_window_distance_rows(
    float* x,
    float* y,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    unsigned int* state,
    int lane,
    int lanes)
#line 249 "WindowModule.cs"
{
    int csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(width, lanes), 1), lanes);
#line 250 "WindowModule.cs"
    int stride = csharp2cuda_i32_mul(csharp2cuda_temp_0, lanes);
    int* q = ((int*)(state));
    int* r = csharp2cuda_pointer_add(q, stride);
    unsigned int* a = csharp2cuda_pointer_add(state, csharp2cuda_i64_mul(2LL, ((long long)(stride))));
    unsigned int* b = csharp2cuda_pointer_add(state, csharp2cuda_i64_mul(3LL, ((long long)(stride))));
    long long* batch = ((long long*)(csharp2cuda_pointer_add(state, csharp2cuda_i64_mul(4LL, ((long long)(stride))))));
    int* units = ((int*)(csharp2cuda_pointer_add(csharp2cuda_pointer_add(state, csharp2cuda_i64_mul(4LL, ((long long)(stride)))), csharp2cuda_i32_mul(22, lanes))));
    int bits = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Bits_096528a7d237b0f9(width);
    float csharp2cuda_temp_1_storage[4] = {};
#line 258 "WindowModule.cs"
    float* extremes = csharp2cuda_temp_1_storage;
    long long csharp2cuda_temp_2_storage[7] = {};
#line 259 "WindowModule.cs"
    long long* running = csharp2cuda_temp_2_storage;
    long long csharp2cuda_temp_3_storage[9] = {};
#line 260 "WindowModule.cs"
    long long* pass = csharp2cuda_temp_3_storage;
    long long csharp2cuda_temp_4_storage[11] = {};
#line 261 "WindowModule.cs"
    long long* totals = csharp2cuda_temp_4_storage;
    bool held = false;
    int held_x = 0;
    int held_y = 0;
    int n = 0;
    {
#line 266 "WindowModule.cs"
        int end = first_row;
#line 266 "WindowModule.cs"
        while (true)
#line 266 "WindowModule.cs"
        {
#line 266 "WindowModule.cs"
            if (!(((end) < (last_row))))
#line 266 "WindowModule.cs"
                break;
            {
                int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
                bool window = ((end) >= (csharp2cuda_i32_sub(width, 1)));
                int exponent_x = 0;
                int exponent_y = 0;
                if (window)
                {
                    cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Extremes_494ab2a57450f3ec(x, y, first, lane, lanes, width, extremes);
                    {
#line 275 "WindowModule.cs"
                        int offset = csharp2cuda_i32_div(lanes, 2);
#line 275 "WindowModule.cs"
                        while (true)
#line 275 "WindowModule.cs"
                        {
#line 275 "WindowModule.cs"
                            if (!(((offset) > (0))))
#line 275 "WindowModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_8 = (extremes)[0];
#line 277 "WindowModule.cs"
                                float low_x = mathblocks_window_warp_shuffle(csharp2cuda_temp_8, offset);
                                float csharp2cuda_temp_9 = (extremes)[1];
#line 278 "WindowModule.cs"
                                float high_x = mathblocks_window_warp_shuffle(csharp2cuda_temp_9, offset);
                                float csharp2cuda_temp_10 = (extremes)[2];
#line 279 "WindowModule.cs"
                                float low_y = mathblocks_window_warp_shuffle(csharp2cuda_temp_10, offset);
                                float csharp2cuda_temp_11 = (extremes)[3];
#line 280 "WindowModule.cs"
                                float high_y = mathblocks_window_warp_shuffle(csharp2cuda_temp_11, offset);
                                float* csharp2cuda_temp_12 = &((extremes)[0]);
#line 281 "WindowModule.cs"
                                float csharp2cuda_temp_13 = (extremes)[0];
#line 281 "WindowModule.cs"
                                float csharp2cuda_temp_14;
#line 281 "WindowModule.cs"
                                if (((low_x) < (csharp2cuda_temp_13)))
#line 281 "WindowModule.cs"
                                {
#line 281 "WindowModule.cs"
                                    csharp2cuda_temp_14 = low_x;
#line 281 "WindowModule.cs"
                                }
#line 281 "WindowModule.cs"
                                else
#line 281 "WindowModule.cs"
                                {
#line 281 "WindowModule.cs"
                                    csharp2cuda_temp_14 = (extremes)[0];
#line 281 "WindowModule.cs"
                                }
#line 281 "WindowModule.cs"
                                (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
                                float* csharp2cuda_temp_15 = &((extremes)[1]);
#line 282 "WindowModule.cs"
                                float csharp2cuda_temp_16 = (extremes)[1];
#line 282 "WindowModule.cs"
                                float csharp2cuda_temp_17;
#line 282 "WindowModule.cs"
                                if (((high_x) > (csharp2cuda_temp_16)))
#line 282 "WindowModule.cs"
                                {
#line 282 "WindowModule.cs"
                                    csharp2cuda_temp_17 = high_x;
#line 282 "WindowModule.cs"
                                }
#line 282 "WindowModule.cs"
                                else
#line 282 "WindowModule.cs"
                                {
#line 282 "WindowModule.cs"
                                    csharp2cuda_temp_17 = (extremes)[1];
#line 282 "WindowModule.cs"
                                }
#line 282 "WindowModule.cs"
                                (*(csharp2cuda_temp_15) = csharp2cuda_temp_17);
                                float* csharp2cuda_temp_18 = &((extremes)[2]);
#line 283 "WindowModule.cs"
                                float csharp2cuda_temp_19 = (extremes)[2];
#line 283 "WindowModule.cs"
                                float csharp2cuda_temp_20;
#line 283 "WindowModule.cs"
                                if (((low_y) < (csharp2cuda_temp_19)))
#line 283 "WindowModule.cs"
                                {
#line 283 "WindowModule.cs"
                                    csharp2cuda_temp_20 = low_y;
#line 283 "WindowModule.cs"
                                }
#line 283 "WindowModule.cs"
                                else
#line 283 "WindowModule.cs"
                                {
#line 283 "WindowModule.cs"
                                    csharp2cuda_temp_20 = (extremes)[2];
#line 283 "WindowModule.cs"
                                }
#line 283 "WindowModule.cs"
                                (*(csharp2cuda_temp_18) = csharp2cuda_temp_20);
                                float* csharp2cuda_temp_21 = &((extremes)[3]);
#line 284 "WindowModule.cs"
                                float csharp2cuda_temp_22 = (extremes)[3];
#line 284 "WindowModule.cs"
                                float csharp2cuda_temp_23;
#line 284 "WindowModule.cs"
                                if (((high_y) > (csharp2cuda_temp_22)))
#line 284 "WindowModule.cs"
                                {
#line 284 "WindowModule.cs"
                                    csharp2cuda_temp_23 = high_y;
#line 284 "WindowModule.cs"
                                }
#line 284 "WindowModule.cs"
                                else
#line 284 "WindowModule.cs"
                                {
#line 284 "WindowModule.cs"
                                    csharp2cuda_temp_23 = (extremes)[3];
#line 284 "WindowModule.cs"
                                }
#line 284 "WindowModule.cs"
                                (*(csharp2cuda_temp_21) = csharp2cuda_temp_23);
#line 276 "WindowModule.cs"
                            }
#line 275 "WindowModule.cs"
                            int* csharp2cuda_temp_6 = &(offset);
#line 275 "WindowModule.cs"
                            int csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 275 "WindowModule.cs"
                            (*(csharp2cuda_temp_6) = csharp2cuda_i32_div(csharp2cuda_temp_7, 2));
#line 275 "WindowModule.cs"
                        }
#line 275 "WindowModule.cs"
                    }
#line 286 "WindowModule.cs"
                    if (((lane) == (0)))
                    {
                        int unit_x = 0;
                        int unit_y = 0;
                        int* csharp2cuda_temp_24 = &((units)[0]);
#line 290 "WindowModule.cs"
                        int* csharp2cuda_temp_25 = &(unit_x);
#line 290 "WindowModule.cs"
                        int* csharp2cuda_temp_26 = &(unit_y);
#line 290 "WindowModule.cs"
                        bool csharp2cuda_temp_27 = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Units_0b382cb50ce7e39c(extremes, bits, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 290 "WindowModule.cs"
                        int csharp2cuda_temp_28;
#line 290 "WindowModule.cs"
                        if (csharp2cuda_temp_27)
#line 290 "WindowModule.cs"
                        {
#line 290 "WindowModule.cs"
                            csharp2cuda_temp_28 = 1;
#line 290 "WindowModule.cs"
                        }
#line 290 "WindowModule.cs"
                        else
#line 290 "WindowModule.cs"
                        {
#line 290 "WindowModule.cs"
                            csharp2cuda_temp_28 = 0;
#line 290 "WindowModule.cs"
                        }
#line 290 "WindowModule.cs"
                        (*(csharp2cuda_temp_24) = csharp2cuda_temp_28);
                        int* csharp2cuda_temp_29 = &((units)[1]);
#line 291 "WindowModule.cs"
                        (*(csharp2cuda_temp_29) = unit_x);
                        int* csharp2cuda_temp_30 = &((units)[2]);
#line 292 "WindowModule.cs"
                        (*(csharp2cuda_temp_30) = unit_y);
#line 287 "WindowModule.cs"
                    }
#line 294 "WindowModule.cs"
                    if (((lanes) > (1)))
#line 294 "WindowModule.cs"
                    {
                        __syncwarp(4294967295u);
#line 294 "WindowModule.cs"
                    }
#line 296 "WindowModule.cs"
                    bool* csharp2cuda_temp_31 = &(window);
#line 296 "WindowModule.cs"
                    int csharp2cuda_temp_32 = (units)[0];
#line 296 "WindowModule.cs"
                    (*(csharp2cuda_temp_31) = ((csharp2cuda_temp_32) != (0)));
                    int* csharp2cuda_temp_33 = &(exponent_x);
#line 297 "WindowModule.cs"
                    int csharp2cuda_temp_34 = (units)[1];
#line 297 "WindowModule.cs"
                    (*(csharp2cuda_temp_33) = csharp2cuda_temp_34);
                    int* csharp2cuda_temp_35 = &(exponent_y);
#line 298 "WindowModule.cs"
                    int csharp2cuda_temp_36 = (units)[2];
#line 298 "WindowModule.cs"
                    (*(csharp2cuda_temp_35) = csharp2cuda_temp_36);
#line 273 "WindowModule.cs"
                }
#line 300 "WindowModule.cs"
                {
#line 300 "WindowModule.cs"
                    int index = 0;
#line 300 "WindowModule.cs"
                    while (true)
#line 300 "WindowModule.cs"
                    {
#line 300 "WindowModule.cs"
                        if (!(((index) < (9))))
#line 300 "WindowModule.cs"
                            break;
                        long long* csharp2cuda_temp_38 = &((pass)[index]);
#line 301 "WindowModule.cs"
                        (*(csharp2cuda_temp_38) = 0LL);
#line 300 "WindowModule.cs"
                        int* csharp2cuda_temp_37 = &(index);
#line 300 "WindowModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_37));
#line 300 "WindowModule.cs"
                    }
#line 300 "WindowModule.cs"
                }
#line 303 "WindowModule.cs"
                if (((lanes) > (1)))
#line 303 "WindowModule.cs"
                {
                    __syncwarp(4294967295u);
#line 303 "WindowModule.cs"
                }
#line 305 "WindowModule.cs"
                bool csharp2cuda_temp_39;
#line 305 "WindowModule.cs"
                if (window)
#line 305 "WindowModule.cs"
                {
#line 305 "WindowModule.cs"
                    csharp2cuda_temp_39 = held;
#line 305 "WindowModule.cs"
                }
#line 305 "WindowModule.cs"
                else
#line 305 "WindowModule.cs"
                {
#line 305 "WindowModule.cs"
                    csharp2cuda_temp_39 = false;
#line 305 "WindowModule.cs"
                }
#line 305 "WindowModule.cs"
                bool csharp2cuda_temp_40;
#line 305 "WindowModule.cs"
                if (csharp2cuda_temp_39)
#line 305 "WindowModule.cs"
                {
#line 305 "WindowModule.cs"
                    csharp2cuda_temp_40 = ((exponent_x) == (held_x));
#line 305 "WindowModule.cs"
                }
#line 305 "WindowModule.cs"
                else
#line 305 "WindowModule.cs"
                {
#line 305 "WindowModule.cs"
                    csharp2cuda_temp_40 = false;
#line 305 "WindowModule.cs"
                }
#line 305 "WindowModule.cs"
                bool csharp2cuda_temp_41;
#line 305 "WindowModule.cs"
                if (csharp2cuda_temp_40)
#line 305 "WindowModule.cs"
                {
#line 305 "WindowModule.cs"
                    csharp2cuda_temp_41 = ((exponent_y) == (held_y));
#line 305 "WindowModule.cs"
                }
#line 305 "WindowModule.cs"
                else
#line 305 "WindowModule.cs"
                {
#line 305 "WindowModule.cs"
                    csharp2cuda_temp_41 = false;
#line 305 "WindowModule.cs"
                }
#line 305 "WindowModule.cs"
                if (csharp2cuda_temp_41)
                {
                    int slot = csharp2cuda_i32_rem(end, width);
                    float csharp2cuda_temp_42 = (x)[end];
#line 308 "WindowModule.cs"
                    long long new_x = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_42, exponent_x);
                    float csharp2cuda_temp_43 = (y)[end];
#line 309 "WindowModule.cs"
                    long long new_y = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_43, exponent_y);
                    float csharp2cuda_temp_44 = (x)[csharp2cuda_i32_sub(first, 1)];
#line 310 "WindowModule.cs"
                    long long old_x = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_44, exponent_x);
                    float csharp2cuda_temp_45 = (y)[csharp2cuda_i32_sub(first, 1)];
#line 311 "WindowModule.cs"
                    long long old_y = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_45, exponent_y);
                    unsigned int gone_a = (a)[slot];
                    unsigned int gone_b = (b)[slot];
                    if (((lanes) > (1)))
#line 314 "WindowModule.cs"
                    {
                        __syncwarp(4294967295u);
#line 314 "WindowModule.cs"
                    }
#line 316 "WindowModule.cs"
                    int csharp2cuda_temp_46 = csharp2cuda_i32_rem(slot, lanes);
#line 316 "WindowModule.cs"
                    if (((csharp2cuda_temp_46) == (lane)))
#line 316 "WindowModule.cs"
                    {
                        cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Enter_7e388025be643d0d(q, r, a, b, slot, csharp2cuda_i32_from_bits(new_x), csharp2cuda_i32_from_bits(new_y), csharp2cuda_i32_from_bits(old_x), csharp2cuda_i32_from_bits(old_y));
#line 316 "WindowModule.cs"
                    }
#line 319 "WindowModule.cs"
                    {
#line 319 "WindowModule.cs"
                        int place = lane;
#line 319 "WindowModule.cs"
                        while (true)
#line 319 "WindowModule.cs"
                        {
#line 319 "WindowModule.cs"
                            if (!(((place) < (width))))
#line 319 "WindowModule.cs"
                                break;
                            cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slot_919e1724f589c9b1(q, r, a, b, place, csharp2cuda_i32_from_bits(new_x), csharp2cuda_i32_from_bits(new_y), csharp2cuda_i32_from_bits(old_x), csharp2cuda_i32_from_bits(old_y), pass);
#line 319 "WindowModule.cs"
                            int* csharp2cuda_temp_47 = &(place);
#line 319 "WindowModule.cs"
                            int csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
#line 319 "WindowModule.cs"
                            (*(csharp2cuda_temp_47) = csharp2cuda_i32_add(csharp2cuda_temp_48, lanes));
#line 319 "WindowModule.cs"
                        }
#line 319 "WindowModule.cs"
                    }
#line 322 "WindowModule.cs"
                    {
#line 322 "WindowModule.cs"
                        int index = 0;
#line 322 "WindowModule.cs"
                        while (true)
#line 322 "WindowModule.cs"
                        {
#line 322 "WindowModule.cs"
                            if (!(((index) < (9))))
#line 322 "WindowModule.cs"
                                break;
                            long long* csharp2cuda_temp_50 = &((pass)[index]);
#line 323 "WindowModule.cs"
                            long long csharp2cuda_temp_51 = (pass)[index];
#line 323 "WindowModule.cs"
                            long long csharp2cuda_temp_52 = mathblocks_window_warp_sum(csharp2cuda_temp_51, lanes);
#line 323 "WindowModule.cs"
                            (*(csharp2cuda_temp_50) = csharp2cuda_temp_52);
#line 322 "WindowModule.cs"
                            int* csharp2cuda_temp_49 = &(index);
#line 322 "WindowModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_49));
#line 322 "WindowModule.cs"
                        }
#line 322 "WindowModule.cs"
                    }
#line 324 "WindowModule.cs"
                    if (((lanes) > (1)))
#line 324 "WindowModule.cs"
                    {
                        __syncwarp(4294967295u);
#line 324 "WindowModule.cs"
                    }
#line 326 "WindowModule.cs"
                    if (((lane) == (0)))
#line 326 "WindowModule.cs"
                    {
                        cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slid_91982324f5857267(a, b, slot, new_x, new_y, old_x, old_y, gone_a, gone_b, pass, running);
#line 326 "WindowModule.cs"
                    }
#line 306 "WindowModule.cs"
                }
#line 305 "WindowModule.cs"
                else
#line 305 "WindowModule.cs"
                {
#line 330 "WindowModule.cs"
                    if (window)
                    {
                        {
#line 332 "WindowModule.cs"
                            int index = 0;
#line 332 "WindowModule.cs"
                            while (true)
#line 332 "WindowModule.cs"
                            {
#line 332 "WindowModule.cs"
                                if (!(((index) < (7))))
#line 332 "WindowModule.cs"
                                    break;
                                long long* csharp2cuda_temp_54 = &((running)[index]);
#line 333 "WindowModule.cs"
                                (*(csharp2cuda_temp_54) = 0LL);
#line 332 "WindowModule.cs"
                                int* csharp2cuda_temp_53 = &(index);
#line 332 "WindowModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
#line 332 "WindowModule.cs"
                            }
#line 332 "WindowModule.cs"
                        }
#line 334 "WindowModule.cs"
                        {
#line 334 "WindowModule.cs"
                            int place = lane;
#line 334 "WindowModule.cs"
                            while (true)
#line 334 "WindowModule.cs"
                            {
#line 334 "WindowModule.cs"
                                if (!(((place) < (width))))
#line 334 "WindowModule.cs"
                                    break;
                                {
                                    int csharp2cuda_temp_57 = csharp2cuda_i32_rem(first, width);
#line 336 "WindowModule.cs"
                                    int csharp2cuda_temp_58 = csharp2cuda_i32_rem(csharp2cuda_i32_add(csharp2cuda_i32_sub(place, csharp2cuda_temp_57), width), width);
#line 336 "WindowModule.cs"
                                    int row = csharp2cuda_i32_add(first, csharp2cuda_temp_58);
                                    cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Place_13b3f5afa0862d1c(x, y, row, place, exponent_x, exponent_y, q, r, running);
#line 335 "WindowModule.cs"
                                }
#line 334 "WindowModule.cs"
                                int* csharp2cuda_temp_55 = &(place);
#line 334 "WindowModule.cs"
                                int csharp2cuda_temp_56 = *(csharp2cuda_temp_55);
#line 334 "WindowModule.cs"
                                (*(csharp2cuda_temp_55) = csharp2cuda_i32_add(csharp2cuda_temp_56, lanes));
#line 334 "WindowModule.cs"
                            }
#line 334 "WindowModule.cs"
                        }
#line 339 "WindowModule.cs"
                        if (((lanes) > (1)))
#line 339 "WindowModule.cs"
                        {
                            __syncwarp(4294967295u);
#line 339 "WindowModule.cs"
                        }
#line 341 "WindowModule.cs"
                        {
#line 341 "WindowModule.cs"
                            int index = 3;
#line 341 "WindowModule.cs"
                            while (true)
#line 341 "WindowModule.cs"
                            {
#line 341 "WindowModule.cs"
                                if (!(((index) < (7))))
#line 341 "WindowModule.cs"
                                    break;
                                long long* csharp2cuda_temp_60 = &((running)[index]);
#line 342 "WindowModule.cs"
                                long long csharp2cuda_temp_61 = (running)[index];
#line 342 "WindowModule.cs"
                                long long csharp2cuda_temp_62 = mathblocks_window_warp_sum(csharp2cuda_temp_61, lanes);
#line 342 "WindowModule.cs"
                                (*(csharp2cuda_temp_60) = csharp2cuda_temp_62);
#line 341 "WindowModule.cs"
                                int* csharp2cuda_temp_59 = &(index);
#line 341 "WindowModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_59));
#line 341 "WindowModule.cs"
                            }
#line 341 "WindowModule.cs"
                        }
#line 343 "WindowModule.cs"
                        {
#line 343 "WindowModule.cs"
                            int place = lane;
#line 343 "WindowModule.cs"
                            while (true)
#line 343 "WindowModule.cs"
                            {
#line 343 "WindowModule.cs"
                                if (!(((place) < (width))))
#line 343 "WindowModule.cs"
                                    break;
                                {
                                    unsigned int sum_a = 0u;
                                    unsigned int sum_b = 0u;
                                    unsigned int* csharp2cuda_temp_65 = &(sum_a);
#line 347 "WindowModule.cs"
                                    unsigned int* csharp2cuda_temp_66 = &(sum_b);
#line 347 "WindowModule.cs"
                                    long long products = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distances_719c26dd4bb5f4a3(q, r, place, 0, width, csharp2cuda_temp_65, csharp2cuda_temp_66);
                                    cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Built_3fe3ef490ada8f33(a, b, place, sum_a, sum_b, products, pass);
#line 344 "WindowModule.cs"
                                }
#line 343 "WindowModule.cs"
                                int* csharp2cuda_temp_63 = &(place);
#line 343 "WindowModule.cs"
                                int csharp2cuda_temp_64 = *(csharp2cuda_temp_63);
#line 343 "WindowModule.cs"
                                (*(csharp2cuda_temp_63) = csharp2cuda_i32_add(csharp2cuda_temp_64, lanes));
#line 343 "WindowModule.cs"
                            }
#line 343 "WindowModule.cs"
                        }
#line 350 "WindowModule.cs"
                        {
#line 350 "WindowModule.cs"
                            int index = 0;
#line 350 "WindowModule.cs"
                            while (true)
#line 350 "WindowModule.cs"
                            {
#line 350 "WindowModule.cs"
                                if (!(((index) < (9))))
#line 350 "WindowModule.cs"
                                    break;
                                long long* csharp2cuda_temp_68 = &((pass)[index]);
#line 351 "WindowModule.cs"
                                long long csharp2cuda_temp_69 = (pass)[index];
#line 351 "WindowModule.cs"
                                long long csharp2cuda_temp_70 = mathblocks_window_warp_sum(csharp2cuda_temp_69, lanes);
#line 351 "WindowModule.cs"
                                (*(csharp2cuda_temp_68) = csharp2cuda_temp_70);
#line 350 "WindowModule.cs"
                                int* csharp2cuda_temp_67 = &(index);
#line 350 "WindowModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_67));
#line 350 "WindowModule.cs"
                            }
#line 350 "WindowModule.cs"
                        }
#line 352 "WindowModule.cs"
                        if (((lane) == (0)))
#line 352 "WindowModule.cs"
                        {
                            cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Begun_5a5194c4d892c6fa(pass, running);
#line 352 "WindowModule.cs"
                        }
#line 331 "WindowModule.cs"
                    }
#line 305 "WindowModule.cs"
                }
#line 355 "WindowModule.cs"
                bool* csharp2cuda_temp_71 = &(held);
#line 355 "WindowModule.cs"
                (*(csharp2cuda_temp_71) = window);
                int* csharp2cuda_temp_72 = &(held_x);
#line 356 "WindowModule.cs"
                (*(csharp2cuda_temp_72) = exponent_x);
                int* csharp2cuda_temp_73 = &(held_y);
#line 357 "WindowModule.cs"
                (*(csharp2cuda_temp_73) = exponent_y);
                if (((lane) == (0)))
                {
                    if (window)
                    {
                        cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moments_7d5091d6a1549baa(width, running, pass, totals);
                        {
#line 363 "WindowModule.cs"
                            int field = 0;
#line 363 "WindowModule.cs"
                            while (true)
#line 363 "WindowModule.cs"
                            {
#line 363 "WindowModule.cs"
                                if (!(((field) < (11))))
#line 363 "WindowModule.cs"
                                    break;
                                long long* csharp2cuda_temp_75 = &((batch)[csharp2cuda_i32_add(csharp2cuda_i32_mul(field, lanes), n)]);
#line 364 "WindowModule.cs"
                                long long csharp2cuda_temp_76 = (totals)[field];
#line 364 "WindowModule.cs"
                                (*(csharp2cuda_temp_75) = csharp2cuda_temp_76);
#line 363 "WindowModule.cs"
                                int* csharp2cuda_temp_74 = &(field);
#line 363 "WindowModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_74));
#line 363 "WindowModule.cs"
                            }
#line 363 "WindowModule.cs"
                        }
#line 361 "WindowModule.cs"
                    }
#line 360 "WindowModule.cs"
                    else
#line 367 "WindowModule.cs"
                    {
#line 369 "WindowModule.cs"
                        long long* csharp2cuda_temp_77 = &((batch)[csharp2cuda_i32_add(lanes, n)]);
#line 369 "WindowModule.cs"
                        (*(csharp2cuda_temp_77) = 0LL);
#line 367 "WindowModule.cs"
                    }
#line 359 "WindowModule.cs"
                }
#line 372 "WindowModule.cs"
                int* csharp2cuda_temp_78 = &(n);
#line 372 "WindowModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_78));
                bool csharp2cuda_temp_79;
#line 373 "WindowModule.cs"
                if (((n) < (lanes)))
#line 373 "WindowModule.cs"
                {
#line 373 "WindowModule.cs"
                    csharp2cuda_temp_79 = ((csharp2cuda_i32_add(end, 1)) < (last_row));
#line 373 "WindowModule.cs"
                }
#line 373 "WindowModule.cs"
                else
#line 373 "WindowModule.cs"
                {
#line 373 "WindowModule.cs"
                    csharp2cuda_temp_79 = false;
#line 373 "WindowModule.cs"
                }
#line 373 "WindowModule.cs"
                if (csharp2cuda_temp_79)
#line 373 "WindowModule.cs"
                {
                    goto csharp2cuda_for_continue_11;
#line 373 "WindowModule.cs"
                }
#line 376 "WindowModule.cs"
                if (((lanes) > (1)))
#line 376 "WindowModule.cs"
                {
                    __syncwarp(4294967295u);
#line 376 "WindowModule.cs"
                }
#line 378 "WindowModule.cs"
                if (((lane) < (n)))
                {
                    int row = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_sub(end, n), 1), lane);
                    bool row_valid = false;
                    float value = 0.0f;
                    long long csharp2cuda_temp_80 = (batch)[csharp2cuda_i32_add(lanes, lane)];
#line 383 "WindowModule.cs"
                    if (((csharp2cuda_temp_80) != (0LL)))
                    {
                        {
#line 385 "WindowModule.cs"
                            int field = 0;
#line 385 "WindowModule.cs"
                            while (true)
#line 385 "WindowModule.cs"
                            {
#line 385 "WindowModule.cs"
                                if (!(((field) < (11))))
#line 385 "WindowModule.cs"
                                    break;
                                long long* csharp2cuda_temp_82 = &((totals)[field]);
#line 386 "WindowModule.cs"
                                long long csharp2cuda_temp_83 = (batch)[csharp2cuda_i32_add(csharp2cuda_i32_mul(field, lanes), lane)];
#line 386 "WindowModule.cs"
                                (*(csharp2cuda_temp_82) = csharp2cuda_temp_83);
#line 385 "WindowModule.cs"
                                int* csharp2cuda_temp_81 = &(field);
#line 385 "WindowModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_81));
#line 385 "WindowModule.cs"
                            }
#line 385 "WindowModule.cs"
                        }
#line 387 "WindowModule.cs"
                        float* csharp2cuda_temp_84 = &(value);
#line 387 "WindowModule.cs"
                        float csharp2cuda_temp_85 = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Correlation_f417a74ee02ec46f(totals, width);
#line 387 "WindowModule.cs"
                        (*(csharp2cuda_temp_84) = csharp2cuda_temp_85);
                        bool* csharp2cuda_temp_86 = &(row_valid);
#line 388 "WindowModule.cs"
                        (*(csharp2cuda_temp_86) = isfinite(value));
#line 384 "WindowModule.cs"
                    }
#line 390 "WindowModule.cs"
                    if (sibling)
#line 390 "WindowModule.cs"
                    {
                        int* csharp2cuda_temp_87 = &((boolean_result)[row]);
#line 391 "WindowModule.cs"
                        (*(csharp2cuda_temp_87) = row_valid);
#line 390 "WindowModule.cs"
                    }
#line 390 "WindowModule.cs"
                    else
#line 390 "WindowModule.cs"
                    {
#line 393 "WindowModule.cs"
                        float* csharp2cuda_temp_88 = &((result)[row]);
#line 393 "WindowModule.cs"
                        float csharp2cuda_temp_89;
#line 393 "WindowModule.cs"
                        if (row_valid)
#line 393 "WindowModule.cs"
                        {
#line 393 "WindowModule.cs"
                            csharp2cuda_temp_89 = value;
#line 393 "WindowModule.cs"
                        }
#line 393 "WindowModule.cs"
                        else
#line 393 "WindowModule.cs"
                        {
#line 393 "WindowModule.cs"
                            csharp2cuda_temp_89 = fill;
#line 393 "WindowModule.cs"
                        }
#line 393 "WindowModule.cs"
                        (*(csharp2cuda_temp_88) = csharp2cuda_temp_89);
#line 390 "WindowModule.cs"
                    }
#line 379 "WindowModule.cs"
                }
#line 396 "WindowModule.cs"
                if (((lanes) > (1)))
#line 396 "WindowModule.cs"
                {
                    __syncwarp(4294967295u);
#line 396 "WindowModule.cs"
                }
#line 398 "WindowModule.cs"
                int* csharp2cuda_temp_90 = &(n);
#line 398 "WindowModule.cs"
                (*(csharp2cuda_temp_90) = 0);
#line 267 "WindowModule.cs"
            }
#line 266 "WindowModule.cs"
            csharp2cuda_for_continue_11:
#line 266 "WindowModule.cs"
            int* csharp2cuda_temp_5 = &(end);
#line 266 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 266 "WindowModule.cs"
        }
#line 266 "WindowModule.cs"
    }
#line 249 "WindowModule.cs"
}

#line 1004 "WindowModule.cs"
__device__ void mathblocks_window_group_ranks(
    const float* group,
    int size,
    unsigned char* pool,
    int* rank,
    float* sorted,
    int lane,
    int lanes)
#line 1013 "WindowModule.cs"
{
    int chunk = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(size, lanes), 1), lanes);
    int rounds = 0;
    {
#line 1016 "WindowModule.cs"
        long long run = ((long long)(chunk));
#line 1016 "WindowModule.cs"
        while (true)
#line 1016 "WindowModule.cs"
        {
#line 1016 "WindowModule.cs"
            if (!(((run) < (((long long)(size))))))
#line 1016 "WindowModule.cs"
                break;
            int* csharp2cuda_temp_2 = &(rounds);
#line 1017 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 1016 "WindowModule.cs"
            long long* csharp2cuda_temp_0 = &(run);
#line 1016 "WindowModule.cs"
            long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 1016 "WindowModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i64_mul(csharp2cuda_temp_1, ((long long)(2))));
#line 1016 "WindowModule.cs"
        }
#line 1016 "WindowModule.cs"
    }
#line 1019 "WindowModule.cs"
    unsigned long long* first_array = ((unsigned long long*)(pool));
    unsigned long long* second_array = csharp2cuda_pointer_add(first_array, size);
    int csharp2cuda_temp_3 = csharp2cuda_i32_rem(rounds, 2);
#line 1021 "WindowModule.cs"
    unsigned long long* csharp2cuda_temp_4;
#line 1021 "WindowModule.cs"
    if (((csharp2cuda_temp_3) == (0)))
#line 1021 "WindowModule.cs"
    {
#line 1021 "WindowModule.cs"
        csharp2cuda_temp_4 = second_array;
#line 1021 "WindowModule.cs"
    }
#line 1021 "WindowModule.cs"
    else
#line 1021 "WindowModule.cs"
    {
#line 1021 "WindowModule.cs"
        csharp2cuda_temp_4 = first_array;
#line 1021 "WindowModule.cs"
    }
#line 1021 "WindowModule.cs"
    unsigned long long* from = csharp2cuda_temp_4;
    int csharp2cuda_temp_5 = csharp2cuda_i32_rem(rounds, 2);
#line 1022 "WindowModule.cs"
    unsigned long long* csharp2cuda_temp_6;
#line 1022 "WindowModule.cs"
    if (((csharp2cuda_temp_5) == (0)))
#line 1022 "WindowModule.cs"
    {
#line 1022 "WindowModule.cs"
        csharp2cuda_temp_6 = first_array;
#line 1022 "WindowModule.cs"
    }
#line 1022 "WindowModule.cs"
    else
#line 1022 "WindowModule.cs"
    {
#line 1022 "WindowModule.cs"
        csharp2cuda_temp_6 = second_array;
#line 1022 "WindowModule.cs"
    }
#line 1022 "WindowModule.cs"
    unsigned long long* to = csharp2cuda_temp_6;
    long long begin_long = csharp2cuda_i64_mul(((long long)(lane)), ((long long)(chunk)));
    int csharp2cuda_temp_7;
#line 1024 "WindowModule.cs"
    if (((begin_long) < (((long long)(size)))))
#line 1024 "WindowModule.cs"
    {
#line 1024 "WindowModule.cs"
        csharp2cuda_temp_7 = csharp2cuda_i32_from_bits(begin_long);
#line 1024 "WindowModule.cs"
    }
#line 1024 "WindowModule.cs"
    else
#line 1024 "WindowModule.cs"
    {
#line 1024 "WindowModule.cs"
        csharp2cuda_temp_7 = size;
#line 1024 "WindowModule.cs"
    }
#line 1024 "WindowModule.cs"
    int begin = csharp2cuda_temp_7;
    int csharp2cuda_temp_8;
#line 1025 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(size, begin)) < (chunk)))
#line 1025 "WindowModule.cs"
    {
#line 1025 "WindowModule.cs"
        csharp2cuda_temp_8 = size;
#line 1025 "WindowModule.cs"
    }
#line 1025 "WindowModule.cs"
    else
#line 1025 "WindowModule.cs"
    {
#line 1025 "WindowModule.cs"
        csharp2cuda_temp_8 = csharp2cuda_i32_add(begin, chunk);
#line 1025 "WindowModule.cs"
    }
#line 1025 "WindowModule.cs"
    int stop = csharp2cuda_temp_8;
    unsigned long long csharp2cuda_temp_9_storage[18] = {};
#line 1026 "WindowModule.cs"
    unsigned long long* local_keys = csharp2cuda_temp_9_storage;
    int local_count = csharp2cuda_i32_sub(stop, begin);
    if (((local_count) <= (18)))
    {
        {
#line 1030 "WindowModule.cs"
            int index = 0;
#line 1030 "WindowModule.cs"
            while (true)
#line 1030 "WindowModule.cs"
            {
#line 1030 "WindowModule.cs"
                if (!(((index) < (local_count))))
#line 1030 "WindowModule.cs"
                    break;
                {
                    float csharp2cuda_temp_11 = (group)[csharp2cuda_i32_add(begin, index)];
#line 1032 "WindowModule.cs"
                    unsigned long long key = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(csharp2cuda_temp_11, csharp2cuda_i32_add(begin, index));
                    int insert = index;
                    while (true)
#line 1034 "WindowModule.cs"
                    {
#line 1034 "WindowModule.cs"
                        bool csharp2cuda_temp_12;
#line 1034 "WindowModule.cs"
                        if (((insert) > (0)))
#line 1034 "WindowModule.cs"
                        {
#line 1034 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_13 = (local_keys)[csharp2cuda_i32_sub(insert, 1)];
#line 1034 "WindowModule.cs"
                            csharp2cuda_temp_12 = ((csharp2cuda_temp_13) > (key));
#line 1034 "WindowModule.cs"
                        }
#line 1034 "WindowModule.cs"
                        else
#line 1034 "WindowModule.cs"
                        {
#line 1034 "WindowModule.cs"
                            csharp2cuda_temp_12 = false;
#line 1034 "WindowModule.cs"
                        }
#line 1034 "WindowModule.cs"
                        if (!(csharp2cuda_temp_12))
#line 1034 "WindowModule.cs"
                            break;
                        {
                            unsigned long long* csharp2cuda_temp_14 = &((local_keys)[insert]);
#line 1036 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_15 = (local_keys)[csharp2cuda_i32_sub(insert, 1)];
#line 1036 "WindowModule.cs"
                            (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
                            int* csharp2cuda_temp_16 = &(insert);
#line 1037 "WindowModule.cs"
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_16));
#line 1035 "WindowModule.cs"
                        }
#line 1034 "WindowModule.cs"
                    }
#line 1039 "WindowModule.cs"
                    unsigned long long* csharp2cuda_temp_17 = &((local_keys)[insert]);
#line 1039 "WindowModule.cs"
                    (*(csharp2cuda_temp_17) = key);
#line 1031 "WindowModule.cs"
                }
#line 1030 "WindowModule.cs"
                int* csharp2cuda_temp_10 = &(index);
#line 1030 "WindowModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
#line 1030 "WindowModule.cs"
            }
#line 1030 "WindowModule.cs"
        }
#line 1041 "WindowModule.cs"
        {
#line 1041 "WindowModule.cs"
            int index = 0;
#line 1041 "WindowModule.cs"
            while (true)
#line 1041 "WindowModule.cs"
            {
#line 1041 "WindowModule.cs"
                if (!(((index) < (local_count))))
#line 1041 "WindowModule.cs"
                    break;
                unsigned long long* csharp2cuda_temp_19 = &((from)[csharp2cuda_i32_add(begin, index)]);
#line 1042 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_20 = (local_keys)[index];
#line 1042 "WindowModule.cs"
                (*(csharp2cuda_temp_19) = csharp2cuda_temp_20);
#line 1041 "WindowModule.cs"
                int* csharp2cuda_temp_18 = &(index);
#line 1041 "WindowModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 1041 "WindowModule.cs"
            }
#line 1041 "WindowModule.cs"
        }
#line 1029 "WindowModule.cs"
    }
#line 1028 "WindowModule.cs"
    else
#line 1045 "WindowModule.cs"
    {
        {
#line 1046 "WindowModule.cs"
            int position = begin;
#line 1046 "WindowModule.cs"
            while (true)
#line 1046 "WindowModule.cs"
            {
#line 1046 "WindowModule.cs"
                if (!(((position) < (stop))))
#line 1046 "WindowModule.cs"
                    break;
                unsigned long long* csharp2cuda_temp_22 = &((from)[position]);
#line 1047 "WindowModule.cs"
                float csharp2cuda_temp_23 = (group)[position];
#line 1047 "WindowModule.cs"
                (*(csharp2cuda_temp_22) = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(csharp2cuda_temp_23, position));
#line 1046 "WindowModule.cs"
                int* csharp2cuda_temp_21 = &(position);
#line 1046 "WindowModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 1046 "WindowModule.cs"
            }
#line 1046 "WindowModule.cs"
        }
#line 1048 "WindowModule.cs"
        mathblocks_window_key_sort(csharp2cuda_pointer_add(from, begin), local_count);
#line 1045 "WindowModule.cs"
    }
#line 1050 "WindowModule.cs"
    __syncthreads();
    {
#line 1051 "WindowModule.cs"
        long long run = ((long long)(chunk));
#line 1051 "WindowModule.cs"
        while (true)
#line 1051 "WindowModule.cs"
        {
#line 1051 "WindowModule.cs"
            if (!(((run) < (((long long)(size))))))
#line 1051 "WindowModule.cs"
                break;
            {
                if (((begin) < (stop)))
                {
                    long long csharp2cuda_temp_26 = csharp2cuda_i64_div(((long long)(begin)), csharp2cuda_i64_mul(((long long)(2)), run));
#line 1055 "WindowModule.cs"
                    long long pair = csharp2cuda_i64_mul(csharp2cuda_temp_26, csharp2cuda_i64_mul(((long long)(2)), run));
                    long long csharp2cuda_temp_27;
#line 1056 "WindowModule.cs"
                    if (((csharp2cuda_i64_add(pair, run)) < (((long long)(size)))))
#line 1056 "WindowModule.cs"
                    {
#line 1056 "WindowModule.cs"
                        csharp2cuda_temp_27 = csharp2cuda_i64_add(pair, run);
#line 1056 "WindowModule.cs"
                    }
#line 1056 "WindowModule.cs"
                    else
#line 1056 "WindowModule.cs"
                    {
#line 1056 "WindowModule.cs"
                        csharp2cuda_temp_27 = ((long long)(size));
#line 1056 "WindowModule.cs"
                    }
#line 1056 "WindowModule.cs"
                    long long middle = csharp2cuda_temp_27;
                    long long csharp2cuda_temp_28;
#line 1057 "WindowModule.cs"
                    if (((csharp2cuda_i64_add(pair, csharp2cuda_i64_mul(((long long)(2)), run))) < (((long long)(size)))))
#line 1057 "WindowModule.cs"
                    {
#line 1057 "WindowModule.cs"
                        csharp2cuda_temp_28 = csharp2cuda_i64_add(pair, csharp2cuda_i64_mul(((long long)(2)), run));
#line 1057 "WindowModule.cs"
                    }
#line 1057 "WindowModule.cs"
                    else
#line 1057 "WindowModule.cs"
                    {
#line 1057 "WindowModule.cs"
                        csharp2cuda_temp_28 = ((long long)(size));
#line 1057 "WindowModule.cs"
                    }
#line 1057 "WindowModule.cs"
                    long long pair_end = csharp2cuda_temp_28;
                    unsigned long long* a = csharp2cuda_pointer_add(from, csharp2cuda_i32_from_bits(pair));
                    unsigned long long* b = csharp2cuda_pointer_add(from, csharp2cuda_i32_from_bits(middle));
                    int a_count = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(middle, pair));
                    int b_count = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(pair_end, middle));
                    int diagonal = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(((long long)(begin)), pair));
                    int csharp2cuda_temp_29;
#line 1063 "WindowModule.cs"
                    if (((diagonal) > (b_count)))
#line 1063 "WindowModule.cs"
                    {
#line 1063 "WindowModule.cs"
                        csharp2cuda_temp_29 = csharp2cuda_i32_sub(diagonal, b_count);
#line 1063 "WindowModule.cs"
                    }
#line 1063 "WindowModule.cs"
                    else
#line 1063 "WindowModule.cs"
                    {
#line 1063 "WindowModule.cs"
                        csharp2cuda_temp_29 = 0;
#line 1063 "WindowModule.cs"
                    }
#line 1063 "WindowModule.cs"
                    int low = csharp2cuda_temp_29;
                    int csharp2cuda_temp_30;
#line 1064 "WindowModule.cs"
                    if (((diagonal) < (a_count)))
#line 1064 "WindowModule.cs"
                    {
#line 1064 "WindowModule.cs"
                        csharp2cuda_temp_30 = diagonal;
#line 1064 "WindowModule.cs"
                    }
#line 1064 "WindowModule.cs"
                    else
#line 1064 "WindowModule.cs"
                    {
#line 1064 "WindowModule.cs"
                        csharp2cuda_temp_30 = a_count;
#line 1064 "WindowModule.cs"
                    }
#line 1064 "WindowModule.cs"
                    int high = csharp2cuda_temp_30;
                    while (true)
#line 1065 "WindowModule.cs"
                    {
#line 1065 "WindowModule.cs"
                        if (!(((low) < (high))))
#line 1065 "WindowModule.cs"
                            break;
                        {
                            int csharp2cuda_temp_31 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 1067 "WindowModule.cs"
                            int probe = csharp2cuda_i32_add(low, csharp2cuda_temp_31);
                            unsigned long long csharp2cuda_temp_32 = (a)[probe];
#line 1068 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_33 = (b)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(diagonal, 1), probe)];
#line 1068 "WindowModule.cs"
                            if (((csharp2cuda_temp_32) < (csharp2cuda_temp_33)))
#line 1068 "WindowModule.cs"
                            {
                                int* csharp2cuda_temp_34 = &(low);
#line 1069 "WindowModule.cs"
                                (*(csharp2cuda_temp_34) = csharp2cuda_i32_add(probe, 1));
#line 1068 "WindowModule.cs"
                            }
#line 1068 "WindowModule.cs"
                            else
#line 1068 "WindowModule.cs"
                            {
#line 1071 "WindowModule.cs"
                                int* csharp2cuda_temp_35 = &(high);
#line 1071 "WindowModule.cs"
                                (*(csharp2cuda_temp_35) = probe);
#line 1068 "WindowModule.cs"
                            }
#line 1066 "WindowModule.cs"
                        }
#line 1065 "WindowModule.cs"
                    }
#line 1073 "WindowModule.cs"
                    int i = low;
                    int j = csharp2cuda_i32_sub(diagonal, low);
                    {
#line 1075 "WindowModule.cs"
                        int index = begin;
#line 1075 "WindowModule.cs"
                        while (true)
#line 1075 "WindowModule.cs"
                        {
#line 1075 "WindowModule.cs"
                            if (!(((index) < (stop))))
#line 1075 "WindowModule.cs"
                                break;
                            {
                                bool csharp2cuda_temp_37;
#line 1077 "WindowModule.cs"
                                if (!(((j) >= (b_count))))
#line 1077 "WindowModule.cs"
                                {
#line 1077 "WindowModule.cs"
                                    bool csharp2cuda_temp_38;
#line 1077 "WindowModule.cs"
                                    if (((i) < (a_count)))
#line 1077 "WindowModule.cs"
                                    {
#line 1077 "WindowModule.cs"
                                        unsigned long long csharp2cuda_temp_39 = (a)[i];
#line 1077 "WindowModule.cs"
                                        unsigned long long csharp2cuda_temp_40 = (b)[j];
#line 1077 "WindowModule.cs"
                                        csharp2cuda_temp_38 = ((csharp2cuda_temp_39) < (csharp2cuda_temp_40));
#line 1077 "WindowModule.cs"
                                    }
#line 1077 "WindowModule.cs"
                                    else
#line 1077 "WindowModule.cs"
                                    {
#line 1077 "WindowModule.cs"
                                        csharp2cuda_temp_38 = false;
#line 1077 "WindowModule.cs"
                                    }
#line 1077 "WindowModule.cs"
                                    csharp2cuda_temp_37 = csharp2cuda_temp_38;
#line 1077 "WindowModule.cs"
                                }
#line 1077 "WindowModule.cs"
                                else
#line 1077 "WindowModule.cs"
                                {
#line 1077 "WindowModule.cs"
                                    csharp2cuda_temp_37 = true;
#line 1077 "WindowModule.cs"
                                }
#line 1077 "WindowModule.cs"
                                if (csharp2cuda_temp_37)
#line 1077 "WindowModule.cs"
                                {
                                    unsigned long long* csharp2cuda_temp_41 = &((to)[index]);
#line 1078 "WindowModule.cs"
                                    int* csharp2cuda_temp_42 = &(i);
#line 1078 "WindowModule.cs"
                                    int csharp2cuda_temp_43 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_42));
#line 1078 "WindowModule.cs"
                                    unsigned long long csharp2cuda_temp_44 = (a)[csharp2cuda_temp_43];
#line 1078 "WindowModule.cs"
                                    (*(csharp2cuda_temp_41) = csharp2cuda_temp_44);
#line 1077 "WindowModule.cs"
                                }
#line 1077 "WindowModule.cs"
                                else
#line 1077 "WindowModule.cs"
                                {
#line 1080 "WindowModule.cs"
                                    unsigned long long* csharp2cuda_temp_45 = &((to)[index]);
#line 1080 "WindowModule.cs"
                                    int* csharp2cuda_temp_46 = &(j);
#line 1080 "WindowModule.cs"
                                    int csharp2cuda_temp_47 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_46));
#line 1080 "WindowModule.cs"
                                    unsigned long long csharp2cuda_temp_48 = (b)[csharp2cuda_temp_47];
#line 1080 "WindowModule.cs"
                                    (*(csharp2cuda_temp_45) = csharp2cuda_temp_48);
#line 1077 "WindowModule.cs"
                                }
#line 1076 "WindowModule.cs"
                            }
#line 1075 "WindowModule.cs"
                            int* csharp2cuda_temp_36 = &(index);
#line 1075 "WindowModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_36));
#line 1075 "WindowModule.cs"
                        }
#line 1075 "WindowModule.cs"
                    }
#line 1054 "WindowModule.cs"
                }
#line 1083 "WindowModule.cs"
                __syncthreads();
                unsigned long long* swap = from;
                unsigned long long** csharp2cuda_temp_49 = &(from);
#line 1085 "WindowModule.cs"
                (*(csharp2cuda_temp_49) = to);
                unsigned long long** csharp2cuda_temp_50 = &(to);
#line 1086 "WindowModule.cs"
                (*(csharp2cuda_temp_50) = swap);
#line 1052 "WindowModule.cs"
            }
#line 1051 "WindowModule.cs"
            long long* csharp2cuda_temp_24 = &(run);
#line 1051 "WindowModule.cs"
            long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 1051 "WindowModule.cs"
            (*(csharp2cuda_temp_24) = csharp2cuda_i64_mul(csharp2cuda_temp_25, ((long long)(2))));
#line 1051 "WindowModule.cs"
        }
#line 1051 "WindowModule.cs"
    }
#line 1088 "WindowModule.cs"
    {
#line 1088 "WindowModule.cs"
        int index = begin;
#line 1088 "WindowModule.cs"
        while (true)
#line 1088 "WindowModule.cs"
        {
#line 1088 "WindowModule.cs"
            if (!(((index) < (stop))))
#line 1088 "WindowModule.cs"
                break;
            {
                unsigned long long csharp2cuda_temp_52 = (from)[index];
#line 1090 "WindowModule.cs"
                int position = csharp2cuda_i32_from_bits(((unsigned int)(csharp2cuda_temp_52)));
                int* csharp2cuda_temp_53 = &((rank)[position]);
#line 1091 "WindowModule.cs"
                (*(csharp2cuda_temp_53) = index);
                float* csharp2cuda_temp_54 = &((sorted)[index]);
#line 1092 "WindowModule.cs"
                float csharp2cuda_temp_55 = (group)[position];
#line 1092 "WindowModule.cs"
                (*(csharp2cuda_temp_54) = csharp2cuda_temp_55);
#line 1089 "WindowModule.cs"
            }
#line 1088 "WindowModule.cs"
            int* csharp2cuda_temp_51 = &(index);
#line 1088 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_51));
#line 1088 "WindowModule.cs"
        }
#line 1088 "WindowModule.cs"
    }
#line 1094 "WindowModule.cs"
    __syncthreads();
#line 1013 "WindowModule.cs"
}

#line 1317 "WindowModule.cs"
__device__ bool mathblocks_window_has_terms(int source)
#line 1319 "WindowModule.cs"
{
    bool csharp2cuda_temp_0;
#line 1320 "WindowModule.cs"
    if (!(((source) == (16))))
#line 1320 "WindowModule.cs"
    {
#line 1320 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (28));
#line 1320 "WindowModule.cs"
    }
#line 1320 "WindowModule.cs"
    else
#line 1320 "WindowModule.cs"
    {
#line 1320 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
#line 1320 "WindowModule.cs"
    }
#line 1320 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 1320 "WindowModule.cs"
    if (!(csharp2cuda_temp_0))
#line 1320 "WindowModule.cs"
    {
#line 1320 "WindowModule.cs"
        bool csharp2cuda_temp_2;
#line 1320 "WindowModule.cs"
        if (((source) >= (35)))
#line 1320 "WindowModule.cs"
        {
#line 1320 "WindowModule.cs"
            csharp2cuda_temp_2 = ((source) <= (39));
#line 1320 "WindowModule.cs"
        }
#line 1320 "WindowModule.cs"
        else
#line 1320 "WindowModule.cs"
        {
#line 1320 "WindowModule.cs"
            csharp2cuda_temp_2 = false;
#line 1320 "WindowModule.cs"
        }
#line 1320 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_temp_2;
#line 1320 "WindowModule.cs"
    }
#line 1320 "WindowModule.cs"
    else
#line 1320 "WindowModule.cs"
    {
#line 1320 "WindowModule.cs"
        csharp2cuda_temp_1 = true;
#line 1320 "WindowModule.cs"
    }
#line 1320 "WindowModule.cs"
    bool csharp2cuda_temp_3;
#line 1320 "WindowModule.cs"
    if (!(csharp2cuda_temp_1))
#line 1320 "WindowModule.cs"
    {
#line 1320 "WindowModule.cs"
        csharp2cuda_temp_3 = ((source) == (44));
#line 1320 "WindowModule.cs"
    }
#line 1320 "WindowModule.cs"
    else
#line 1320 "WindowModule.cs"
    {
#line 1320 "WindowModule.cs"
        csharp2cuda_temp_3 = true;
#line 1320 "WindowModule.cs"
    }
#line 1320 "WindowModule.cs"
    return csharp2cuda_temp_3;
#line 1319 "WindowModule.cs"
}

#line 597 "WindowModule.cs"
__device__ bool mathblocks_window_includes(const int* present, int row)
#line 599 "WindowModule.cs"
{
    bool csharp2cuda_temp_0;
#line 600 "WindowModule.cs"
    if (!(((((void*)(present))) == (((void*)(nullptr))))))
#line 600 "WindowModule.cs"
    {
#line 600 "WindowModule.cs"
        int csharp2cuda_temp_1 = (present)[row];
#line 600 "WindowModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) != (0));
#line 600 "WindowModule.cs"
    }
#line 600 "WindowModule.cs"
    else
#line 600 "WindowModule.cs"
    {
#line 600 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
#line 600 "WindowModule.cs"
    }
#line 600 "WindowModule.cs"
    return csharp2cuda_temp_0;
#line 599 "WindowModule.cs"
}

#line 959 "WindowModule.cs"
__device__ bool mathblocks_window_is_order(int source)
#line 961 "WindowModule.cs"
{
    bool csharp2cuda_temp_0;
#line 962 "WindowModule.cs"
    if (!(((source) == (3))))
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (8));
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    else
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 962 "WindowModule.cs"
    if (!(csharp2cuda_temp_0))
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_1 = ((source) == (15));
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    else
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_1 = true;
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 962 "WindowModule.cs"
    if (!(csharp2cuda_temp_1))
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_2 = ((source) == (47));
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    else
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_2 = true;
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    bool csharp2cuda_temp_3;
#line 962 "WindowModule.cs"
    if (!(csharp2cuda_temp_2))
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_3 = ((source) == (48));
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    else
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_3 = true;
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    bool csharp2cuda_temp_4;
#line 962 "WindowModule.cs"
    if (!(csharp2cuda_temp_3))
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_4 = ((source) == (51));
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    else
#line 962 "WindowModule.cs"
    {
#line 962 "WindowModule.cs"
        csharp2cuda_temp_4 = true;
#line 962 "WindowModule.cs"
    }
#line 962 "WindowModule.cs"
    return csharp2cuda_temp_4;
#line 961 "WindowModule.cs"
}

#line 966 "WindowModule.cs"
__device__ void mathblocks_window_key_sort(unsigned long long* keys, int count)
#line 968 "WindowModule.cs"
{
    int start = csharp2cuda_i32_div(count, 2);
    int end = count;
    while (true)
#line 971 "WindowModule.cs"
    {
#line 971 "WindowModule.cs"
        if (!(((end) > (1))))
#line 971 "WindowModule.cs"
            break;
        {
            unsigned long long moved = 0ull;
            if (((start) > (0)))
            {
                int* csharp2cuda_temp_0 = &(start);
#line 976 "WindowModule.cs"
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_0));
                unsigned long long* csharp2cuda_temp_1 = &(moved);
#line 977 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_2 = (keys)[start];
#line 977 "WindowModule.cs"
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 975 "WindowModule.cs"
            }
#line 974 "WindowModule.cs"
            else
#line 980 "WindowModule.cs"
            {
                int* csharp2cuda_temp_3 = &(end);
#line 981 "WindowModule.cs"
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_3));
                unsigned long long* csharp2cuda_temp_4 = &(moved);
#line 982 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_5 = (keys)[end];
#line 982 "WindowModule.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
                unsigned long long* csharp2cuda_temp_6 = &((keys)[end]);
#line 983 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_7 = (keys)[0];
#line 983 "WindowModule.cs"
                (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 980 "WindowModule.cs"
            }
#line 985 "WindowModule.cs"
            int root = start;
            int child = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1);
            while (true)
#line 987 "WindowModule.cs"
            {
#line 987 "WindowModule.cs"
                if (!(((child) < (end))))
#line 987 "WindowModule.cs"
                    break;
                {
                    bool csharp2cuda_temp_8;
#line 989 "WindowModule.cs"
                    if (((csharp2cuda_i32_add(child, 1)) < (end)))
#line 989 "WindowModule.cs"
                    {
#line 989 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_9 = (keys)[csharp2cuda_i32_add(child, 1)];
#line 989 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_10 = (keys)[child];
#line 989 "WindowModule.cs"
                        csharp2cuda_temp_8 = ((csharp2cuda_temp_9) > (csharp2cuda_temp_10));
#line 989 "WindowModule.cs"
                    }
#line 989 "WindowModule.cs"
                    else
#line 989 "WindowModule.cs"
                    {
#line 989 "WindowModule.cs"
                        csharp2cuda_temp_8 = false;
#line 989 "WindowModule.cs"
                    }
#line 989 "WindowModule.cs"
                    if (csharp2cuda_temp_8)
#line 989 "WindowModule.cs"
                    {
                        int* csharp2cuda_temp_11 = &(child);
#line 990 "WindowModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 989 "WindowModule.cs"
                    }
#line 991 "WindowModule.cs"
                    unsigned long long csharp2cuda_temp_12 = (keys)[child];
#line 991 "WindowModule.cs"
                    if (((csharp2cuda_temp_12) <= (moved)))
#line 991 "WindowModule.cs"
                    {
                        break;
#line 991 "WindowModule.cs"
                    }
#line 993 "WindowModule.cs"
                    unsigned long long* csharp2cuda_temp_13 = &((keys)[root]);
#line 993 "WindowModule.cs"
                    unsigned long long csharp2cuda_temp_14 = (keys)[child];
#line 993 "WindowModule.cs"
                    (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                    int* csharp2cuda_temp_15 = &(root);
#line 994 "WindowModule.cs"
                    (*(csharp2cuda_temp_15) = child);
                    int* csharp2cuda_temp_16 = &(child);
#line 995 "WindowModule.cs"
                    (*(csharp2cuda_temp_16) = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1));
#line 988 "WindowModule.cs"
                }
#line 987 "WindowModule.cs"
            }
#line 997 "WindowModule.cs"
            unsigned long long* csharp2cuda_temp_17 = &((keys)[root]);
#line 997 "WindowModule.cs"
            (*(csharp2cuda_temp_17) = moved);
#line 972 "WindowModule.cs"
        }
#line 971 "WindowModule.cs"
    }
#line 968 "WindowModule.cs"
}

#line 1102 "WindowModule.cs"
__device__ void mathblocks_window_order_rows(
    int source,
    const float* x,
    int count,
    int width,
    float probability,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    unsigned char* pool,
    int lane,
    int lanes,
    int block,
    int blocks,
    bool rolling,
    int* present,
    int missing,
    MathBlockSlot* output)
#line 1122 "WindowModule.cs"
{
    int csharp2cuda_temp_0;
#line 1123 "WindowModule.cs"
    if (((source) == (3)))
#line 1123 "WindowModule.cs"
    {
#line 1123 "WindowModule.cs"
        csharp2cuda_temp_0 = 1;
#line 1123 "WindowModule.cs"
    }
#line 1123 "WindowModule.cs"
    else
#line 1123 "WindowModule.cs"
    {
#line 1123 "WindowModule.cs"
        int csharp2cuda_temp_1;
#line 1123 "WindowModule.cs"
        if (((source) == (8)))
#line 1123 "WindowModule.cs"
        {
#line 1123 "WindowModule.cs"
            csharp2cuda_temp_1 = 2;
#line 1123 "WindowModule.cs"
        }
#line 1123 "WindowModule.cs"
        else
#line 1123 "WindowModule.cs"
        {
#line 1123 "WindowModule.cs"
            int csharp2cuda_temp_2;
#line 1123 "WindowModule.cs"
            if (((source) == (15)))
#line 1123 "WindowModule.cs"
            {
#line 1123 "WindowModule.cs"
                csharp2cuda_temp_2 = 3;
#line 1123 "WindowModule.cs"
            }
#line 1123 "WindowModule.cs"
            else
#line 1123 "WindowModule.cs"
            {
#line 1123 "WindowModule.cs"
                int csharp2cuda_temp_3;
#line 1123 "WindowModule.cs"
                if (((source) == (51)))
#line 1123 "WindowModule.cs"
                {
#line 1123 "WindowModule.cs"
                    csharp2cuda_temp_3 = 4;
#line 1123 "WindowModule.cs"
                }
#line 1123 "WindowModule.cs"
                else
#line 1123 "WindowModule.cs"
                {
#line 1123 "WindowModule.cs"
                    csharp2cuda_temp_3 = 0;
#line 1123 "WindowModule.cs"
                }
#line 1123 "WindowModule.cs"
                csharp2cuda_temp_2 = csharp2cuda_temp_3;
#line 1123 "WindowModule.cs"
            }
#line 1123 "WindowModule.cs"
            csharp2cuda_temp_1 = csharp2cuda_temp_2;
#line 1123 "WindowModule.cs"
        }
#line 1123 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 1123 "WindowModule.cs"
    }
#line 1123 "WindowModule.cs"
    int kind = csharp2cuda_temp_0;
    bool csharp2cuda_temp_4;
#line 1124 "WindowModule.cs"
    if (!(((source) == (3))))
#line 1124 "WindowModule.cs"
    {
#line 1124 "WindowModule.cs"
        csharp2cuda_temp_4 = ((source) == (8));
#line 1124 "WindowModule.cs"
    }
#line 1124 "WindowModule.cs"
    else
#line 1124 "WindowModule.cs"
    {
#line 1124 "WindowModule.cs"
        csharp2cuda_temp_4 = true;
#line 1124 "WindowModule.cs"
    }
#line 1124 "WindowModule.cs"
    bool csharp2cuda_temp_5;
#line 1124 "WindowModule.cs"
    if (!(csharp2cuda_temp_4))
#line 1124 "WindowModule.cs"
    {
#line 1124 "WindowModule.cs"
        csharp2cuda_temp_5 = ((source) == (15));
#line 1124 "WindowModule.cs"
    }
#line 1124 "WindowModule.cs"
    else
#line 1124 "WindowModule.cs"
    {
#line 1124 "WindowModule.cs"
        csharp2cuda_temp_5 = true;
#line 1124 "WindowModule.cs"
    }
#line 1124 "WindowModule.cs"
    bool csharp2cuda_temp_6;
#line 1124 "WindowModule.cs"
    if (!(csharp2cuda_temp_5))
#line 1124 "WindowModule.cs"
    {
#line 1124 "WindowModule.cs"
        csharp2cuda_temp_6 = ((source) == (51));
#line 1124 "WindowModule.cs"
    }
#line 1124 "WindowModule.cs"
    else
#line 1124 "WindowModule.cs"
    {
#line 1124 "WindowModule.cs"
        csharp2cuda_temp_6 = true;
#line 1124 "WindowModule.cs"
    }
#line 1124 "WindowModule.cs"
    bool csharp2cuda_temp_7;
#line 1124 "WindowModule.cs"
    if (!(csharp2cuda_temp_6))
#line 1124 "WindowModule.cs"
    {
#line 1124 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 1124 "WindowModule.cs"
        if (!(((probability) < (0.0f))))
#line 1124 "WindowModule.cs"
        {
#line 1124 "WindowModule.cs"
            csharp2cuda_temp_8 = ((probability) > (1.0f));
#line 1124 "WindowModule.cs"
        }
#line 1124 "WindowModule.cs"
        else
#line 1124 "WindowModule.cs"
        {
#line 1124 "WindowModule.cs"
            csharp2cuda_temp_8 = true;
#line 1124 "WindowModule.cs"
        }
#line 1124 "WindowModule.cs"
        csharp2cuda_temp_7 = (!(csharp2cuda_temp_8));
#line 1124 "WindowModule.cs"
    }
#line 1124 "WindowModule.cs"
    else
#line 1124 "WindowModule.cs"
    {
#line 1124 "WindowModule.cs"
        csharp2cuda_temp_7 = true;
#line 1124 "WindowModule.cs"
    }
#line 1124 "WindowModule.cs"
    bool computable = csharp2cuda_temp_7;
    bool csharp2cuda_temp_9;
#line 1125 "WindowModule.cs"
    if (rolling)
#line 1125 "WindowModule.cs"
    {
#line 1125 "WindowModule.cs"
        csharp2cuda_temp_9 = ((probability) == (1.0f));
#line 1125 "WindowModule.cs"
    }
#line 1125 "WindowModule.cs"
    else
#line 1125 "WindowModule.cs"
    {
#line 1125 "WindowModule.cs"
        csharp2cuda_temp_9 = false;
#line 1125 "WindowModule.cs"
    }
#line 1125 "WindowModule.cs"
    bool first_maximum = csharp2cuda_temp_9;
    int csharp2cuda_temp_10;
#line 1126 "WindowModule.cs"
    if (rolling)
#line 1126 "WindowModule.cs"
    {
#line 1126 "WindowModule.cs"
        csharp2cuda_temp_10 = 0;
#line 1126 "WindowModule.cs"
    }
#line 1126 "WindowModule.cs"
    else
#line 1126 "WindowModule.cs"
    {
#line 1126 "WindowModule.cs"
        csharp2cuda_temp_10 = csharp2cuda_i32_sub(width, 1);
#line 1126 "WindowModule.cs"
    }
#line 1126 "WindowModule.cs"
    int offset = csharp2cuda_temp_10;
    if ((!(rolling)))
    {
        {
#line 1129 "WindowModule.cs"
            int row = csharp2cuda_i32_add(csharp2cuda_i32_mul(block, lanes), lane);
#line 1129 "WindowModule.cs"
            while (true)
#line 1129 "WindowModule.cs"
            {
#line 1129 "WindowModule.cs"
                if (!(((row) < (csharp2cuda_i32_sub(width, 1)))))
#line 1129 "WindowModule.cs"
                    break;
                {
                    if (sibling)
#line 1131 "WindowModule.cs"
                    {
                        int* csharp2cuda_temp_13 = &((boolean_result)[row]);
#line 1132 "WindowModule.cs"
                        (*(csharp2cuda_temp_13) = false);
#line 1131 "WindowModule.cs"
                    }
#line 1131 "WindowModule.cs"
                    else
#line 1131 "WindowModule.cs"
                    {
#line 1134 "WindowModule.cs"
                        float* csharp2cuda_temp_14 = &((result)[row]);
#line 1134 "WindowModule.cs"
                        (*(csharp2cuda_temp_14) = fill);
#line 1131 "WindowModule.cs"
                    }
#line 1130 "WindowModule.cs"
                }
#line 1129 "WindowModule.cs"
                int* csharp2cuda_temp_11 = &(row);
#line 1129 "WindowModule.cs"
                int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 1129 "WindowModule.cs"
                (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, csharp2cuda_i32_mul(blocks, lanes)));
#line 1129 "WindowModule.cs"
            }
#line 1129 "WindowModule.cs"
        }
#line 1137 "WindowModule.cs"
        bool csharp2cuda_temp_15;
#line 1137 "WindowModule.cs"
        if (((block) == (0)))
#line 1137 "WindowModule.cs"
        {
#line 1137 "WindowModule.cs"
            csharp2cuda_temp_15 = ((lane) == (0));
#line 1137 "WindowModule.cs"
        }
#line 1137 "WindowModule.cs"
        else
#line 1137 "WindowModule.cs"
        {
#line 1137 "WindowModule.cs"
            csharp2cuda_temp_15 = false;
#line 1137 "WindowModule.cs"
        }
#line 1137 "WindowModule.cs"
        if (csharp2cuda_temp_15)
#line 1137 "WindowModule.cs"
        {
            mathblocks_window_clear_owned(x, 0, csharp2cuda_i32_sub(width, 1), output);
#line 1137 "WindowModule.cs"
        }
#line 1128 "WindowModule.cs"
    }
#line 1140 "WindowModule.cs"
    long long group_rows = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_GroupRows_046a0de07462e6e1(((long long)(width)), ((long long)(lanes)));
    long long ends = csharp2cuda_i64_add(csharp2cuda_i64_sub(((long long)(count)), ((long long)(width))), ((long long)(1)));
#line 1143 "WindowModule.cs"
    long long fair_rows = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(ends, ((long long)(blocks))), ((long long)(1))), ((long long)(blocks)));
    long long least_rows = csharp2cuda_i64_mul(4LL, ((long long)(width)));
    if (((fair_rows) < (group_rows)))
#line 1145 "WindowModule.cs"
    {
        long long* csharp2cuda_temp_16 = &(group_rows);
#line 1146 "WindowModule.cs"
        long long csharp2cuda_temp_17;
#line 1146 "WindowModule.cs"
        if (((fair_rows) > (least_rows)))
#line 1146 "WindowModule.cs"
        {
#line 1146 "WindowModule.cs"
            csharp2cuda_temp_17 = fair_rows;
#line 1146 "WindowModule.cs"
        }
#line 1146 "WindowModule.cs"
        else
#line 1146 "WindowModule.cs"
        {
#line 1146 "WindowModule.cs"
            long long csharp2cuda_temp_18;
#line 1146 "WindowModule.cs"
            if (((least_rows) < (group_rows)))
#line 1146 "WindowModule.cs"
            {
#line 1146 "WindowModule.cs"
                csharp2cuda_temp_18 = least_rows;
#line 1146 "WindowModule.cs"
            }
#line 1146 "WindowModule.cs"
            else
#line 1146 "WindowModule.cs"
            {
#line 1146 "WindowModule.cs"
                csharp2cuda_temp_18 = group_rows;
#line 1146 "WindowModule.cs"
            }
#line 1146 "WindowModule.cs"
            csharp2cuda_temp_17 = csharp2cuda_temp_18;
#line 1146 "WindowModule.cs"
        }
#line 1146 "WindowModule.cs"
        (*(csharp2cuda_temp_16) = csharp2cuda_temp_17);
#line 1145 "WindowModule.cs"
    }
#line 1147 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_19_storage[20] = {};
#line 1147 "WindowModule.cs"
    unsigned long long* local_words = csharp2cuda_temp_19_storage;
#line 1149 "WindowModule.cs"
    int csharp2cuda_temp_20_storage[6] = {};
#line 1149 "WindowModule.cs"
    int* cursor = csharp2cuda_temp_20_storage;
    bool csharp2cuda_temp_21;
#line 1150 "WindowModule.cs"
    if (!(((kind) == (2))))
#line 1150 "WindowModule.cs"
    {
#line 1150 "WindowModule.cs"
        csharp2cuda_temp_21 = ((kind) == (3));
#line 1150 "WindowModule.cs"
    }
#line 1150 "WindowModule.cs"
    else
#line 1150 "WindowModule.cs"
    {
#line 1150 "WindowModule.cs"
        csharp2cuda_temp_21 = true;
#line 1150 "WindowModule.cs"
    }
#line 1150 "WindowModule.cs"
    bool csharp2cuda_temp_22;
#line 1150 "WindowModule.cs"
    if (!(csharp2cuda_temp_21))
#line 1150 "WindowModule.cs"
    {
#line 1150 "WindowModule.cs"
        csharp2cuda_temp_22 = ((kind) == (4));
#line 1150 "WindowModule.cs"
    }
#line 1150 "WindowModule.cs"
    else
#line 1150 "WindowModule.cs"
    {
#line 1150 "WindowModule.cs"
        csharp2cuda_temp_22 = true;
#line 1150 "WindowModule.cs"
    }
#line 1150 "WindowModule.cs"
    bool csharp2cuda_temp_23;
#line 1150 "WindowModule.cs"
    if (!(csharp2cuda_temp_22))
#line 1150 "WindowModule.cs"
    {
#line 1150 "WindowModule.cs"
        csharp2cuda_temp_23 = first_maximum;
#line 1150 "WindowModule.cs"
    }
#line 1150 "WindowModule.cs"
    else
#line 1150 "WindowModule.cs"
    {
#line 1150 "WindowModule.cs"
        csharp2cuda_temp_23 = true;
#line 1150 "WindowModule.cs"
    }
#line 1150 "WindowModule.cs"
    bool need_counts = csharp2cuda_temp_23;
    {
#line 1151 "WindowModule.cs"
        long long first = csharp2cuda_i64_mul(((long long)(block)), group_rows);
#line 1151 "WindowModule.cs"
        while (true)
#line 1151 "WindowModule.cs"
        {
#line 1151 "WindowModule.cs"
            if (!(((first) < (ends))))
#line 1151 "WindowModule.cs"
                break;
            {
                long long csharp2cuda_temp_26;
#line 1153 "WindowModule.cs"
                if (((csharp2cuda_i64_sub(ends, first)) < (group_rows)))
#line 1153 "WindowModule.cs"
                {
#line 1153 "WindowModule.cs"
                    csharp2cuda_temp_26 = csharp2cuda_i64_sub(ends, first);
#line 1153 "WindowModule.cs"
                }
#line 1153 "WindowModule.cs"
                else
#line 1153 "WindowModule.cs"
                {
#line 1153 "WindowModule.cs"
                    csharp2cuda_temp_26 = group_rows;
#line 1153 "WindowModule.cs"
                }
#line 1153 "WindowModule.cs"
                int rows = csharp2cuda_i32_from_bits(csharp2cuda_temp_26);
                int size = csharp2cuda_i32_sub(csharp2cuda_i32_add(rows, width), 1);
                int* rank = ((int*)(pool));
                float* sorted = ((float*)(csharp2cuda_pointer_add(pool, csharp2cuda_i32_mul(4, size))));
#line 1158 "WindowModule.cs"
                __syncthreads();
                mathblocks_window_group_ranks(csharp2cuda_pointer_add(x, csharp2cuda_i32_from_bits(first)), size, pool, rank, sorted, lane, lanes);
                int share = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(rows, lanes), 1), lanes);
                long long begin_long = csharp2cuda_i64_mul(((long long)(lane)), ((long long)(share)));
                if (((begin_long) >= (((long long)(rows)))))
#line 1162 "WindowModule.cs"
                {
                    goto csharp2cuda_for_continue_3;
#line 1162 "WindowModule.cs"
                }
#line 1164 "WindowModule.cs"
                int begin = csharp2cuda_i32_from_bits(begin_long);
                int csharp2cuda_temp_27;
#line 1165 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(rows, begin)) < (share)))
#line 1165 "WindowModule.cs"
                {
#line 1165 "WindowModule.cs"
                    csharp2cuda_temp_27 = rows;
#line 1165 "WindowModule.cs"
                }
#line 1165 "WindowModule.cs"
                else
#line 1165 "WindowModule.cs"
                {
#line 1165 "WindowModule.cs"
                    csharp2cuda_temp_27 = csharp2cuda_i32_add(begin, share);
#line 1165 "WindowModule.cs"
                }
#line 1165 "WindowModule.cs"
                int stop = csharp2cuda_temp_27;
                long long csharp2cuda_temp_28 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_SetBytes_e58becfa0b562696(((long long)(size)));
#line 1166 "WindowModule.cs"
                unsigned char* set = csharp2cuda_pointer_add(pool, csharp2cuda_i32_from_bits(csharp2cuda_i64_add(csharp2cuda_i64_mul(8LL, ((long long)(size))), csharp2cuda_i64_mul(((long long)(lane)), csharp2cuda_temp_28))));
                long long csharp2cuda_temp_29 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(((long long)(size)));
#line 1167 "WindowModule.cs"
                int word_count = csharp2cuda_i32_from_bits(csharp2cuda_temp_29);
                unsigned long long* csharp2cuda_temp_30;
#line 1168 "WindowModule.cs"
                if (((word_count) <= (20)))
#line 1168 "WindowModule.cs"
                {
#line 1168 "WindowModule.cs"
                    csharp2cuda_temp_30 = local_words;
#line 1168 "WindowModule.cs"
                }
#line 1168 "WindowModule.cs"
                else
#line 1168 "WindowModule.cs"
                {
#line 1168 "WindowModule.cs"
                    csharp2cuda_temp_30 = ((unsigned long long*)(set));
#line 1168 "WindowModule.cs"
                }
#line 1168 "WindowModule.cs"
                unsigned long long* words = csharp2cuda_temp_30;
                int* csharp2cuda_temp_31;
#line 1169 "WindowModule.cs"
                if (need_counts)
#line 1169 "WindowModule.cs"
                {
#line 1169 "WindowModule.cs"
                    csharp2cuda_temp_31 = ((int*)(csharp2cuda_pointer_add(((unsigned long long*)(set)), word_count)));
#line 1169 "WindowModule.cs"
                }
#line 1169 "WindowModule.cs"
                else
#line 1169 "WindowModule.cs"
                {
#line 1169 "WindowModule.cs"
                    csharp2cuda_temp_31 = ((int*)(nullptr));
#line 1169 "WindowModule.cs"
                }
#line 1169 "WindowModule.cs"
                int* counts = csharp2cuda_temp_31;
                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(words, counts, size);
#line 1173 "WindowModule.cs"
                int start = csharp2cuda_i32_from_bits(first);
                int members = 0;
                {
#line 1175 "WindowModule.cs"
                    int position = begin;
#line 1175 "WindowModule.cs"
                    while (true)
#line 1175 "WindowModule.cs"
                    {
#line 1175 "WindowModule.cs"
                        if (!(((position) < (csharp2cuda_i32_sub(csharp2cuda_i32_add(begin, width), 1)))))
#line 1175 "WindowModule.cs"
                            break;
                        {
                            bool csharp2cuda_temp_33;
#line 1177 "WindowModule.cs"
                            if (!(((((void*)(present))) == (((void*)(nullptr))))))
#line 1177 "WindowModule.cs"
                            {
#line 1177 "WindowModule.cs"
                                int csharp2cuda_temp_34 = (present)[csharp2cuda_i32_add(start, position)];
#line 1177 "WindowModule.cs"
                                csharp2cuda_temp_33 = ((csharp2cuda_temp_34) != (0));
#line 1177 "WindowModule.cs"
                            }
#line 1177 "WindowModule.cs"
                            else
#line 1177 "WindowModule.cs"
                            {
#line 1177 "WindowModule.cs"
                                csharp2cuda_temp_33 = true;
#line 1177 "WindowModule.cs"
                            }
#line 1177 "WindowModule.cs"
                            if (csharp2cuda_temp_33)
                            {
                                int csharp2cuda_temp_35 = (rank)[position];
#line 1179 "WindowModule.cs"
                                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(words, counts, size, csharp2cuda_temp_35);
                                int* csharp2cuda_temp_36 = &(members);
#line 1180 "WindowModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_36));
#line 1178 "WindowModule.cs"
                            }
#line 1176 "WindowModule.cs"
                        }
#line 1175 "WindowModule.cs"
                        int* csharp2cuda_temp_32 = &(position);
#line 1175 "WindowModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 1175 "WindowModule.cs"
                    }
#line 1175 "WindowModule.cs"
                }
#line 1184 "WindowModule.cs"
                bool started = false;
                {
#line 1185 "WindowModule.cs"
                    int index = begin;
#line 1185 "WindowModule.cs"
                    while (true)
#line 1185 "WindowModule.cs"
                    {
#line 1185 "WindowModule.cs"
                        if (!(((index) < (stop))))
#line 1185 "WindowModule.cs"
                            break;
                        {
                            bool csharp2cuda_temp_38;
#line 1187 "WindowModule.cs"
                            if (!(((((void*)(present))) == (((void*)(nullptr))))))
#line 1187 "WindowModule.cs"
                            {
#line 1187 "WindowModule.cs"
                                int csharp2cuda_temp_39 = (present)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_add(start, index), width), 1)];
#line 1187 "WindowModule.cs"
                                csharp2cuda_temp_38 = ((csharp2cuda_temp_39) != (0));
#line 1187 "WindowModule.cs"
                            }
#line 1187 "WindowModule.cs"
                            else
#line 1187 "WindowModule.cs"
                            {
#line 1187 "WindowModule.cs"
                                csharp2cuda_temp_38 = true;
#line 1187 "WindowModule.cs"
                            }
#line 1187 "WindowModule.cs"
                            bool here = csharp2cuda_temp_38;
                            if (here)
                            {
                                int csharp2cuda_temp_40 = (rank)[csharp2cuda_i32_sub(csharp2cuda_i32_add(index, width), 1)];
#line 1190 "WindowModule.cs"
                                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(words, counts, size, csharp2cuda_temp_40);
                                int* csharp2cuda_temp_41 = &(members);
#line 1191 "WindowModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_41));
                                if (started)
#line 1192 "WindowModule.cs"
                                {
                                    int csharp2cuda_temp_42 = (rank)[csharp2cuda_i32_sub(csharp2cuda_i32_add(index, width), 1)];
#line 1193 "WindowModule.cs"
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(cursor, csharp2cuda_temp_42, 1);
#line 1192 "WindowModule.cs"
                                }
#line 1189 "WindowModule.cs"
                            }
#line 1195 "WindowModule.cs"
                            long long row = csharp2cuda_i64_add(csharp2cuda_i64_add(first, ((long long)(offset))), ((long long)(index)));
                            bool computed = false;
                            float value = 0.0f;
#line 1199 "WindowModule.cs"
                            bool csharp2cuda_temp_43;
#line 1199 "WindowModule.cs"
                            if (computable)
#line 1199 "WindowModule.cs"
                            {
#line 1199 "WindowModule.cs"
                                csharp2cuda_temp_43 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(here, width, members, missing);
#line 1199 "WindowModule.cs"
                            }
#line 1199 "WindowModule.cs"
                            else
#line 1199 "WindowModule.cs"
                            {
#line 1199 "WindowModule.cs"
                                csharp2cuda_temp_43 = false;
#line 1199 "WindowModule.cs"
                            }
#line 1199 "WindowModule.cs"
                            bool admissible = csharp2cuda_temp_43;
#line 1201 "WindowModule.cs"
                            bool csharp2cuda_temp_44;
#line 1201 "WindowModule.cs"
                            if (admissible)
#line 1201 "WindowModule.cs"
                            {
#line 1201 "WindowModule.cs"
                                csharp2cuda_temp_44 = ((kind) == (4));
#line 1201 "WindowModule.cs"
                            }
#line 1201 "WindowModule.cs"
                            else
#line 1201 "WindowModule.cs"
                            {
#line 1201 "WindowModule.cs"
                                csharp2cuda_temp_44 = false;
#line 1201 "WindowModule.cs"
                            }
#line 1201 "WindowModule.cs"
                            if (csharp2cuda_temp_44)
                            {
                                float* csharp2cuda_temp_45 = &(value);
                                int csharp2cuda_temp_46 = (rank)[csharp2cuda_i32_sub(csharp2cuda_i32_add(index, width), 1)];
#line 1203 "WindowModule.cs"
                                float csharp2cuda_temp_47 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_LastRank_a74026f270174b83(words, counts, size, sorted, csharp2cuda_temp_46);
#line 1203 "WindowModule.cs"
                                (*(csharp2cuda_temp_45) = csharp2cuda_temp_47);
#line 1205 "WindowModule.cs"
                                bool* csharp2cuda_temp_48 = &(computed);
#line 1205 "WindowModule.cs"
                                (*(csharp2cuda_temp_48) = isfinite(value));
#line 1202 "WindowModule.cs"
                            }
#line 1201 "WindowModule.cs"
                            else
#line 1201 "WindowModule.cs"
                            {
#line 1207 "WindowModule.cs"
                                if (admissible)
                                {
                                    if ((!(started)))
#line 1209 "WindowModule.cs"
                                    {
                                        cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(kind, words, counts, size, members, probability, cursor);
#line 1209 "WindowModule.cs"
                                    }
#line 1212 "WindowModule.cs"
                                    bool* csharp2cuda_temp_49 = &(started);
#line 1212 "WindowModule.cs"
                                    (*(csharp2cuda_temp_49) = true);
                                    float* csharp2cuda_temp_50 = &(value);
#line 1213 "WindowModule.cs"
                                    float csharp2cuda_temp_51;
#line 1213 "WindowModule.cs"
                                    if (first_maximum)
#line 1213 "WindowModule.cs"
                                    {
#line 1213 "WindowModule.cs"
                                        csharp2cuda_temp_51 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(words, counts, size, sorted, members);
#line 1213 "WindowModule.cs"
                                    }
#line 1213 "WindowModule.cs"
                                    else
#line 1213 "WindowModule.cs"
                                    {
#line 1213 "WindowModule.cs"
                                        csharp2cuda_temp_51 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(kind, words, counts, size, sorted, members, probability, cursor);
#line 1213 "WindowModule.cs"
                                    }
#line 1213 "WindowModule.cs"
                                    (*(csharp2cuda_temp_50) = csharp2cuda_temp_51);
#line 1217 "WindowModule.cs"
                                    bool* csharp2cuda_temp_52 = &(computed);
#line 1217 "WindowModule.cs"
                                    (*(csharp2cuda_temp_52) = isfinite(value));
#line 1208 "WindowModule.cs"
                                }
#line 1201 "WindowModule.cs"
                            }
#line 1219 "WindowModule.cs"
                            if (rolling)
                            {
                                float* csharp2cuda_temp_53 = &((result)[row]);
#line 1221 "WindowModule.cs"
                                (*(csharp2cuda_temp_53) = value);
                                if ((!(computed)))
#line 1222 "WindowModule.cs"
                                {
                                    atomicExch(&((output)->valid), 0);
#line 1222 "WindowModule.cs"
                                }
#line 1220 "WindowModule.cs"
                            }
#line 1219 "WindowModule.cs"
                            else
#line 1219 "WindowModule.cs"
                            {
#line 1225 "WindowModule.cs"
                                if (sibling)
#line 1225 "WindowModule.cs"
                                {
                                    int* csharp2cuda_temp_54 = &((boolean_result)[row]);
#line 1226 "WindowModule.cs"
                                    (*(csharp2cuda_temp_54) = computed);
#line 1225 "WindowModule.cs"
                                }
#line 1225 "WindowModule.cs"
                                else
#line 1225 "WindowModule.cs"
                                {
#line 1228 "WindowModule.cs"
                                    float* csharp2cuda_temp_55 = &((result)[row]);
#line 1228 "WindowModule.cs"
                                    float csharp2cuda_temp_56;
#line 1228 "WindowModule.cs"
                                    if (computed)
#line 1228 "WindowModule.cs"
                                    {
#line 1228 "WindowModule.cs"
                                        csharp2cuda_temp_56 = value;
#line 1228 "WindowModule.cs"
                                    }
#line 1228 "WindowModule.cs"
                                    else
#line 1228 "WindowModule.cs"
                                    {
#line 1228 "WindowModule.cs"
                                        csharp2cuda_temp_56 = fill;
#line 1228 "WindowModule.cs"
                                    }
#line 1228 "WindowModule.cs"
                                    (*(csharp2cuda_temp_55) = csharp2cuda_temp_56);
#line 1225 "WindowModule.cs"
                                }
#line 1219 "WindowModule.cs"
                            }
#line 1229 "WindowModule.cs"
                            bool csharp2cuda_temp_57;
#line 1229 "WindowModule.cs"
                            if (!(((((void*)(present))) == (((void*)(nullptr))))))
#line 1229 "WindowModule.cs"
                            {
#line 1229 "WindowModule.cs"
                                int csharp2cuda_temp_58 = (present)[csharp2cuda_i32_add(start, index)];
#line 1229 "WindowModule.cs"
                                csharp2cuda_temp_57 = ((csharp2cuda_temp_58) != (0));
#line 1229 "WindowModule.cs"
                            }
#line 1229 "WindowModule.cs"
                            else
#line 1229 "WindowModule.cs"
                            {
#line 1229 "WindowModule.cs"
                                csharp2cuda_temp_57 = true;
#line 1229 "WindowModule.cs"
                            }
#line 1229 "WindowModule.cs"
                            if (csharp2cuda_temp_57)
                            {
                                int csharp2cuda_temp_59 = (rank)[index];
#line 1231 "WindowModule.cs"
                                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(words, counts, size, csharp2cuda_temp_59);
                                int* csharp2cuda_temp_60 = &(members);
#line 1232 "WindowModule.cs"
                                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_60));
                                if (started)
#line 1233 "WindowModule.cs"
                                {
                                    int csharp2cuda_temp_61 = (rank)[index];
#line 1234 "WindowModule.cs"
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(cursor, csharp2cuda_temp_61, csharp2cuda_i32_neg(1));
#line 1233 "WindowModule.cs"
                                }
#line 1230 "WindowModule.cs"
                            }
#line 1186 "WindowModule.cs"
                        }
#line 1185 "WindowModule.cs"
                        int* csharp2cuda_temp_37 = &(index);
#line 1185 "WindowModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_37));
#line 1185 "WindowModule.cs"
                    }
#line 1185 "WindowModule.cs"
                }
#line 1237 "WindowModule.cs"
                if ((!(rolling)))
#line 1237 "WindowModule.cs"
                {
                    mathblocks_window_clear_owned(x, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_from_bits(first), width), 1), begin), csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_from_bits(first), width), 1), stop), output);
#line 1237 "WindowModule.cs"
                }
#line 1152 "WindowModule.cs"
            }
#line 1151 "WindowModule.cs"
            csharp2cuda_for_continue_3:
#line 1151 "WindowModule.cs"
            long long* csharp2cuda_temp_24 = &(first);
#line 1151 "WindowModule.cs"
            long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 1151 "WindowModule.cs"
            (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(csharp2cuda_temp_25, csharp2cuda_i64_mul(((long long)(blocks)), group_rows)));
#line 1151 "WindowModule.cs"
        }
#line 1151 "WindowModule.cs"
    }
#line 1122 "WindowModule.cs"
}

#line 607 "WindowModule.cs"
__device__ void mathblocks_window_pack(
    int source,
    const float* a,
    const float* b,
    const int* present,
    int count,
    float* packed,
    int* before,
    int lane,
    int lanes)
#line 618 "WindowModule.cs"
{
    int* counts = csharp2cuda_pointer_add(csharp2cuda_pointer_add(before, count), 1);
    int csharp2cuda_temp_0;
#line 620 "WindowModule.cs"
    if (((lanes) < (128)))
#line 620 "WindowModule.cs"
    {
#line 620 "WindowModule.cs"
        csharp2cuda_temp_0 = lanes;
#line 620 "WindowModule.cs"
    }
#line 620 "WindowModule.cs"
    else
#line 620 "WindowModule.cs"
    {
#line 620 "WindowModule.cs"
        csharp2cuda_temp_0 = 128;
#line 620 "WindowModule.cs"
    }
#line 620 "WindowModule.cs"
    int packers = csharp2cuda_temp_0;
#line 623 "WindowModule.cs"
    long long csharp2cuda_temp_1 = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(packers))), ((long long)(1))), ((long long)(packers)));
#line 623 "WindowModule.cs"
    int share = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
    long long begin = csharp2cuda_i64_mul(((long long)(lane)), ((long long)(share)));
    int csharp2cuda_temp_2;
#line 625 "WindowModule.cs"
    if (((begin) < (((long long)(count)))))
#line 625 "WindowModule.cs"
    {
#line 625 "WindowModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_from_bits(begin);
#line 625 "WindowModule.cs"
    }
#line 625 "WindowModule.cs"
    else
#line 625 "WindowModule.cs"
    {
#line 625 "WindowModule.cs"
        csharp2cuda_temp_2 = count;
#line 625 "WindowModule.cs"
    }
#line 625 "WindowModule.cs"
    int first = csharp2cuda_temp_2;
    int csharp2cuda_temp_3;
#line 626 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(count, first)) < (share)))
#line 626 "WindowModule.cs"
    {
#line 626 "WindowModule.cs"
        csharp2cuda_temp_3 = count;
#line 626 "WindowModule.cs"
    }
#line 626 "WindowModule.cs"
    else
#line 626 "WindowModule.cs"
    {
#line 626 "WindowModule.cs"
        csharp2cuda_temp_3 = csharp2cuda_i32_add(first, share);
#line 626 "WindowModule.cs"
    }
#line 626 "WindowModule.cs"
    int last = csharp2cuda_temp_3;
    int held = 0;
    {
#line 628 "WindowModule.cs"
        int row = first;
#line 628 "WindowModule.cs"
        while (true)
#line 628 "WindowModule.cs"
        {
#line 628 "WindowModule.cs"
            if (!(((row) < (last))))
#line 628 "WindowModule.cs"
                break;
            int* csharp2cuda_temp_5 = &(held);
#line 629 "WindowModule.cs"
            int csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 629 "WindowModule.cs"
            int csharp2cuda_temp_7 = (present)[row];
#line 629 "WindowModule.cs"
            int csharp2cuda_temp_8;
#line 629 "WindowModule.cs"
            if (((csharp2cuda_temp_7) != (0)))
#line 629 "WindowModule.cs"
            {
#line 629 "WindowModule.cs"
                csharp2cuda_temp_8 = 1;
#line 629 "WindowModule.cs"
            }
#line 629 "WindowModule.cs"
            else
#line 629 "WindowModule.cs"
            {
#line 629 "WindowModule.cs"
                csharp2cuda_temp_8 = 0;
#line 629 "WindowModule.cs"
            }
#line 629 "WindowModule.cs"
            (*(csharp2cuda_temp_5) = csharp2cuda_i32_add(csharp2cuda_temp_6, csharp2cuda_temp_8));
#line 628 "WindowModule.cs"
            int* csharp2cuda_temp_4 = &(row);
#line 628 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 628 "WindowModule.cs"
        }
#line 628 "WindowModule.cs"
    }
#line 630 "WindowModule.cs"
    if (((lane) < (packers)))
#line 630 "WindowModule.cs"
    {
        int* csharp2cuda_temp_9 = &((counts)[lane]);
#line 631 "WindowModule.cs"
        (*(csharp2cuda_temp_9) = held);
#line 630 "WindowModule.cs"
    }
#line 632 "WindowModule.cs"
    __syncthreads();
    int at = 0;
    {
#line 634 "WindowModule.cs"
        int other = 0;
#line 634 "WindowModule.cs"
        while (true)
#line 634 "WindowModule.cs"
        {
#line 634 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 634 "WindowModule.cs"
            if (((other) < (lane)))
#line 634 "WindowModule.cs"
            {
#line 634 "WindowModule.cs"
                csharp2cuda_temp_11 = ((other) < (packers));
#line 634 "WindowModule.cs"
            }
#line 634 "WindowModule.cs"
            else
#line 634 "WindowModule.cs"
            {
#line 634 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
#line 634 "WindowModule.cs"
            }
#line 634 "WindowModule.cs"
            if (!(csharp2cuda_temp_11))
#line 634 "WindowModule.cs"
                break;
            int* csharp2cuda_temp_12 = &(at);
#line 635 "WindowModule.cs"
            int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 635 "WindowModule.cs"
            int csharp2cuda_temp_14 = (counts)[other];
#line 635 "WindowModule.cs"
            (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, csharp2cuda_temp_14));
#line 634 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(other);
#line 634 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
#line 634 "WindowModule.cs"
        }
#line 634 "WindowModule.cs"
    }
#line 636 "WindowModule.cs"
    {
#line 636 "WindowModule.cs"
        int row = first;
#line 636 "WindowModule.cs"
        while (true)
#line 636 "WindowModule.cs"
        {
#line 636 "WindowModule.cs"
            if (!(((row) < (last))))
#line 636 "WindowModule.cs"
                break;
            {
                int* csharp2cuda_temp_16 = &((before)[row]);
#line 638 "WindowModule.cs"
                (*(csharp2cuda_temp_16) = at);
                int csharp2cuda_temp_17 = (present)[row];
#line 639 "WindowModule.cs"
                if (((csharp2cuda_temp_17) == (0)))
#line 639 "WindowModule.cs"
                {
                    goto csharp2cuda_for_continue_2;
#line 639 "WindowModule.cs"
                }
#line 641 "WindowModule.cs"
                if (((source) == (25)))
#line 641 "WindowModule.cs"
                {
                    int* csharp2cuda_temp_18 = &((((int*)(packed)))[at]);
#line 642 "WindowModule.cs"
                    int csharp2cuda_temp_19 = (((int*)(a)))[row];
#line 642 "WindowModule.cs"
                    (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
#line 641 "WindowModule.cs"
                }
#line 641 "WindowModule.cs"
                else
#line 641 "WindowModule.cs"
                {
#line 644 "WindowModule.cs"
                    float* csharp2cuda_temp_20 = &((packed)[at]);
#line 644 "WindowModule.cs"
                    float csharp2cuda_temp_21 = (a)[row];
#line 644 "WindowModule.cs"
                    (*(csharp2cuda_temp_20) = csharp2cuda_temp_21);
#line 641 "WindowModule.cs"
                }
#line 645 "WindowModule.cs"
                if (((((void*)(b))) != (((void*)(nullptr)))))
#line 645 "WindowModule.cs"
                {
                    float* csharp2cuda_temp_22 = &((packed)[csharp2cuda_i32_add(count, at)]);
#line 646 "WindowModule.cs"
                    float csharp2cuda_temp_23 = (b)[row];
#line 646 "WindowModule.cs"
                    (*(csharp2cuda_temp_22) = csharp2cuda_temp_23);
#line 645 "WindowModule.cs"
                }
#line 647 "WindowModule.cs"
                int* csharp2cuda_temp_24 = &(at);
#line 647 "WindowModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 637 "WindowModule.cs"
            }
#line 636 "WindowModule.cs"
            csharp2cuda_for_continue_2:
#line 636 "WindowModule.cs"
            int* csharp2cuda_temp_15 = &(row);
#line 636 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 636 "WindowModule.cs"
        }
#line 636 "WindowModule.cs"
    }
#line 649 "WindowModule.cs"
    bool csharp2cuda_temp_25;
#line 649 "WindowModule.cs"
    if (((first) < (count)))
#line 649 "WindowModule.cs"
    {
#line 649 "WindowModule.cs"
        csharp2cuda_temp_25 = ((last) == (count));
#line 649 "WindowModule.cs"
    }
#line 649 "WindowModule.cs"
    else
#line 649 "WindowModule.cs"
    {
#line 649 "WindowModule.cs"
        csharp2cuda_temp_25 = false;
#line 649 "WindowModule.cs"
    }
#line 649 "WindowModule.cs"
    if (csharp2cuda_temp_25)
#line 649 "WindowModule.cs"
    {
        int* csharp2cuda_temp_26 = &((before)[count]);
#line 650 "WindowModule.cs"
        (*(csharp2cuda_temp_26) = at);
#line 649 "WindowModule.cs"
    }
#line 651 "WindowModule.cs"
    __syncthreads();
#line 618 "WindowModule.cs"
}

#line 1581 "WindowModule.cs"
__device__ void mathblocks_window_pair_change(
    int source,
    const float* a,
    const float* b,
    int width,
    float radius,
    int first,
    int row,
    int* change,
    int* left_ties,
    int* right_ties)
#line 1593 "WindowModule.cs"
{
    int sum = 0;
    int ties_a = 0;
    int ties_b = 0;
    int csharp2cuda_temp_0;
#line 1597 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(row, first)) < (csharp2cuda_i32_sub(width, 1))))
#line 1597 "WindowModule.cs"
    {
#line 1597 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(row, first);
#line 1597 "WindowModule.cs"
    }
#line 1597 "WindowModule.cs"
    else
#line 1597 "WindowModule.cs"
    {
#line 1597 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(width, 1);
#line 1597 "WindowModule.cs"
    }
#line 1597 "WindowModule.cs"
    int added = csharp2cuda_temp_0;
    int leaving = csharp2cuda_i32_sub(row, width);
    int csharp2cuda_temp_1;
#line 1599 "WindowModule.cs"
    if (((leaving) >= (first)))
#line 1599 "WindowModule.cs"
    {
#line 1599 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_sub(width, 1);
#line 1599 "WindowModule.cs"
    }
#line 1599 "WindowModule.cs"
    else
#line 1599 "WindowModule.cs"
    {
#line 1599 "WindowModule.cs"
        csharp2cuda_temp_1 = 0;
#line 1599 "WindowModule.cs"
    }
#line 1599 "WindowModule.cs"
    int removed = csharp2cuda_temp_1;
    if (((source) == (30)))
    {
        float x = (a)[row];
        {
#line 1603 "WindowModule.cs"
            int distance = 1;
#line 1603 "WindowModule.cs"
            while (true)
#line 1603 "WindowModule.cs"
            {
#line 1603 "WindowModule.cs"
                if (!(((distance) <= (added))))
#line 1603 "WindowModule.cs"
                    break;
                int* csharp2cuda_temp_3 = &(sum);
#line 1604 "WindowModule.cs"
                int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 1604 "WindowModule.cs"
                float csharp2cuda_temp_5 = (a)[csharp2cuda_i32_sub(row, distance)];
#line 1604 "WindowModule.cs"
                int csharp2cuda_temp_6;
#line 1604 "WindowModule.cs"
                if (((fabsf(__fsub_rn(x, csharp2cuda_temp_5))) <= (radius)))
#line 1604 "WindowModule.cs"
                {
#line 1604 "WindowModule.cs"
                    csharp2cuda_temp_6 = 1;
#line 1604 "WindowModule.cs"
                }
#line 1604 "WindowModule.cs"
                else
#line 1604 "WindowModule.cs"
                {
#line 1604 "WindowModule.cs"
                    csharp2cuda_temp_6 = 0;
#line 1604 "WindowModule.cs"
                }
#line 1604 "WindowModule.cs"
                (*(csharp2cuda_temp_3) = csharp2cuda_i32_add(csharp2cuda_temp_4, csharp2cuda_temp_6));
#line 1603 "WindowModule.cs"
                int* csharp2cuda_temp_2 = &(distance);
#line 1603 "WindowModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 1603 "WindowModule.cs"
            }
#line 1603 "WindowModule.cs"
        }
#line 1605 "WindowModule.cs"
        if (((removed) > (0)))
        {
            float old = (a)[leaving];
            {
#line 1608 "WindowModule.cs"
                int distance = 1;
#line 1608 "WindowModule.cs"
                while (true)
#line 1608 "WindowModule.cs"
                {
#line 1608 "WindowModule.cs"
                    if (!(((distance) <= (removed))))
#line 1608 "WindowModule.cs"
                        break;
                    int* csharp2cuda_temp_8 = &(sum);
#line 1609 "WindowModule.cs"
                    int csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 1609 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (a)[csharp2cuda_i32_add(leaving, distance)];
#line 1609 "WindowModule.cs"
                    int csharp2cuda_temp_11;
#line 1609 "WindowModule.cs"
                    if (((fabsf(__fsub_rn(old, csharp2cuda_temp_10))) <= (radius)))
#line 1609 "WindowModule.cs"
                    {
#line 1609 "WindowModule.cs"
                        csharp2cuda_temp_11 = 1;
#line 1609 "WindowModule.cs"
                    }
#line 1609 "WindowModule.cs"
                    else
#line 1609 "WindowModule.cs"
                    {
#line 1609 "WindowModule.cs"
                        csharp2cuda_temp_11 = 0;
#line 1609 "WindowModule.cs"
                    }
#line 1609 "WindowModule.cs"
                    (*(csharp2cuda_temp_8) = csharp2cuda_i32_sub(csharp2cuda_temp_9, csharp2cuda_temp_11));
#line 1608 "WindowModule.cs"
                    int* csharp2cuda_temp_7 = &(distance);
#line 1608 "WindowModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 1608 "WindowModule.cs"
                }
#line 1608 "WindowModule.cs"
            }
#line 1606 "WindowModule.cs"
        }
#line 1601 "WindowModule.cs"
    }
#line 1600 "WindowModule.cs"
    else
#line 1613 "WindowModule.cs"
    {
        float x = (a)[row];
        float y = (b)[row];
        {
#line 1616 "WindowModule.cs"
            int distance = 1;
#line 1616 "WindowModule.cs"
            while (true)
#line 1616 "WindowModule.cs"
            {
#line 1616 "WindowModule.cs"
                if (!(((distance) <= (added))))
#line 1616 "WindowModule.cs"
                    break;
                {
                    float other_x = (a)[csharp2cuda_i32_sub(row, distance)];
                    float other_y = (b)[csharp2cuda_i32_sub(row, distance)];
                    int* csharp2cuda_temp_13 = &(sum);
#line 1620 "WindowModule.cs"
                    int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 1620 "WindowModule.cs"
                    int csharp2cuda_temp_15;
#line 1620 "WindowModule.cs"
                    if (((x) > (other_x)))
#line 1620 "WindowModule.cs"
                    {
#line 1620 "WindowModule.cs"
                        csharp2cuda_temp_15 = 1;
#line 1620 "WindowModule.cs"
                    }
#line 1620 "WindowModule.cs"
                    else
#line 1620 "WindowModule.cs"
                    {
#line 1620 "WindowModule.cs"
                        csharp2cuda_temp_15 = 0;
#line 1620 "WindowModule.cs"
                    }
#line 1620 "WindowModule.cs"
                    int csharp2cuda_temp_16;
#line 1620 "WindowModule.cs"
                    if (((x) < (other_x)))
#line 1620 "WindowModule.cs"
                    {
#line 1620 "WindowModule.cs"
                        csharp2cuda_temp_16 = 1;
#line 1620 "WindowModule.cs"
                    }
#line 1620 "WindowModule.cs"
                    else
#line 1620 "WindowModule.cs"
                    {
#line 1620 "WindowModule.cs"
                        csharp2cuda_temp_16 = 0;
#line 1620 "WindowModule.cs"
                    }
#line 1620 "WindowModule.cs"
                    int csharp2cuda_temp_17;
#line 1620 "WindowModule.cs"
                    if (((y) > (other_y)))
#line 1620 "WindowModule.cs"
                    {
#line 1620 "WindowModule.cs"
                        csharp2cuda_temp_17 = 1;
#line 1620 "WindowModule.cs"
                    }
#line 1620 "WindowModule.cs"
                    else
#line 1620 "WindowModule.cs"
                    {
#line 1620 "WindowModule.cs"
                        csharp2cuda_temp_17 = 0;
#line 1620 "WindowModule.cs"
                    }
#line 1620 "WindowModule.cs"
                    int csharp2cuda_temp_18;
#line 1620 "WindowModule.cs"
                    if (((y) < (other_y)))
#line 1620 "WindowModule.cs"
                    {
#line 1620 "WindowModule.cs"
                        csharp2cuda_temp_18 = 1;
#line 1620 "WindowModule.cs"
                    }
#line 1620 "WindowModule.cs"
                    else
#line 1620 "WindowModule.cs"
                    {
#line 1620 "WindowModule.cs"
                        csharp2cuda_temp_18 = 0;
#line 1620 "WindowModule.cs"
                    }
#line 1620 "WindowModule.cs"
                    (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_15, csharp2cuda_temp_16), csharp2cuda_i32_sub(csharp2cuda_temp_17, csharp2cuda_temp_18))));
                    int* csharp2cuda_temp_19 = &(ties_a);
#line 1621 "WindowModule.cs"
                    int csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 1621 "WindowModule.cs"
                    int csharp2cuda_temp_21;
#line 1621 "WindowModule.cs"
                    if (((x) == (other_x)))
#line 1621 "WindowModule.cs"
                    {
#line 1621 "WindowModule.cs"
                        csharp2cuda_temp_21 = 1;
#line 1621 "WindowModule.cs"
                    }
#line 1621 "WindowModule.cs"
                    else
#line 1621 "WindowModule.cs"
                    {
#line 1621 "WindowModule.cs"
                        csharp2cuda_temp_21 = 0;
#line 1621 "WindowModule.cs"
                    }
#line 1621 "WindowModule.cs"
                    (*(csharp2cuda_temp_19) = csharp2cuda_i32_add(csharp2cuda_temp_20, csharp2cuda_temp_21));
                    int* csharp2cuda_temp_22 = &(ties_b);
#line 1622 "WindowModule.cs"
                    int csharp2cuda_temp_23 = *(csharp2cuda_temp_22);
#line 1622 "WindowModule.cs"
                    int csharp2cuda_temp_24;
#line 1622 "WindowModule.cs"
                    if (((y) == (other_y)))
#line 1622 "WindowModule.cs"
                    {
#line 1622 "WindowModule.cs"
                        csharp2cuda_temp_24 = 1;
#line 1622 "WindowModule.cs"
                    }
#line 1622 "WindowModule.cs"
                    else
#line 1622 "WindowModule.cs"
                    {
#line 1622 "WindowModule.cs"
                        csharp2cuda_temp_24 = 0;
#line 1622 "WindowModule.cs"
                    }
#line 1622 "WindowModule.cs"
                    (*(csharp2cuda_temp_22) = csharp2cuda_i32_add(csharp2cuda_temp_23, csharp2cuda_temp_24));
#line 1617 "WindowModule.cs"
                }
#line 1616 "WindowModule.cs"
                int* csharp2cuda_temp_12 = &(distance);
#line 1616 "WindowModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 1616 "WindowModule.cs"
            }
#line 1616 "WindowModule.cs"
        }
#line 1624 "WindowModule.cs"
        if (((removed) > (0)))
        {
            float old_x = (a)[leaving];
            float old_y = (b)[leaving];
            {
#line 1628 "WindowModule.cs"
                int distance = 1;
#line 1628 "WindowModule.cs"
                while (true)
#line 1628 "WindowModule.cs"
                {
#line 1628 "WindowModule.cs"
                    if (!(((distance) <= (removed))))
#line 1628 "WindowModule.cs"
                        break;
                    {
                        float other_x = (a)[csharp2cuda_i32_add(leaving, distance)];
                        float other_y = (b)[csharp2cuda_i32_add(leaving, distance)];
                        int* csharp2cuda_temp_26 = &(sum);
#line 1632 "WindowModule.cs"
                        int csharp2cuda_temp_27 = *(csharp2cuda_temp_26);
#line 1632 "WindowModule.cs"
                        int csharp2cuda_temp_28;
#line 1632 "WindowModule.cs"
                        if (((old_x) > (other_x)))
#line 1632 "WindowModule.cs"
                        {
#line 1632 "WindowModule.cs"
                            csharp2cuda_temp_28 = 1;
#line 1632 "WindowModule.cs"
                        }
#line 1632 "WindowModule.cs"
                        else
#line 1632 "WindowModule.cs"
                        {
#line 1632 "WindowModule.cs"
                            csharp2cuda_temp_28 = 0;
#line 1632 "WindowModule.cs"
                        }
#line 1632 "WindowModule.cs"
                        int csharp2cuda_temp_29;
#line 1632 "WindowModule.cs"
                        if (((old_x) < (other_x)))
#line 1632 "WindowModule.cs"
                        {
#line 1632 "WindowModule.cs"
                            csharp2cuda_temp_29 = 1;
#line 1632 "WindowModule.cs"
                        }
#line 1632 "WindowModule.cs"
                        else
#line 1632 "WindowModule.cs"
                        {
#line 1632 "WindowModule.cs"
                            csharp2cuda_temp_29 = 0;
#line 1632 "WindowModule.cs"
                        }
#line 1632 "WindowModule.cs"
                        int csharp2cuda_temp_30;
#line 1632 "WindowModule.cs"
                        if (((old_y) > (other_y)))
#line 1632 "WindowModule.cs"
                        {
#line 1632 "WindowModule.cs"
                            csharp2cuda_temp_30 = 1;
#line 1632 "WindowModule.cs"
                        }
#line 1632 "WindowModule.cs"
                        else
#line 1632 "WindowModule.cs"
                        {
#line 1632 "WindowModule.cs"
                            csharp2cuda_temp_30 = 0;
#line 1632 "WindowModule.cs"
                        }
#line 1632 "WindowModule.cs"
                        int csharp2cuda_temp_31;
#line 1632 "WindowModule.cs"
                        if (((old_y) < (other_y)))
#line 1632 "WindowModule.cs"
                        {
#line 1632 "WindowModule.cs"
                            csharp2cuda_temp_31 = 1;
#line 1632 "WindowModule.cs"
                        }
#line 1632 "WindowModule.cs"
                        else
#line 1632 "WindowModule.cs"
                        {
#line 1632 "WindowModule.cs"
                            csharp2cuda_temp_31 = 0;
#line 1632 "WindowModule.cs"
                        }
#line 1632 "WindowModule.cs"
                        (*(csharp2cuda_temp_26) = csharp2cuda_i32_sub(csharp2cuda_temp_27, csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_28, csharp2cuda_temp_29), csharp2cuda_i32_sub(csharp2cuda_temp_30, csharp2cuda_temp_31))));
                        int* csharp2cuda_temp_32 = &(ties_a);
#line 1633 "WindowModule.cs"
                        int csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
#line 1633 "WindowModule.cs"
                        int csharp2cuda_temp_34;
#line 1633 "WindowModule.cs"
                        if (((old_x) == (other_x)))
#line 1633 "WindowModule.cs"
                        {
#line 1633 "WindowModule.cs"
                            csharp2cuda_temp_34 = 1;
#line 1633 "WindowModule.cs"
                        }
#line 1633 "WindowModule.cs"
                        else
#line 1633 "WindowModule.cs"
                        {
#line 1633 "WindowModule.cs"
                            csharp2cuda_temp_34 = 0;
#line 1633 "WindowModule.cs"
                        }
#line 1633 "WindowModule.cs"
                        (*(csharp2cuda_temp_32) = csharp2cuda_i32_sub(csharp2cuda_temp_33, csharp2cuda_temp_34));
                        int* csharp2cuda_temp_35 = &(ties_b);
#line 1634 "WindowModule.cs"
                        int csharp2cuda_temp_36 = *(csharp2cuda_temp_35);
#line 1634 "WindowModule.cs"
                        int csharp2cuda_temp_37;
#line 1634 "WindowModule.cs"
                        if (((old_y) == (other_y)))
#line 1634 "WindowModule.cs"
                        {
#line 1634 "WindowModule.cs"
                            csharp2cuda_temp_37 = 1;
#line 1634 "WindowModule.cs"
                        }
#line 1634 "WindowModule.cs"
                        else
#line 1634 "WindowModule.cs"
                        {
#line 1634 "WindowModule.cs"
                            csharp2cuda_temp_37 = 0;
#line 1634 "WindowModule.cs"
                        }
#line 1634 "WindowModule.cs"
                        (*(csharp2cuda_temp_35) = csharp2cuda_i32_sub(csharp2cuda_temp_36, csharp2cuda_temp_37));
#line 1629 "WindowModule.cs"
                    }
#line 1628 "WindowModule.cs"
                    int* csharp2cuda_temp_25 = &(distance);
#line 1628 "WindowModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 1628 "WindowModule.cs"
                }
#line 1628 "WindowModule.cs"
            }
#line 1625 "WindowModule.cs"
        }
#line 1613 "WindowModule.cs"
    }
#line 1638 "WindowModule.cs"
    int* csharp2cuda_temp_38 = change;
#line 1638 "WindowModule.cs"
    (*(csharp2cuda_temp_38) = sum);
    int* csharp2cuda_temp_39 = left_ties;
#line 1639 "WindowModule.cs"
    (*(csharp2cuda_temp_39) = ties_a);
    int* csharp2cuda_temp_40 = right_ties;
#line 1640 "WindowModule.cs"
    (*(csharp2cuda_temp_40) = ties_b);
#line 1593 "WindowModule.cs"
}

#line 1647 "WindowModule.cs"
__device__ void mathblocks_window_pair_count_rows(
    int source,
    const float* a,
    const float* b,
    int count,
    int width,
    float radius,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* shared_scratch,
    int thread,
    int threads,
    MathBlockSlot* output)
#line 1663 "WindowModule.cs"
{
    int lanes = blockDim.x;
    int lane = csharp2cuda_i32_rem(thread, lanes);
    int block = csharp2cuda_i32_div(thread, lanes);
    int blocks = csharp2cuda_i32_div(threads, lanes);
    long long rows_per_block = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(blocks))), ((long long)(1))), ((long long)(blocks)));
    long long first_row = csharp2cuda_i64_mul(((long long)(block)), rows_per_block);
    if (((first_row) >= (((long long)(count)))))
#line 1670 "WindowModule.cs"
    {
        return;
#line 1670 "WindowModule.cs"
    }
#line 1672 "WindowModule.cs"
    long long csharp2cuda_temp_0;
#line 1672 "WindowModule.cs"
    if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_block)))
#line 1672 "WindowModule.cs"
    {
#line 1672 "WindowModule.cs"
        csharp2cuda_temp_0 = ((long long)(count));
#line 1672 "WindowModule.cs"
    }
#line 1672 "WindowModule.cs"
    else
#line 1672 "WindowModule.cs"
    {
#line 1672 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_add(first_row, rows_per_block);
#line 1672 "WindowModule.cs"
    }
#line 1672 "WindowModule.cs"
    long long last_row = csharp2cuda_temp_0;
    int begin = csharp2cuda_i32_sub(csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_sub(width, 1));
    if (((begin) < (0)))
#line 1674 "WindowModule.cs"
    {
        int* csharp2cuda_temp_1 = &(begin);
#line 1675 "WindowModule.cs"
        (*(csharp2cuda_temp_1) = 0);
#line 1674 "WindowModule.cs"
    }
#line 1676 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1676 "WindowModule.cs"
    if (((source) == (30)))
#line 1676 "WindowModule.cs"
    {
#line 1676 "WindowModule.cs"
        csharp2cuda_temp_2 = 1;
#line 1676 "WindowModule.cs"
    }
#line 1676 "WindowModule.cs"
    else
#line 1676 "WindowModule.cs"
    {
#line 1676 "WindowModule.cs"
        csharp2cuda_temp_2 = 3;
#line 1676 "WindowModule.cs"
    }
#line 1676 "WindowModule.cs"
    int counters = csharp2cuda_temp_2;
    long long* shared = ((long long*)(shared_scratch));
    long long total = ((long long)(0));
    long long total_a = ((long long)(0));
    long long total_b = ((long long)(0));
    long long pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(width)), ((long long)(csharp2cuda_i32_sub(width, 1)))), ((long long)(2)));
    bool finite = true;
    {
#line 1683 "WindowModule.cs"
        int tile = begin;
#line 1683 "WindowModule.cs"
        while (true)
#line 1683 "WindowModule.cs"
        {
#line 1683 "WindowModule.cs"
            if (!(((tile) < (csharp2cuda_i32_from_bits(last_row)))))
#line 1683 "WindowModule.cs"
                break;
            {
                int row = csharp2cuda_i32_add(tile, lane);
                int change = 0;
                int change_a = 0;
                int change_b = 0;
                if (((row) < (csharp2cuda_i32_from_bits(last_row))))
#line 1689 "WindowModule.cs"
                {
                    int* csharp2cuda_temp_5 = &(change);
#line 1690 "WindowModule.cs"
                    int* csharp2cuda_temp_6 = &(change_a);
#line 1690 "WindowModule.cs"
                    int* csharp2cuda_temp_7 = &(change_b);
#line 1690 "WindowModule.cs"
                    mathblocks_window_pair_change(source, a, b, width, radius, begin, row, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 1689 "WindowModule.cs"
                }
#line 1691 "WindowModule.cs"
                long long* from = shared;
                long long* to = csharp2cuda_pointer_add(shared, csharp2cuda_i32_mul(counters, lanes));
                long long* csharp2cuda_temp_8 = &((from)[lane]);
#line 1693 "WindowModule.cs"
                (*(csharp2cuda_temp_8) = ((long long)(change)));
                if (((counters) == (3)))
                {
                    long long* csharp2cuda_temp_9 = &((from)[csharp2cuda_i32_add(lanes, lane)]);
#line 1696 "WindowModule.cs"
                    (*(csharp2cuda_temp_9) = ((long long)(change_a)));
                    long long* csharp2cuda_temp_10 = &((from)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, lanes), lane)]);
#line 1697 "WindowModule.cs"
                    (*(csharp2cuda_temp_10) = ((long long)(change_b)));
#line 1695 "WindowModule.cs"
                }
#line 1699 "WindowModule.cs"
                __syncthreads();
                {
#line 1700 "WindowModule.cs"
                    int offset = 1;
#line 1700 "WindowModule.cs"
                    while (true)
#line 1700 "WindowModule.cs"
                    {
#line 1700 "WindowModule.cs"
                        if (!(((offset) < (lanes))))
#line 1700 "WindowModule.cs"
                            break;
                        {
                            {
#line 1702 "WindowModule.cs"
                                int counter = 0;
#line 1702 "WindowModule.cs"
                                while (true)
#line 1702 "WindowModule.cs"
                                {
#line 1702 "WindowModule.cs"
                                    if (!(((counter) < (counters))))
#line 1702 "WindowModule.cs"
                                        break;
                                    {
                                        long long sum = (from)[csharp2cuda_i32_add(csharp2cuda_i32_mul(counter, lanes), lane)];
                                        if (((lane) >= (offset)))
#line 1705 "WindowModule.cs"
                                        {
                                            long long* csharp2cuda_temp_14 = &(sum);
#line 1706 "WindowModule.cs"
                                            long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 1706 "WindowModule.cs"
                                            long long csharp2cuda_temp_16 = (from)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(counter, lanes), lane), offset)];
#line 1706 "WindowModule.cs"
                                            (*(csharp2cuda_temp_14) = csharp2cuda_i64_add(csharp2cuda_temp_15, csharp2cuda_temp_16));
#line 1705 "WindowModule.cs"
                                        }
#line 1707 "WindowModule.cs"
                                        long long* csharp2cuda_temp_17 = &((to)[csharp2cuda_i32_add(csharp2cuda_i32_mul(counter, lanes), lane)]);
#line 1707 "WindowModule.cs"
                                        (*(csharp2cuda_temp_17) = sum);
#line 1703 "WindowModule.cs"
                                    }
#line 1702 "WindowModule.cs"
                                    int* csharp2cuda_temp_13 = &(counter);
#line 1702 "WindowModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 1702 "WindowModule.cs"
                                }
#line 1702 "WindowModule.cs"
                            }
#line 1709 "WindowModule.cs"
                            __syncthreads();
                            long long* swap = from;
                            long long** csharp2cuda_temp_18 = &(from);
#line 1711 "WindowModule.cs"
                            (*(csharp2cuda_temp_18) = to);
                            long long** csharp2cuda_temp_19 = &(to);
#line 1712 "WindowModule.cs"
                            (*(csharp2cuda_temp_19) = swap);
#line 1701 "WindowModule.cs"
                        }
#line 1700 "WindowModule.cs"
                        int* csharp2cuda_temp_11 = &(offset);
#line 1700 "WindowModule.cs"
                        int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 1700 "WindowModule.cs"
                        (*(csharp2cuda_temp_11) = csharp2cuda_i32_mul(csharp2cuda_temp_12, 2));
#line 1700 "WindowModule.cs"
                    }
#line 1700 "WindowModule.cs"
                }
#line 1714 "WindowModule.cs"
                long long csharp2cuda_temp_20 = (from)[lane];
#line 1714 "WindowModule.cs"
                long long here = csharp2cuda_i64_add(total, csharp2cuda_temp_20);
                long long here_a = ((long long)(0));
                long long here_b = ((long long)(0));
                long long* csharp2cuda_temp_21 = &(total);
#line 1717 "WindowModule.cs"
                long long csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
#line 1717 "WindowModule.cs"
                long long csharp2cuda_temp_23 = (from)[csharp2cuda_i32_sub(lanes, 1)];
#line 1717 "WindowModule.cs"
                (*(csharp2cuda_temp_21) = csharp2cuda_i64_add(csharp2cuda_temp_22, csharp2cuda_temp_23));
                if (((counters) == (3)))
                {
                    long long* csharp2cuda_temp_24 = &(here_a);
#line 1720 "WindowModule.cs"
                    long long csharp2cuda_temp_25 = (from)[csharp2cuda_i32_add(lanes, lane)];
#line 1720 "WindowModule.cs"
                    (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(total_a, csharp2cuda_temp_25));
                    long long* csharp2cuda_temp_26 = &(here_b);
#line 1721 "WindowModule.cs"
                    long long csharp2cuda_temp_27 = (from)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, lanes), lane)];
#line 1721 "WindowModule.cs"
                    (*(csharp2cuda_temp_26) = csharp2cuda_i64_add(total_b, csharp2cuda_temp_27));
                    long long* csharp2cuda_temp_28 = &(total_a);
#line 1722 "WindowModule.cs"
                    long long csharp2cuda_temp_29 = *(csharp2cuda_temp_28);
#line 1722 "WindowModule.cs"
                    long long csharp2cuda_temp_30 = (from)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, lanes), 1)];
#line 1722 "WindowModule.cs"
                    (*(csharp2cuda_temp_28) = csharp2cuda_i64_add(csharp2cuda_temp_29, csharp2cuda_temp_30));
                    long long* csharp2cuda_temp_31 = &(total_b);
#line 1723 "WindowModule.cs"
                    long long csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
#line 1723 "WindowModule.cs"
                    long long csharp2cuda_temp_33 = (from)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(3, lanes), 1)];
#line 1723 "WindowModule.cs"
                    (*(csharp2cuda_temp_31) = csharp2cuda_i64_add(csharp2cuda_temp_32, csharp2cuda_temp_33));
#line 1719 "WindowModule.cs"
                }
#line 1726 "WindowModule.cs"
                __syncthreads();
                bool csharp2cuda_temp_34;
#line 1727 "WindowModule.cs"
                if (!(((row) < (csharp2cuda_i32_from_bits(first_row)))))
#line 1727 "WindowModule.cs"
                {
#line 1727 "WindowModule.cs"
                    csharp2cuda_temp_34 = ((row) >= (csharp2cuda_i32_from_bits(last_row)));
#line 1727 "WindowModule.cs"
                }
#line 1727 "WindowModule.cs"
                else
#line 1727 "WindowModule.cs"
                {
#line 1727 "WindowModule.cs"
                    csharp2cuda_temp_34 = true;
#line 1727 "WindowModule.cs"
                }
#line 1727 "WindowModule.cs"
                if (csharp2cuda_temp_34)
#line 1727 "WindowModule.cs"
                {
                    goto csharp2cuda_for_continue_2;
#line 1727 "WindowModule.cs"
                }
#line 1729 "WindowModule.cs"
                bool* csharp2cuda_temp_35 = &(finite);
#line 1729 "WindowModule.cs"
                bool csharp2cuda_temp_36;
#line 1729 "WindowModule.cs"
                if (finite)
#line 1729 "WindowModule.cs"
                {
#line 1729 "WindowModule.cs"
                    float csharp2cuda_temp_37 = (a)[row];
#line 1729 "WindowModule.cs"
                    csharp2cuda_temp_36 = isfinite(csharp2cuda_temp_37);
#line 1729 "WindowModule.cs"
                }
#line 1729 "WindowModule.cs"
                else
#line 1729 "WindowModule.cs"
                {
#line 1729 "WindowModule.cs"
                    csharp2cuda_temp_36 = false;
#line 1729 "WindowModule.cs"
                }
#line 1729 "WindowModule.cs"
                bool csharp2cuda_temp_38;
#line 1729 "WindowModule.cs"
                if (csharp2cuda_temp_36)
#line 1729 "WindowModule.cs"
                {
#line 1729 "WindowModule.cs"
                    bool csharp2cuda_temp_39;
#line 1729 "WindowModule.cs"
                    if (!(((((void*)(b))) == (((void*)(nullptr))))))
#line 1729 "WindowModule.cs"
                    {
#line 1729 "WindowModule.cs"
                        float csharp2cuda_temp_40 = (b)[row];
#line 1729 "WindowModule.cs"
                        csharp2cuda_temp_39 = isfinite(csharp2cuda_temp_40);
#line 1729 "WindowModule.cs"
                    }
#line 1729 "WindowModule.cs"
                    else
#line 1729 "WindowModule.cs"
                    {
#line 1729 "WindowModule.cs"
                        csharp2cuda_temp_39 = true;
#line 1729 "WindowModule.cs"
                    }
#line 1729 "WindowModule.cs"
                    csharp2cuda_temp_38 = csharp2cuda_temp_39;
#line 1729 "WindowModule.cs"
                }
#line 1729 "WindowModule.cs"
                else
#line 1729 "WindowModule.cs"
                {
#line 1729 "WindowModule.cs"
                    csharp2cuda_temp_38 = false;
#line 1729 "WindowModule.cs"
                }
#line 1729 "WindowModule.cs"
                (*(csharp2cuda_temp_35) = csharp2cuda_temp_38);
                bool computed = false;
                float value = 0.0f;
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
                {
                    if (((source) == (30)))
                    {
                        bool* csharp2cuda_temp_41 = &(computed);
#line 1736 "WindowModule.cs"
                        (*(csharp2cuda_temp_41) = ((radius) >= (0.0f)));
                        float* csharp2cuda_temp_42 = &(value);
#line 1737 "WindowModule.cs"
                        float csharp2cuda_temp_43 = __fdiv_rn(((float)(csharp2cuda_i64_add(((long long)(width)), csharp2cuda_i64_mul(((long long)(2)), here)))), ((float)(csharp2cuda_i64_mul(((long long)(width)), ((long long)(width))))));
#line 1737 "WindowModule.cs"
                        (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
#line 1735 "WindowModule.cs"
                    }
#line 1734 "WindowModule.cs"
                    else
#line 1740 "WindowModule.cs"
                    {
                        float* csharp2cuda_temp_44 = &(value);
#line 1741 "WindowModule.cs"
                        float csharp2cuda_temp_45 = __fdiv_rn(((float)(here)), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_sub(pairs, here_b))), ((float)(csharp2cuda_i64_sub(pairs, here_a))))));
#line 1741 "WindowModule.cs"
                        (*(csharp2cuda_temp_44) = csharp2cuda_temp_45);
                        bool* csharp2cuda_temp_46 = &(computed);
#line 1742 "WindowModule.cs"
                        (*(csharp2cuda_temp_46) = isfinite(value));
#line 1740 "WindowModule.cs"
                    }
#line 1733 "WindowModule.cs"
                }
#line 1745 "WindowModule.cs"
                if (sibling)
#line 1745 "WindowModule.cs"
                {
                    int* csharp2cuda_temp_47 = &((boolean_result)[row]);
#line 1746 "WindowModule.cs"
                    (*(csharp2cuda_temp_47) = computed);
#line 1745 "WindowModule.cs"
                }
#line 1745 "WindowModule.cs"
                else
#line 1745 "WindowModule.cs"
                {
#line 1748 "WindowModule.cs"
                    float* csharp2cuda_temp_48 = &((result)[row]);
#line 1748 "WindowModule.cs"
                    float csharp2cuda_temp_49;
#line 1748 "WindowModule.cs"
                    if (computed)
#line 1748 "WindowModule.cs"
                    {
#line 1748 "WindowModule.cs"
                        csharp2cuda_temp_49 = value;
#line 1748 "WindowModule.cs"
                    }
#line 1748 "WindowModule.cs"
                    else
#line 1748 "WindowModule.cs"
                    {
#line 1748 "WindowModule.cs"
                        csharp2cuda_temp_49 = fill;
#line 1748 "WindowModule.cs"
                    }
#line 1748 "WindowModule.cs"
                    (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
#line 1745 "WindowModule.cs"
                }
#line 1684 "WindowModule.cs"
            }
#line 1683 "WindowModule.cs"
            csharp2cuda_for_continue_2:
#line 1683 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(tile);
#line 1683 "WindowModule.cs"
            int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 1683 "WindowModule.cs"
            (*(csharp2cuda_temp_3) = csharp2cuda_i32_add(csharp2cuda_temp_4, lanes));
#line 1683 "WindowModule.cs"
        }
#line 1683 "WindowModule.cs"
    }
#line 1750 "WindowModule.cs"
    if ((!(finite)))
#line 1750 "WindowModule.cs"
    {
        atomicExch(&((output)->valid), 0);
#line 1750 "WindowModule.cs"
    }
#line 1663 "WindowModule.cs"
}

#line 1767 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread)
#line 1769 "WindowModule.cs"
{
    if (((thread) != (0)))
#line 1770 "WindowModule.cs"
    {
        return;
#line 1770 "WindowModule.cs"
    }
#line 1772 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &((output)->scalar_value);
#line 1772 "WindowModule.cs"
    (*(csharp2cuda_temp_0) = 0.0f);
    int* csharp2cuda_temp_1 = &((output)->boolean_value);
#line 1773 "WindowModule.cs"
    (*(csharp2cuda_temp_1) = 0);
    int* csharp2cuda_temp_2 = &((output)->rows);
#line 1774 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 1774 "WindowModule.cs"
    if (valid)
#line 1774 "WindowModule.cs"
    {
#line 1774 "WindowModule.cs"
        csharp2cuda_temp_3 = count;
#line 1774 "WindowModule.cs"
    }
#line 1774 "WindowModule.cs"
    else
#line 1774 "WindowModule.cs"
    {
#line 1774 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
#line 1774 "WindowModule.cs"
    }
#line 1774 "WindowModule.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
    int* csharp2cuda_temp_4 = &((output)->count);
#line 1775 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 1775 "WindowModule.cs"
    if (valid)
#line 1775 "WindowModule.cs"
    {
#line 1775 "WindowModule.cs"
        csharp2cuda_temp_5 = count;
#line 1775 "WindowModule.cs"
    }
#line 1775 "WindowModule.cs"
    else
#line 1775 "WindowModule.cs"
    {
#line 1775 "WindowModule.cs"
        csharp2cuda_temp_5 = 0;
#line 1775 "WindowModule.cs"
    }
#line 1775 "WindowModule.cs"
    (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
    int* csharp2cuda_temp_6 = &((output)->valid);
#line 1776 "WindowModule.cs"
    (*(csharp2cuda_temp_6) = valid);
#line 1769 "WindowModule.cs"
}

#line 404 "WindowModule.cs"
__device__ int mathblocks_window_rank_count(float value, float member)
#line 406 "WindowModule.cs"
{
    int csharp2cuda_temp_0;
#line 407 "WindowModule.cs"
    if (((value) < (member)))
#line 407 "WindowModule.cs"
    {
#line 407 "WindowModule.cs"
        csharp2cuda_temp_0 = 2;
#line 407 "WindowModule.cs"
    }
#line 407 "WindowModule.cs"
    else
#line 407 "WindowModule.cs"
    {
#line 407 "WindowModule.cs"
        int csharp2cuda_temp_1;
#line 407 "WindowModule.cs"
        if (((value) == (member)))
#line 407 "WindowModule.cs"
        {
#line 407 "WindowModule.cs"
            csharp2cuda_temp_1 = 1;
#line 407 "WindowModule.cs"
        }
#line 407 "WindowModule.cs"
        else
#line 407 "WindowModule.cs"
        {
#line 407 "WindowModule.cs"
            csharp2cuda_temp_1 = 0;
#line 407 "WindowModule.cs"
        }
#line 407 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 407 "WindowModule.cs"
    }
#line 407 "WindowModule.cs"
    return csharp2cuda_temp_0;
#line 406 "WindowModule.cs"
}

#line 726 "WindowModule.cs"
__device__ bool mathblocks_window_relative_decline(
    const float* values,
    int count,
    float* value)
#line 731 "WindowModule.cs"
{
    if (((count) <= (0)))
#line 732 "WindowModule.cs"
    {
        return false;
#line 732 "WindowModule.cs"
    }
#line 734 "WindowModule.cs"
    float maximum = (values)[0];
    float lowest = maximum;
    float decline = 0.0f;
    {
#line 737 "WindowModule.cs"
        int index = 1;
#line 737 "WindowModule.cs"
        while (true)
#line 737 "WindowModule.cs"
        {
#line 737 "WindowModule.cs"
            if (!(((index) < (count))))
#line 737 "WindowModule.cs"
                break;
            {
                float current = (values)[index];
                if (((current) > (maximum)))
                {
                    bool csharp2cuda_temp_1;
#line 742 "WindowModule.cs"
                    if (((lowest) < (maximum)))
#line 742 "WindowModule.cs"
                    {
#line 742 "WindowModule.cs"
                        csharp2cuda_temp_1 = ((maximum) > (0.0f));
#line 742 "WindowModule.cs"
                    }
#line 742 "WindowModule.cs"
                    else
#line 742 "WindowModule.cs"
                    {
#line 742 "WindowModule.cs"
                        csharp2cuda_temp_1 = false;
#line 742 "WindowModule.cs"
                    }
#line 742 "WindowModule.cs"
                    if (csharp2cuda_temp_1)
                    {
                        float candidate = __fdiv_rn(__fsub_rn(maximum, lowest), maximum);
                        if (((candidate) > (decline)))
#line 745 "WindowModule.cs"
                        {
                            float* csharp2cuda_temp_2 = &(decline);
#line 746 "WindowModule.cs"
                            (*(csharp2cuda_temp_2) = candidate);
#line 745 "WindowModule.cs"
                        }
#line 743 "WindowModule.cs"
                    }
#line 748 "WindowModule.cs"
                    float* csharp2cuda_temp_3 = &(maximum);
#line 748 "WindowModule.cs"
                    (*(csharp2cuda_temp_3) = current);
                    float* csharp2cuda_temp_4 = &(lowest);
#line 749 "WindowModule.cs"
                    (*(csharp2cuda_temp_4) = current);
                    if (((current) == (0.0f)))
#line 750 "WindowModule.cs"
                    {
                        return false;
#line 750 "WindowModule.cs"
                    }
#line 741 "WindowModule.cs"
                }
#line 740 "WindowModule.cs"
                else
#line 754 "WindowModule.cs"
                {
                    if (((current) < (lowest)))
#line 755 "WindowModule.cs"
                    {
                        float* csharp2cuda_temp_5 = &(lowest);
#line 756 "WindowModule.cs"
                        (*(csharp2cuda_temp_5) = current);
#line 755 "WindowModule.cs"
                    }
#line 757 "WindowModule.cs"
                    bool csharp2cuda_temp_6;
#line 757 "WindowModule.cs"
                    if (((maximum) == (0.0f)))
#line 757 "WindowModule.cs"
                    {
#line 757 "WindowModule.cs"
                        bool csharp2cuda_temp_7;
#line 757 "WindowModule.cs"
                        if (!(((current) == (0.0f))))
#line 757 "WindowModule.cs"
                        {
#line 757 "WindowModule.cs"
                            csharp2cuda_temp_7 = ((__float_as_int(maximum)) >= (0));
#line 757 "WindowModule.cs"
                        }
#line 757 "WindowModule.cs"
                        else
#line 757 "WindowModule.cs"
                        {
#line 757 "WindowModule.cs"
                            csharp2cuda_temp_7 = true;
#line 757 "WindowModule.cs"
                        }
#line 757 "WindowModule.cs"
                        csharp2cuda_temp_6 = csharp2cuda_temp_7;
#line 757 "WindowModule.cs"
                    }
#line 757 "WindowModule.cs"
                    else
#line 757 "WindowModule.cs"
                    {
#line 757 "WindowModule.cs"
                        csharp2cuda_temp_6 = false;
#line 757 "WindowModule.cs"
                    }
#line 757 "WindowModule.cs"
                    if (csharp2cuda_temp_6)
#line 757 "WindowModule.cs"
                    {
                        return false;
#line 757 "WindowModule.cs"
                    }
#line 754 "WindowModule.cs"
                }
#line 738 "WindowModule.cs"
            }
#line 737 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 737 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 737 "WindowModule.cs"
        }
#line 737 "WindowModule.cs"
    }
#line 761 "WindowModule.cs"
    bool csharp2cuda_temp_8;
#line 761 "WindowModule.cs"
    if (((lowest) < (maximum)))
#line 761 "WindowModule.cs"
    {
#line 761 "WindowModule.cs"
        csharp2cuda_temp_8 = ((maximum) > (0.0f));
#line 761 "WindowModule.cs"
    }
#line 761 "WindowModule.cs"
    else
#line 761 "WindowModule.cs"
    {
#line 761 "WindowModule.cs"
        csharp2cuda_temp_8 = false;
#line 761 "WindowModule.cs"
    }
#line 761 "WindowModule.cs"
    if (csharp2cuda_temp_8)
    {
        float candidate = __fdiv_rn(__fsub_rn(maximum, lowest), maximum);
        if (((candidate) > (decline)))
#line 764 "WindowModule.cs"
        {
            float* csharp2cuda_temp_9 = &(decline);
#line 765 "WindowModule.cs"
            (*(csharp2cuda_temp_9) = candidate);
#line 764 "WindowModule.cs"
        }
#line 762 "WindowModule.cs"
    }
#line 767 "WindowModule.cs"
    float* csharp2cuda_temp_10 = value;
#line 767 "WindowModule.cs"
    (*(csharp2cuda_temp_10) = decline);
    return isfinite(decline);
#line 731 "WindowModule.cs"
}

#line 1244 "WindowModule.cs"
__device__ void mathblocks_window_rolling_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1250 "WindowModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 1252 "WindowModule.cs"
    if (((input_count) > (0)))
#line 1252 "WindowModule.cs"
    {
#line 1252 "WindowModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 1252 "WindowModule.cs"
    }
#line 1252 "WindowModule.cs"
    else
#line 1252 "WindowModule.cs"
    {
#line 1252 "WindowModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 1252 "WindowModule.cs"
    }
#line 1252 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 1253 "WindowModule.cs"
    if (((input_count) > (1)))
#line 1253 "WindowModule.cs"
    {
#line 1253 "WindowModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 1253 "WindowModule.cs"
    }
#line 1253 "WindowModule.cs"
    else
#line 1253 "WindowModule.cs"
    {
#line 1253 "WindowModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 1253 "WindowModule.cs"
    }
#line 1253 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    MathBlockSlot* csharp2cuda_temp_2;
#line 1254 "WindowModule.cs"
    if (((input_count) > (2)))
#line 1254 "WindowModule.cs"
    {
#line 1254 "WindowModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
#line 1254 "WindowModule.cs"
    }
#line 1254 "WindowModule.cs"
    else
#line 1254 "WindowModule.cs"
    {
#line 1254 "WindowModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
#line 1254 "WindowModule.cs"
    }
#line 1254 "WindowModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
#line 1257 "WindowModule.cs"
        (*(csharp2cuda_temp_3) = 0.0f);
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
#line 1258 "WindowModule.cs"
        (*(csharp2cuda_temp_4) = 0);
        int* csharp2cuda_temp_5 = &((output)->rows);
#line 1259 "WindowModule.cs"
        (*(csharp2cuda_temp_5) = 0);
        int* csharp2cuda_temp_6 = &((output)->count);
#line 1260 "WindowModule.cs"
        (*(csharp2cuda_temp_6) = 0);
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 1261 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 1261 "WindowModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
#line 1261 "WindowModule.cs"
        {
#line 1261 "WindowModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
#line 1261 "WindowModule.cs"
        }
#line 1261 "WindowModule.cs"
        else
#line 1261 "WindowModule.cs"
        {
#line 1261 "WindowModule.cs"
            csharp2cuda_temp_8 = true;
#line 1261 "WindowModule.cs"
        }
#line 1261 "WindowModule.cs"
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
        if (((((void*)(second))) != (((void*)(nullptr)))))
#line 1262 "WindowModule.cs"
        {
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 1263 "WindowModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 1263 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 1263 "WindowModule.cs"
            if (csharp2cuda_temp_10)
#line 1263 "WindowModule.cs"
            {
#line 1263 "WindowModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
#line 1263 "WindowModule.cs"
            }
#line 1263 "WindowModule.cs"
            else
#line 1263 "WindowModule.cs"
            {
#line 1263 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
#line 1263 "WindowModule.cs"
            }
#line 1263 "WindowModule.cs"
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
#line 1262 "WindowModule.cs"
        }
#line 1264 "WindowModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
#line 1264 "WindowModule.cs"
        {
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 1265 "WindowModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 1265 "WindowModule.cs"
            bool csharp2cuda_temp_14;
#line 1265 "WindowModule.cs"
            if (csharp2cuda_temp_13)
#line 1265 "WindowModule.cs"
            {
#line 1265 "WindowModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
#line 1265 "WindowModule.cs"
            }
#line 1265 "WindowModule.cs"
            else
#line 1265 "WindowModule.cs"
            {
#line 1265 "WindowModule.cs"
                csharp2cuda_temp_14 = false;
#line 1265 "WindowModule.cs"
            }
#line 1265 "WindowModule.cs"
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
#line 1264 "WindowModule.cs"
        }
#line 1256 "WindowModule.cs"
    }
#line 1267 "WindowModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_15 = (output)->valid;
#line 1268 "WindowModule.cs"
    if ((!(csharp2cuda_temp_15)))
#line 1268 "WindowModule.cs"
    {
        return;
#line 1268 "WindowModule.cs"
    }
#line 1270 "WindowModule.cs"
    int width = 0;
    float csharp2cuda_temp_16;
#line 1271 "WindowModule.cs"
    if (((opcode) == (5)))
#line 1271 "WindowModule.cs"
    {
#line 1271 "WindowModule.cs"
        csharp2cuda_temp_16 = 0.5f;
#line 1271 "WindowModule.cs"
    }
#line 1271 "WindowModule.cs"
    else
#line 1271 "WindowModule.cs"
    {
#line 1271 "WindowModule.cs"
        csharp2cuda_temp_16 = (third)->scalar_value;
#line 1271 "WindowModule.cs"
    }
#line 1271 "WindowModule.cs"
    float probability = csharp2cuda_temp_16;
    float csharp2cuda_temp_17 = (second)->scalar_value;
#line 1272 "WindowModule.cs"
    int* csharp2cuda_temp_18 = &(width);
#line 1272 "WindowModule.cs"
    bool csharp2cuda_temp_19 = mathblocks_sequence_positive_integer(csharp2cuda_temp_17, csharp2cuda_temp_18);
#line 1272 "WindowModule.cs"
    bool csharp2cuda_temp_20;
#line 1272 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_19))))
#line 1272 "WindowModule.cs"
    {
#line 1272 "WindowModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 1272 "WindowModule.cs"
        csharp2cuda_temp_20 = ((width) > (csharp2cuda_temp_21));
#line 1272 "WindowModule.cs"
    }
#line 1272 "WindowModule.cs"
    else
#line 1272 "WindowModule.cs"
    {
#line 1272 "WindowModule.cs"
        csharp2cuda_temp_20 = true;
#line 1272 "WindowModule.cs"
    }
#line 1272 "WindowModule.cs"
    bool csharp2cuda_temp_22;
#line 1272 "WindowModule.cs"
    if (!(csharp2cuda_temp_20))
#line 1272 "WindowModule.cs"
    {
        bool csharp2cuda_temp_23;
#line 1273 "WindowModule.cs"
        if (((probability) >= (0.0f)))
#line 1273 "WindowModule.cs"
        {
#line 1273 "WindowModule.cs"
            csharp2cuda_temp_23 = ((probability) <= (1.0f));
#line 1273 "WindowModule.cs"
        }
#line 1273 "WindowModule.cs"
        else
#line 1273 "WindowModule.cs"
        {
#line 1273 "WindowModule.cs"
            csharp2cuda_temp_23 = false;
#line 1273 "WindowModule.cs"
        }
#line 1272 "WindowModule.cs"
        csharp2cuda_temp_22 = (!(csharp2cuda_temp_23));
#line 1272 "WindowModule.cs"
    }
#line 1272 "WindowModule.cs"
    else
#line 1272 "WindowModule.cs"
    {
#line 1272 "WindowModule.cs"
        csharp2cuda_temp_22 = true;
#line 1272 "WindowModule.cs"
    }
#line 1272 "WindowModule.cs"
    bool csharp2cuda_temp_24;
#line 1272 "WindowModule.cs"
    if (!(csharp2cuda_temp_22))
#line 1272 "WindowModule.cs"
    {
        unsigned long long csharp2cuda_temp_25 = (output)->scratch_pointer;
#line 1272 "WindowModule.cs"
        csharp2cuda_temp_24 = ((csharp2cuda_temp_25) == (((unsigned long long)(0))));
#line 1272 "WindowModule.cs"
    }
#line 1272 "WindowModule.cs"
    else
#line 1272 "WindowModule.cs"
    {
#line 1272 "WindowModule.cs"
        csharp2cuda_temp_24 = true;
#line 1272 "WindowModule.cs"
    }
#line 1272 "WindowModule.cs"
    if (csharp2cuda_temp_24)
#line 1274 "WindowModule.cs"
    {
        if (((thread) == (0)))
#line 1275 "WindowModule.cs"
        {
            int* csharp2cuda_temp_26 = &((output)->valid);
#line 1276 "WindowModule.cs"
            (*(csharp2cuda_temp_26) = 0);
#line 1275 "WindowModule.cs"
        }
#line 1277 "WindowModule.cs"
        return;
#line 1274 "WindowModule.cs"
    }
#line 1279 "WindowModule.cs"
    int csharp2cuda_temp_27 = (first)->count;
#line 1279 "WindowModule.cs"
    int rows = csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_27, width), 1);
    bool fits = mathblocks_result_fits(output, ((long long)(rows)));
    if (((thread) == (0)))
    {
        int* csharp2cuda_temp_28 = &((output)->rows);
#line 1283 "WindowModule.cs"
        (*(csharp2cuda_temp_28) = rows);
        int* csharp2cuda_temp_29 = &((output)->count);
#line 1284 "WindowModule.cs"
        (*(csharp2cuda_temp_29) = rows);
        if ((!(fits)))
#line 1285 "WindowModule.cs"
        {
            int* csharp2cuda_temp_30 = &((output)->valid);
#line 1286 "WindowModule.cs"
            (*(csharp2cuda_temp_30) = 0);
#line 1285 "WindowModule.cs"
        }
#line 1282 "WindowModule.cs"
    }
#line 1288 "WindowModule.cs"
    if ((!(fits)))
#line 1288 "WindowModule.cs"
    {
        return;
#line 1288 "WindowModule.cs"
    }
#line 1290 "WindowModule.cs"
    __syncthreads();
    int csharp2cuda_temp_31;
#line 1291 "WindowModule.cs"
    if (((blockDim.x) < (128)))
#line 1291 "WindowModule.cs"
    {
#line 1291 "WindowModule.cs"
        csharp2cuda_temp_31 = blockDim.x;
#line 1291 "WindowModule.cs"
    }
#line 1291 "WindowModule.cs"
    else
#line 1291 "WindowModule.cs"
    {
#line 1291 "WindowModule.cs"
        csharp2cuda_temp_31 = 128;
#line 1291 "WindowModule.cs"
    }
#line 1291 "WindowModule.cs"
    int lanes = csharp2cuda_temp_31;
#line 1294 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_32 = (first)->data_pointer;
    int csharp2cuda_temp_33 = (first)->count;
#line 1300 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_34 = (output)->data_pointer;
#line 1302 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_35 = (output)->scratch_pointer;
#line 1292 "WindowModule.cs"
    mathblocks_window_order_rows(48, ((float*)(csharp2cuda_temp_32)), csharp2cuda_temp_33, width, probability, 0.0f, false, ((float*)(csharp2cuda_temp_34)), ((int*)(nullptr)), ((unsigned char*)(csharp2cuda_temp_35)), thread, lanes, 0, 1, true, ((int*)(nullptr)), 0, output);
#line 1250 "WindowModule.cs"
}

#line 1803 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase)
#line 1813 "WindowModule.cs"
{
    bool masked = ((opcode) >= (csharp2cuda_i32_mul(2, 59)));
    int csharp2cuda_temp_0 = csharp2cuda_i32_rem(opcode, 2);
#line 1815 "WindowModule.cs"
    bool sibling = ((csharp2cuda_temp_0) != (0));
    int csharp2cuda_temp_1;
#line 1816 "WindowModule.cs"
    if (masked)
#line 1816 "WindowModule.cs"
    {
#line 1816 "WindowModule.cs"
        int csharp2cuda_temp_2 = csharp2cuda_i32_div(opcode, 2);
#line 1816 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_sub(csharp2cuda_temp_2, 59);
#line 1816 "WindowModule.cs"
    }
#line 1816 "WindowModule.cs"
    else
#line 1816 "WindowModule.cs"
    {
#line 1816 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_div(opcode, 2);
#line 1816 "WindowModule.cs"
    }
#line 1816 "WindowModule.cs"
    int source = csharp2cuda_temp_1;
    int arity = mathblocks_window_source_arity(source);
    int series = mathblocks_window_series_count(source);
    bool csharp2cuda_temp_3;
#line 1819 "WindowModule.cs"
    if (masked)
#line 1819 "WindowModule.cs"
    {
        bool csharp2cuda_temp_4;
#line 1820 "WindowModule.cs"
        if (cs2cuda_Supprocom_MathBlocks_MathBlockWindowSource_HasMaskedForm_eb97d4e41efd1800(source))
#line 1820 "WindowModule.cs"
        {
#line 1820 "WindowModule.cs"
            int csharp2cuda_temp_5;
#line 1820 "WindowModule.cs"
            if (sibling)
#line 1820 "WindowModule.cs"
            {
#line 1820 "WindowModule.cs"
                csharp2cuda_temp_5 = 3;
#line 1820 "WindowModule.cs"
            }
#line 1820 "WindowModule.cs"
            else
#line 1820 "WindowModule.cs"
            {
#line 1820 "WindowModule.cs"
                csharp2cuda_temp_5 = 4;
#line 1820 "WindowModule.cs"
            }
#line 1820 "WindowModule.cs"
            csharp2cuda_temp_4 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_5)));
#line 1820 "WindowModule.cs"
        }
#line 1820 "WindowModule.cs"
        else
#line 1820 "WindowModule.cs"
        {
#line 1820 "WindowModule.cs"
            csharp2cuda_temp_4 = false;
#line 1820 "WindowModule.cs"
        }
#line 1819 "WindowModule.cs"
        csharp2cuda_temp_3 = csharp2cuda_temp_4;
#line 1819 "WindowModule.cs"
    }
#line 1819 "WindowModule.cs"
    else
#line 1819 "WindowModule.cs"
    {
#line 1821 "WindowModule.cs"
        bool csharp2cuda_temp_6;
#line 1821 "WindowModule.cs"
        if (((opcode) >= (0)))
#line 1821 "WindowModule.cs"
        {
#line 1821 "WindowModule.cs"
            csharp2cuda_temp_6 = ((source) < (59));
#line 1821 "WindowModule.cs"
        }
#line 1821 "WindowModule.cs"
        else
#line 1821 "WindowModule.cs"
        {
#line 1821 "WindowModule.cs"
            csharp2cuda_temp_6 = false;
#line 1821 "WindowModule.cs"
        }
#line 1821 "WindowModule.cs"
        bool csharp2cuda_temp_7;
#line 1821 "WindowModule.cs"
        if (csharp2cuda_temp_6)
#line 1821 "WindowModule.cs"
        {
#line 1821 "WindowModule.cs"
            int csharp2cuda_temp_8;
#line 1821 "WindowModule.cs"
            if (sibling)
#line 1821 "WindowModule.cs"
            {
#line 1821 "WindowModule.cs"
                csharp2cuda_temp_8 = 1;
#line 1821 "WindowModule.cs"
            }
#line 1821 "WindowModule.cs"
            else
#line 1821 "WindowModule.cs"
            {
#line 1821 "WindowModule.cs"
                csharp2cuda_temp_8 = 2;
#line 1821 "WindowModule.cs"
            }
#line 1821 "WindowModule.cs"
            csharp2cuda_temp_7 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_8)));
#line 1821 "WindowModule.cs"
        }
#line 1821 "WindowModule.cs"
        else
#line 1821 "WindowModule.cs"
        {
#line 1821 "WindowModule.cs"
            csharp2cuda_temp_7 = false;
#line 1821 "WindowModule.cs"
        }
#line 1819 "WindowModule.cs"
        csharp2cuda_temp_3 = csharp2cuda_temp_7;
#line 1819 "WindowModule.cs"
    }
#line 1819 "WindowModule.cs"
    bool valid = csharp2cuda_temp_3;
#line 1822 "WindowModule.cs"
    {
#line 1822 "WindowModule.cs"
        int index = 0;
#line 1822 "WindowModule.cs"
        while (true)
#line 1822 "WindowModule.cs"
        {
#line 1822 "WindowModule.cs"
            bool csharp2cuda_temp_10;
#line 1822 "WindowModule.cs"
            if (valid)
#line 1822 "WindowModule.cs"
            {
#line 1822 "WindowModule.cs"
                csharp2cuda_temp_10 = ((index) < (input_count));
#line 1822 "WindowModule.cs"
            }
#line 1822 "WindowModule.cs"
            else
#line 1822 "WindowModule.cs"
            {
#line 1822 "WindowModule.cs"
                csharp2cuda_temp_10 = false;
#line 1822 "WindowModule.cs"
            }
#line 1822 "WindowModule.cs"
            if (!(csharp2cuda_temp_10))
#line 1822 "WindowModule.cs"
                break;
            MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 1823 "WindowModule.cs"
            bool csharp2cuda_temp_12;
#line 1823 "WindowModule.cs"
            if (!(((((void*)(csharp2cuda_temp_11))) == (((void*)(nullptr))))))
#line 1823 "WindowModule.cs"
            {
#line 1823 "WindowModule.cs"
                MathBlockSlot* csharp2cuda_temp_13 = (inputs)[index];
#line 1823 "WindowModule.cs"
                bool csharp2cuda_temp_14 = (csharp2cuda_temp_13)->valid;
#line 1823 "WindowModule.cs"
                csharp2cuda_temp_12 = (!(csharp2cuda_temp_14));
#line 1823 "WindowModule.cs"
            }
#line 1823 "WindowModule.cs"
            else
#line 1823 "WindowModule.cs"
            {
#line 1823 "WindowModule.cs"
                csharp2cuda_temp_12 = true;
#line 1823 "WindowModule.cs"
            }
#line 1823 "WindowModule.cs"
            if (csharp2cuda_temp_12)
#line 1823 "WindowModule.cs"
            {
                bool* csharp2cuda_temp_15 = &(valid);
#line 1824 "WindowModule.cs"
                (*(csharp2cuda_temp_15) = false);
#line 1823 "WindowModule.cs"
            }
#line 1822 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(index);
#line 1822 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 1822 "WindowModule.cs"
        }
#line 1822 "WindowModule.cs"
    }
#line 1828 "WindowModule.cs"
    bool csharp2cuda_temp_16;
#line 1828 "WindowModule.cs"
    if (valid)
#line 1828 "WindowModule.cs"
    {
#line 1828 "WindowModule.cs"
        csharp2cuda_temp_16 = ((arity) > (series));
#line 1828 "WindowModule.cs"
    }
#line 1828 "WindowModule.cs"
    else
#line 1828 "WindowModule.cs"
    {
#line 1828 "WindowModule.cs"
        csharp2cuda_temp_16 = false;
#line 1828 "WindowModule.cs"
    }
#line 1828 "WindowModule.cs"
    bool csharp2cuda_temp_17;
#line 1828 "WindowModule.cs"
    if (csharp2cuda_temp_16)
#line 1828 "WindowModule.cs"
    {
#line 1828 "WindowModule.cs"
        int csharp2cuda_temp_18;
#line 1828 "WindowModule.cs"
        if (masked)
#line 1828 "WindowModule.cs"
        {
#line 1828 "WindowModule.cs"
            csharp2cuda_temp_18 = csharp2cuda_i32_add(series, 1);
#line 1828 "WindowModule.cs"
        }
#line 1828 "WindowModule.cs"
        else
#line 1828 "WindowModule.cs"
        {
#line 1828 "WindowModule.cs"
            csharp2cuda_temp_18 = series;
#line 1828 "WindowModule.cs"
        }
#line 1828 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_19 = (inputs)[csharp2cuda_temp_18];
#line 1828 "WindowModule.cs"
        float csharp2cuda_temp_20 = (csharp2cuda_temp_19)->scalar_value;
#line 1828 "WindowModule.cs"
        csharp2cuda_temp_17 = (!(isfinite(csharp2cuda_temp_20)));
#line 1828 "WindowModule.cs"
    }
#line 1828 "WindowModule.cs"
    else
#line 1828 "WindowModule.cs"
    {
#line 1828 "WindowModule.cs"
        csharp2cuda_temp_17 = false;
#line 1828 "WindowModule.cs"
    }
#line 1828 "WindowModule.cs"
    if (csharp2cuda_temp_17)
#line 1828 "WindowModule.cs"
    {
        bool* csharp2cuda_temp_21 = &(valid);
#line 1829 "WindowModule.cs"
        (*(csharp2cuda_temp_21) = false);
#line 1828 "WindowModule.cs"
    }
#line 1830 "WindowModule.cs"
    bool csharp2cuda_temp_22;
#line 1830 "WindowModule.cs"
    if (valid)
#line 1830 "WindowModule.cs"
    {
#line 1830 "WindowModule.cs"
        csharp2cuda_temp_22 = (!(sibling));
#line 1830 "WindowModule.cs"
    }
#line 1830 "WindowModule.cs"
    else
#line 1830 "WindowModule.cs"
    {
#line 1830 "WindowModule.cs"
        csharp2cuda_temp_22 = false;
#line 1830 "WindowModule.cs"
    }
#line 1830 "WindowModule.cs"
    bool csharp2cuda_temp_23;
#line 1830 "WindowModule.cs"
    if (csharp2cuda_temp_22)
#line 1830 "WindowModule.cs"
    {
#line 1830 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_24 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 1830 "WindowModule.cs"
        float csharp2cuda_temp_25 = (csharp2cuda_temp_24)->scalar_value;
#line 1830 "WindowModule.cs"
        csharp2cuda_temp_23 = (!(isfinite(csharp2cuda_temp_25)));
#line 1830 "WindowModule.cs"
    }
#line 1830 "WindowModule.cs"
    else
#line 1830 "WindowModule.cs"
    {
#line 1830 "WindowModule.cs"
        csharp2cuda_temp_23 = false;
#line 1830 "WindowModule.cs"
    }
#line 1830 "WindowModule.cs"
    if (csharp2cuda_temp_23)
#line 1830 "WindowModule.cs"
    {
        bool* csharp2cuda_temp_26 = &(valid);
#line 1831 "WindowModule.cs"
        (*(csharp2cuda_temp_26) = false);
#line 1830 "WindowModule.cs"
    }
#line 1832 "WindowModule.cs"
    if ((!(valid)))
    {
        if (((phase) != (2)))
#line 1834 "WindowModule.cs"
        {
            mathblocks_window_publish(output, false, 0, thread);
#line 1834 "WindowModule.cs"
        }
#line 1836 "WindowModule.cs"
        return;
#line 1833 "WindowModule.cs"
    }
#line 1839 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_27;
#line 1839 "WindowModule.cs"
    if (((input_count) > (0)))
#line 1839 "WindowModule.cs"
    {
#line 1839 "WindowModule.cs"
        csharp2cuda_temp_27 = (inputs)[0];
#line 1839 "WindowModule.cs"
    }
#line 1839 "WindowModule.cs"
    else
#line 1839 "WindowModule.cs"
    {
#line 1839 "WindowModule.cs"
        csharp2cuda_temp_27 = ((MathBlockSlot*)(nullptr));
#line 1839 "WindowModule.cs"
    }
#line 1839 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_27;
    MathBlockSlot* csharp2cuda_temp_28;
#line 1840 "WindowModule.cs"
    if (((series) > (1)))
#line 1840 "WindowModule.cs"
    {
#line 1840 "WindowModule.cs"
        csharp2cuda_temp_28 = (inputs)[1];
#line 1840 "WindowModule.cs"
    }
#line 1840 "WindowModule.cs"
    else
#line 1840 "WindowModule.cs"
    {
#line 1840 "WindowModule.cs"
        csharp2cuda_temp_28 = ((MathBlockSlot*)(nullptr));
#line 1840 "WindowModule.cs"
    }
#line 1840 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_28;
    MathBlockSlot* csharp2cuda_temp_29;
#line 1841 "WindowModule.cs"
    if (masked)
#line 1841 "WindowModule.cs"
    {
#line 1841 "WindowModule.cs"
        csharp2cuda_temp_29 = (inputs)[series];
#line 1841 "WindowModule.cs"
    }
#line 1841 "WindowModule.cs"
    else
#line 1841 "WindowModule.cs"
    {
#line 1841 "WindowModule.cs"
        csharp2cuda_temp_29 = ((MathBlockSlot*)(nullptr));
#line 1841 "WindowModule.cs"
    }
#line 1841 "WindowModule.cs"
    const MathBlockSlot* presence = csharp2cuda_temp_29;
    int csharp2cuda_temp_30;
#line 1842 "WindowModule.cs"
    if (masked)
#line 1842 "WindowModule.cs"
    {
#line 1842 "WindowModule.cs"
        csharp2cuda_temp_30 = csharp2cuda_i32_add(series, 1);
#line 1842 "WindowModule.cs"
    }
#line 1842 "WindowModule.cs"
    else
#line 1842 "WindowModule.cs"
    {
#line 1842 "WindowModule.cs"
        csharp2cuda_temp_30 = series;
#line 1842 "WindowModule.cs"
    }
#line 1842 "WindowModule.cs"
    int parameter_base = csharp2cuda_temp_30;
    MathBlockSlot* csharp2cuda_temp_31;
#line 1843 "WindowModule.cs"
    if (((arity) > (series)))
#line 1843 "WindowModule.cs"
    {
#line 1843 "WindowModule.cs"
        csharp2cuda_temp_31 = (inputs)[parameter_base];
#line 1843 "WindowModule.cs"
    }
#line 1843 "WindowModule.cs"
    else
#line 1843 "WindowModule.cs"
    {
#line 1843 "WindowModule.cs"
        csharp2cuda_temp_31 = ((MathBlockSlot*)(nullptr));
#line 1843 "WindowModule.cs"
    }
#line 1843 "WindowModule.cs"
    const MathBlockSlot* first_parameter = csharp2cuda_temp_31;
    MathBlockSlot* csharp2cuda_temp_32;
#line 1844 "WindowModule.cs"
    if (((arity) > (csharp2cuda_i32_add(series, 1))))
#line 1844 "WindowModule.cs"
    {
#line 1844 "WindowModule.cs"
        csharp2cuda_temp_32 = (inputs)[csharp2cuda_i32_add(parameter_base, 1)];
#line 1844 "WindowModule.cs"
    }
#line 1844 "WindowModule.cs"
    else
#line 1844 "WindowModule.cs"
    {
#line 1844 "WindowModule.cs"
        csharp2cuda_temp_32 = ((MathBlockSlot*)(nullptr));
#line 1844 "WindowModule.cs"
    }
#line 1844 "WindowModule.cs"
    const MathBlockSlot* second_parameter = csharp2cuda_temp_32;
    int csharp2cuda_temp_33;
#line 1845 "WindowModule.cs"
    if (masked)
#line 1845 "WindowModule.cs"
    {
#line 1845 "WindowModule.cs"
        csharp2cuda_temp_33 = csharp2cuda_i32_add(arity, 1);
#line 1845 "WindowModule.cs"
    }
#line 1845 "WindowModule.cs"
    else
#line 1845 "WindowModule.cs"
    {
#line 1845 "WindowModule.cs"
        csharp2cuda_temp_33 = arity;
#line 1845 "WindowModule.cs"
    }
#line 1845 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_34 = (inputs)[csharp2cuda_temp_33];
#line 1845 "WindowModule.cs"
    const MathBlockSlot* width_input = csharp2cuda_temp_34;
    MathBlockSlot* csharp2cuda_temp_35;
#line 1846 "WindowModule.cs"
    if (masked)
#line 1846 "WindowModule.cs"
    {
#line 1846 "WindowModule.cs"
        csharp2cuda_temp_35 = (inputs)[csharp2cuda_i32_add(arity, 2)];
#line 1846 "WindowModule.cs"
    }
#line 1846 "WindowModule.cs"
    else
#line 1846 "WindowModule.cs"
    {
#line 1846 "WindowModule.cs"
        csharp2cuda_temp_35 = ((MathBlockSlot*)(nullptr));
#line 1846 "WindowModule.cs"
    }
#line 1846 "WindowModule.cs"
    const MathBlockSlot* missing_input = csharp2cuda_temp_35;
    MathBlockSlot* csharp2cuda_temp_36;
#line 1847 "WindowModule.cs"
    if (sibling)
#line 1847 "WindowModule.cs"
    {
#line 1847 "WindowModule.cs"
        csharp2cuda_temp_36 = ((MathBlockSlot*)(nullptr));
#line 1847 "WindowModule.cs"
    }
#line 1847 "WindowModule.cs"
    else
#line 1847 "WindowModule.cs"
    {
#line 1847 "WindowModule.cs"
        int csharp2cuda_temp_37;
#line 1847 "WindowModule.cs"
        if (masked)
#line 1847 "WindowModule.cs"
        {
#line 1847 "WindowModule.cs"
            csharp2cuda_temp_37 = csharp2cuda_i32_add(arity, 3);
#line 1847 "WindowModule.cs"
        }
#line 1847 "WindowModule.cs"
        else
#line 1847 "WindowModule.cs"
        {
#line 1847 "WindowModule.cs"
            csharp2cuda_temp_37 = csharp2cuda_i32_add(arity, 1);
#line 1847 "WindowModule.cs"
        }
#line 1847 "WindowModule.cs"
        csharp2cuda_temp_36 = (inputs)[csharp2cuda_temp_37];
#line 1847 "WindowModule.cs"
    }
#line 1847 "WindowModule.cs"
    const MathBlockSlot* fill_input = csharp2cuda_temp_36;
    int count = (first)->count;
    int width = 0;
    bool csharp2cuda_temp_38;
#line 1850 "WindowModule.cs"
    if (((((void*)(second))) != (((void*)(nullptr)))))
#line 1850 "WindowModule.cs"
    {
#line 1850 "WindowModule.cs"
        int csharp2cuda_temp_39 = (second)->count;
#line 1850 "WindowModule.cs"
        csharp2cuda_temp_38 = ((csharp2cuda_temp_39) != (count));
#line 1850 "WindowModule.cs"
    }
#line 1850 "WindowModule.cs"
    else
#line 1850 "WindowModule.cs"
    {
#line 1850 "WindowModule.cs"
        csharp2cuda_temp_38 = false;
#line 1850 "WindowModule.cs"
    }
#line 1850 "WindowModule.cs"
    bool csharp2cuda_temp_40;
#line 1850 "WindowModule.cs"
    if (!(csharp2cuda_temp_38))
#line 1850 "WindowModule.cs"
    {
#line 1850 "WindowModule.cs"
        bool csharp2cuda_temp_41;
#line 1850 "WindowModule.cs"
        if (((((void*)(presence))) != (((void*)(nullptr)))))
#line 1850 "WindowModule.cs"
        {
#line 1850 "WindowModule.cs"
            int csharp2cuda_temp_42 = (presence)->count;
#line 1850 "WindowModule.cs"
            csharp2cuda_temp_41 = ((csharp2cuda_temp_42) != (count));
#line 1850 "WindowModule.cs"
        }
#line 1850 "WindowModule.cs"
        else
#line 1850 "WindowModule.cs"
        {
#line 1850 "WindowModule.cs"
            csharp2cuda_temp_41 = false;
#line 1850 "WindowModule.cs"
        }
#line 1850 "WindowModule.cs"
        csharp2cuda_temp_40 = csharp2cuda_temp_41;
#line 1850 "WindowModule.cs"
    }
#line 1850 "WindowModule.cs"
    else
#line 1850 "WindowModule.cs"
    {
#line 1850 "WindowModule.cs"
        csharp2cuda_temp_40 = true;
#line 1850 "WindowModule.cs"
    }
#line 1850 "WindowModule.cs"
    if (csharp2cuda_temp_40)
#line 1850 "WindowModule.cs"
    {
        bool* csharp2cuda_temp_43 = &(valid);
#line 1851 "WindowModule.cs"
        (*(csharp2cuda_temp_43) = false);
#line 1850 "WindowModule.cs"
    }
#line 1852 "WindowModule.cs"
    float csharp2cuda_temp_44 = (width_input)->scalar_value;
#line 1852 "WindowModule.cs"
    int* csharp2cuda_temp_45 = &(width);
#line 1852 "WindowModule.cs"
    bool csharp2cuda_temp_46 = mathblocks_sequence_positive_integer(csharp2cuda_temp_44, csharp2cuda_temp_45);
#line 1852 "WindowModule.cs"
    bool csharp2cuda_temp_47;
#line 1852 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_46))))
#line 1852 "WindowModule.cs"
    {
#line 1852 "WindowModule.cs"
        csharp2cuda_temp_47 = ((width) > (count));
#line 1852 "WindowModule.cs"
    }
#line 1852 "WindowModule.cs"
    else
#line 1852 "WindowModule.cs"
    {
#line 1852 "WindowModule.cs"
        csharp2cuda_temp_47 = true;
#line 1852 "WindowModule.cs"
    }
#line 1852 "WindowModule.cs"
    if (csharp2cuda_temp_47)
#line 1852 "WindowModule.cs"
    {
        bool* csharp2cuda_temp_48 = &(valid);
#line 1853 "WindowModule.cs"
        (*(csharp2cuda_temp_48) = false);
#line 1852 "WindowModule.cs"
    }
#line 1854 "WindowModule.cs"
    float csharp2cuda_temp_49;
#line 1854 "WindowModule.cs"
    if (masked)
#line 1854 "WindowModule.cs"
    {
#line 1854 "WindowModule.cs"
        csharp2cuda_temp_49 = (missing_input)->scalar_value;
#line 1854 "WindowModule.cs"
    }
#line 1854 "WindowModule.cs"
    else
#line 1854 "WindowModule.cs"
    {
#line 1854 "WindowModule.cs"
        csharp2cuda_temp_49 = 0.0f;
#line 1854 "WindowModule.cs"
    }
#line 1854 "WindowModule.cs"
    float missing_value = csharp2cuda_temp_49;
    bool csharp2cuda_temp_50;
#line 1855 "WindowModule.cs"
    if (masked)
#line 1855 "WindowModule.cs"
    {
#line 1855 "WindowModule.cs"
        bool csharp2cuda_temp_51;
#line 1855 "WindowModule.cs"
        if (!((!(((missing_value) >= (0.0f))))))
#line 1855 "WindowModule.cs"
        {
#line 1855 "WindowModule.cs"
            csharp2cuda_temp_51 = (!(((missing_value) < (((float)(width))))));
#line 1855 "WindowModule.cs"
        }
#line 1855 "WindowModule.cs"
        else
#line 1855 "WindowModule.cs"
        {
#line 1855 "WindowModule.cs"
            csharp2cuda_temp_51 = true;
#line 1855 "WindowModule.cs"
        }
#line 1855 "WindowModule.cs"
        bool csharp2cuda_temp_52;
#line 1855 "WindowModule.cs"
        if (!(csharp2cuda_temp_51))
#line 1855 "WindowModule.cs"
        {
#line 1855 "WindowModule.cs"
            csharp2cuda_temp_52 = ((missing_value) != (truncf(missing_value)));
#line 1855 "WindowModule.cs"
        }
#line 1855 "WindowModule.cs"
        else
#line 1855 "WindowModule.cs"
        {
#line 1855 "WindowModule.cs"
            csharp2cuda_temp_52 = true;
#line 1855 "WindowModule.cs"
        }
#line 1855 "WindowModule.cs"
        csharp2cuda_temp_50 = csharp2cuda_temp_52;
#line 1855 "WindowModule.cs"
    }
#line 1855 "WindowModule.cs"
    else
#line 1855 "WindowModule.cs"
    {
#line 1855 "WindowModule.cs"
        csharp2cuda_temp_50 = false;
#line 1855 "WindowModule.cs"
    }
#line 1855 "WindowModule.cs"
    if (csharp2cuda_temp_50)
#line 1855 "WindowModule.cs"
    {
        bool* csharp2cuda_temp_53 = &(valid);
#line 1856 "WindowModule.cs"
        (*(csharp2cuda_temp_53) = false);
#line 1855 "WindowModule.cs"
    }
#line 1857 "WindowModule.cs"
    bool csharp2cuda_temp_54 = mathblocks_result_fits(output, ((long long)(count)));
#line 1857 "WindowModule.cs"
    if ((!(csharp2cuda_temp_54)))
#line 1857 "WindowModule.cs"
    {
        bool* csharp2cuda_temp_55 = &(valid);
#line 1858 "WindowModule.cs"
        (*(csharp2cuda_temp_55) = false);
#line 1857 "WindowModule.cs"
    }
#line 1859 "WindowModule.cs"
    bool order = mathblocks_window_is_order(source);
    bool terms = mathblocks_window_has_terms(source);
    long long required = ((long long)(0));
    if (valid)
#line 1862 "WindowModule.cs"
    {
        long long* csharp2cuda_temp_56 = &(required);
#line 1863 "WindowModule.cs"
        long long csharp2cuda_temp_57;
#line 1863 "WindowModule.cs"
        if (order)
#line 1863 "WindowModule.cs"
        {
            long long csharp2cuda_temp_58 = ((long long)(width));
#line 1863 "WindowModule.cs"
            csharp2cuda_temp_57 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_ScratchValues_c0017f4fb8193d2b(((long long)(count)), csharp2cuda_temp_58, blockDim.x);
#line 1863 "WindowModule.cs"
        }
#line 1863 "WindowModule.cs"
        else
#line 1863 "WindowModule.cs"
        {
#line 1865 "WindowModule.cs"
            bool csharp2cuda_temp_59;
#line 1865 "WindowModule.cs"
            if (!(terms))
#line 1865 "WindowModule.cs"
            {
#line 1865 "WindowModule.cs"
                csharp2cuda_temp_59 = masked;
#line 1865 "WindowModule.cs"
            }
#line 1865 "WindowModule.cs"
            else
#line 1865 "WindowModule.cs"
            {
#line 1865 "WindowModule.cs"
                csharp2cuda_temp_59 = true;
#line 1865 "WindowModule.cs"
            }
#line 1865 "WindowModule.cs"
            long long csharp2cuda_temp_60;
#line 1865 "WindowModule.cs"
            if (csharp2cuda_temp_59)
#line 1865 "WindowModule.cs"
            {
#line 1867 "WindowModule.cs"
                int csharp2cuda_temp_61;
#line 1867 "WindowModule.cs"
                if (terms)
#line 1867 "WindowModule.cs"
                {
#line 1867 "WindowModule.cs"
                    csharp2cuda_temp_61 = 1;
#line 1867 "WindowModule.cs"
                }
#line 1867 "WindowModule.cs"
                else
#line 1867 "WindowModule.cs"
                {
#line 1867 "WindowModule.cs"
                    csharp2cuda_temp_61 = series;
#line 1867 "WindowModule.cs"
                }
#line 1867 "WindowModule.cs"
                long long csharp2cuda_temp_62 = ((long long)(width));
#line 1865 "WindowModule.cs"
                csharp2cuda_temp_60 = cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_ScratchValues_c0017f4fb8193d2b(((long long)(count)), csharp2cuda_temp_62, csharp2cuda_temp_61, (!(terms)), blockDim.x);
#line 1865 "WindowModule.cs"
            }
#line 1865 "WindowModule.cs"
            else
#line 1865 "WindowModule.cs"
            {
#line 1865 "WindowModule.cs"
                csharp2cuda_temp_60 = mathblocks_window_scratch_count(source, width);
#line 1865 "WindowModule.cs"
            }
#line 1863 "WindowModule.cs"
            csharp2cuda_temp_57 = csharp2cuda_temp_60;
#line 1863 "WindowModule.cs"
        }
#line 1863 "WindowModule.cs"
        (*(csharp2cuda_temp_56) = csharp2cuda_temp_57);
#line 1862 "WindowModule.cs"
    }
#line 1869 "WindowModule.cs"
    long long csharp2cuda_temp_63;
#line 1869 "WindowModule.cs"
    if (((scratch_capacity) < (0)))
#line 1869 "WindowModule.cs"
    {
#line 1869 "WindowModule.cs"
        csharp2cuda_temp_63 = required;
#line 1869 "WindowModule.cs"
    }
#line 1869 "WindowModule.cs"
    else
#line 1869 "WindowModule.cs"
    {
#line 1869 "WindowModule.cs"
        csharp2cuda_temp_63 = ((long long)(scratch_capacity));
#line 1869 "WindowModule.cs"
    }
#line 1869 "WindowModule.cs"
    long long capacity = csharp2cuda_temp_63;
    bool csharp2cuda_temp_64;
#line 1870 "WindowModule.cs"
    if (!(((required) > (capacity))))
#line 1870 "WindowModule.cs"
    {
#line 1870 "WindowModule.cs"
        bool csharp2cuda_temp_65;
#line 1870 "WindowModule.cs"
        if (((required) > (((long long)(0)))))
#line 1870 "WindowModule.cs"
        {
#line 1870 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_66 = (output)->scratch_pointer;
#line 1870 "WindowModule.cs"
            csharp2cuda_temp_65 = ((csharp2cuda_temp_66) == (((unsigned long long)(0))));
#line 1870 "WindowModule.cs"
        }
#line 1870 "WindowModule.cs"
        else
#line 1870 "WindowModule.cs"
        {
#line 1870 "WindowModule.cs"
            csharp2cuda_temp_65 = false;
#line 1870 "WindowModule.cs"
        }
#line 1870 "WindowModule.cs"
        csharp2cuda_temp_64 = csharp2cuda_temp_65;
#line 1870 "WindowModule.cs"
    }
#line 1870 "WindowModule.cs"
    else
#line 1870 "WindowModule.cs"
    {
#line 1870 "WindowModule.cs"
        csharp2cuda_temp_64 = true;
#line 1870 "WindowModule.cs"
    }
#line 1870 "WindowModule.cs"
    if (csharp2cuda_temp_64)
#line 1870 "WindowModule.cs"
    {
        bool* csharp2cuda_temp_67 = &(valid);
#line 1871 "WindowModule.cs"
        (*(csharp2cuda_temp_67) = false);
#line 1870 "WindowModule.cs"
    }
#line 1872 "WindowModule.cs"
    if (((phase) != (2)))
#line 1872 "WindowModule.cs"
    {
        mathblocks_window_publish(output, valid, count, thread);
#line 1872 "WindowModule.cs"
    }
#line 1874 "WindowModule.cs"
    if ((!(valid)))
#line 1874 "WindowModule.cs"
    {
        return;
#line 1874 "WindowModule.cs"
    }
#line 1876 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_68 = (first)->data_pointer;
#line 1876 "WindowModule.cs"
    float* a = ((float*)(csharp2cuda_temp_68));
    float* csharp2cuda_temp_69;
#line 1877 "WindowModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 1877 "WindowModule.cs"
    {
#line 1877 "WindowModule.cs"
        csharp2cuda_temp_69 = ((float*)(nullptr));
#line 1877 "WindowModule.cs"
    }
#line 1877 "WindowModule.cs"
    else
#line 1877 "WindowModule.cs"
    {
#line 1877 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_70 = (second)->data_pointer;
#line 1877 "WindowModule.cs"
        csharp2cuda_temp_69 = ((float*)(csharp2cuda_temp_70));
#line 1877 "WindowModule.cs"
    }
#line 1877 "WindowModule.cs"
    float* b = csharp2cuda_temp_69;
    int* csharp2cuda_temp_71;
#line 1878 "WindowModule.cs"
    if (((((void*)(presence))) == (((void*)(nullptr)))))
#line 1878 "WindowModule.cs"
    {
#line 1878 "WindowModule.cs"
        csharp2cuda_temp_71 = ((int*)(nullptr));
#line 1878 "WindowModule.cs"
    }
#line 1878 "WindowModule.cs"
    else
#line 1878 "WindowModule.cs"
    {
#line 1878 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_72 = (presence)->data_pointer;
#line 1878 "WindowModule.cs"
        csharp2cuda_temp_71 = ((int*)(csharp2cuda_temp_72));
#line 1878 "WindowModule.cs"
    }
#line 1878 "WindowModule.cs"
    int* present = csharp2cuda_temp_71;
    if (((phase) == (1)))
#line 1879 "WindowModule.cs"
    {
        return;
#line 1879 "WindowModule.cs"
    }
#line 1883 "WindowModule.cs"
    if (((phase) == (0)))
#line 1883 "WindowModule.cs"
    {
        __syncthreads();
#line 1883 "WindowModule.cs"
    }
#line 1886 "WindowModule.cs"
    int missing = csharp2cuda_f64_to_i32(missing_value);
    float csharp2cuda_temp_73;
#line 1887 "WindowModule.cs"
    if (sibling)
#line 1887 "WindowModule.cs"
    {
#line 1887 "WindowModule.cs"
        csharp2cuda_temp_73 = 0.0f;
#line 1887 "WindowModule.cs"
    }
#line 1887 "WindowModule.cs"
    else
#line 1887 "WindowModule.cs"
    {
#line 1887 "WindowModule.cs"
        csharp2cuda_temp_73 = (fill_input)->scalar_value;
#line 1887 "WindowModule.cs"
    }
#line 1887 "WindowModule.cs"
    float fill = csharp2cuda_temp_73;
    unsigned long long csharp2cuda_temp_74 = (first)->data_pointer;
#line 1888 "WindowModule.cs"
    int* flags = ((int*)(csharp2cuda_temp_74));
    unsigned long long csharp2cuda_temp_75 = (output)->data_pointer;
#line 1889 "WindowModule.cs"
    float* result = ((float*)(csharp2cuda_temp_75));
    unsigned long long csharp2cuda_temp_76 = (output)->data_pointer;
#line 1890 "WindowModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_76));
    unsigned long long csharp2cuda_temp_77 = (output)->scratch_pointer;
#line 1891 "WindowModule.cs"
    float* scratch = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_77)), csharp2cuda_i64_mul(((long long)(thread)), capacity));
    if (order)
    {
        int lanes = blockDim.x;
        int block = csharp2cuda_i32_div(thread, lanes);
#line 1901 "WindowModule.cs"
        float csharp2cuda_temp_78;
#line 1901 "WindowModule.cs"
        if (((source) == (48)))
#line 1901 "WindowModule.cs"
        {
#line 1901 "WindowModule.cs"
            csharp2cuda_temp_78 = (first_parameter)->scalar_value;
#line 1901 "WindowModule.cs"
        }
#line 1901 "WindowModule.cs"
        else
#line 1901 "WindowModule.cs"
        {
#line 1901 "WindowModule.cs"
            csharp2cuda_temp_78 = 0.5f;
#line 1901 "WindowModule.cs"
        }
#line 1906 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_79 = (output)->scratch_pointer;
        int csharp2cuda_temp_80 = csharp2cuda_i32_rem(thread, lanes);
#line 1910 "WindowModule.cs"
        int csharp2cuda_temp_81 = csharp2cuda_i32_div(threads, lanes);
#line 1896 "WindowModule.cs"
        mathblocks_window_order_rows(source, a, count, width, csharp2cuda_temp_78, fill, sibling, result, boolean_result, csharp2cuda_pointer_add(((unsigned char*)(csharp2cuda_temp_79)), csharp2cuda_i32_from_bits(csharp2cuda_i64_mul(csharp2cuda_i64_mul(csharp2cuda_i64_mul(((long long)(block)), ((long long)(lanes))), capacity), ((long long)(4))))), csharp2cuda_temp_80, lanes, block, csharp2cuda_temp_81, false, present, missing, output);
#line 1915 "WindowModule.cs"
        return;
#line 1893 "WindowModule.cs"
    }
#line 1917 "WindowModule.cs"
    bool csharp2cuda_temp_82;
#line 1917 "WindowModule.cs"
    if (!(terms))
#line 1917 "WindowModule.cs"
    {
#line 1917 "WindowModule.cs"
        csharp2cuda_temp_82 = masked;
#line 1917 "WindowModule.cs"
    }
#line 1917 "WindowModule.cs"
    else
#line 1917 "WindowModule.cs"
    {
#line 1917 "WindowModule.cs"
        csharp2cuda_temp_82 = true;
#line 1917 "WindowModule.cs"
    }
#line 1917 "WindowModule.cs"
    if (csharp2cuda_temp_82)
    {
#line 1931 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_83 = (output)->scratch_pointer;
#line 1919 "WindowModule.cs"
        mathblocks_window_tile_rows(source, a, b, present, count, width, missing, first_parameter, second_parameter, thread, threads, ((float*)(csharp2cuda_temp_83)), capacity, fill, sibling, result, boolean_result, output);
#line 1938 "WindowModule.cs"
        return;
#line 1918 "WindowModule.cs"
    }
#line 1940 "WindowModule.cs"
    bool csharp2cuda_temp_84;
#line 1940 "WindowModule.cs"
    if ((!(masked)))
#line 1940 "WindowModule.cs"
    {
#line 1940 "WindowModule.cs"
        bool csharp2cuda_temp_85;
#line 1940 "WindowModule.cs"
        if (!(((source) == (4))))
#line 1940 "WindowModule.cs"
        {
#line 1940 "WindowModule.cs"
            csharp2cuda_temp_85 = ((source) == (30));
#line 1940 "WindowModule.cs"
        }
#line 1940 "WindowModule.cs"
        else
#line 1940 "WindowModule.cs"
        {
#line 1940 "WindowModule.cs"
            csharp2cuda_temp_85 = true;
#line 1940 "WindowModule.cs"
        }
#line 1940 "WindowModule.cs"
        csharp2cuda_temp_84 = csharp2cuda_temp_85;
#line 1940 "WindowModule.cs"
    }
#line 1940 "WindowModule.cs"
    else
#line 1940 "WindowModule.cs"
    {
#line 1940 "WindowModule.cs"
        csharp2cuda_temp_84 = false;
#line 1940 "WindowModule.cs"
    }
#line 1940 "WindowModule.cs"
    if (csharp2cuda_temp_84)
    {
#line 1948 "WindowModule.cs"
        float csharp2cuda_temp_86;
#line 1948 "WindowModule.cs"
        if (((source) == (30)))
#line 1948 "WindowModule.cs"
        {
#line 1948 "WindowModule.cs"
            csharp2cuda_temp_86 = (first_parameter)->scalar_value;
#line 1948 "WindowModule.cs"
        }
#line 1948 "WindowModule.cs"
        else
#line 1948 "WindowModule.cs"
        {
#line 1948 "WindowModule.cs"
            csharp2cuda_temp_86 = 0.0f;
#line 1948 "WindowModule.cs"
        }
#line 1947 "WindowModule.cs"
        int csharp2cuda_temp_87 = width;
#line 1953 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_88 = (output)->scratch_pointer;
#line 1953 "WindowModule.cs"
        float* csharp2cuda_temp_89 = ((float*)(csharp2cuda_temp_88));
#line 1953 "WindowModule.cs"
        int csharp2cuda_temp_90 = csharp2cuda_i32_rem(thread, blockDim.x);
#line 1942 "WindowModule.cs"
        mathblocks_window_pair_count_rows(source, a, b, count, csharp2cuda_temp_87, csharp2cuda_temp_86, fill, sibling, result, boolean_result, csharp2cuda_pointer_add(csharp2cuda_temp_89, csharp2cuda_i32_mul(csharp2cuda_i32_sub(thread, csharp2cuda_temp_90), csharp2cuda_i32_from_bits(capacity))), thread, threads, output);
#line 1957 "WindowModule.cs"
        return;
#line 1941 "WindowModule.cs"
    }
#line 1959 "WindowModule.cs"
    bool csharp2cuda_temp_91;
#line 1959 "WindowModule.cs"
    if ((!(masked)))
#line 1959 "WindowModule.cs"
    {
#line 1959 "WindowModule.cs"
        csharp2cuda_temp_91 = ((source) == (22));
#line 1959 "WindowModule.cs"
    }
#line 1959 "WindowModule.cs"
    else
#line 1959 "WindowModule.cs"
    {
#line 1959 "WindowModule.cs"
        csharp2cuda_temp_91 = false;
#line 1959 "WindowModule.cs"
    }
#line 1959 "WindowModule.cs"
    if (csharp2cuda_temp_91)
    {
#line 1962 "WindowModule.cs"
        long long share = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
        long long begin = csharp2cuda_i64_mul(((long long)(thread)), share);
        if (((begin) >= (((long long)(count)))))
#line 1964 "WindowModule.cs"
        {
            return;
#line 1964 "WindowModule.cs"
        }
#line 1966 "WindowModule.cs"
        long long csharp2cuda_temp_92;
#line 1966 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), begin)) < (share)))
#line 1966 "WindowModule.cs"
        {
#line 1966 "WindowModule.cs"
            csharp2cuda_temp_92 = ((long long)(count));
#line 1966 "WindowModule.cs"
        }
#line 1966 "WindowModule.cs"
        else
#line 1966 "WindowModule.cs"
        {
#line 1966 "WindowModule.cs"
            csharp2cuda_temp_92 = csharp2cuda_i64_add(begin, share);
#line 1966 "WindowModule.cs"
        }
#line 1966 "WindowModule.cs"
        long long stop = csharp2cuda_temp_92;
        mathblocks_window_theil_sen_rows(a, b, width, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), fill, sibling, result, boolean_result);
#line 1969 "WindowModule.cs"
        mathblocks_window_clear_owned(a, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), output);
        mathblocks_window_clear_owned(b, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), output);
        return;
#line 1960 "WindowModule.cs"
    }
#line 1973 "WindowModule.cs"
    bool csharp2cuda_temp_93;
#line 1973 "WindowModule.cs"
    if ((!(masked)))
#line 1973 "WindowModule.cs"
    {
#line 1973 "WindowModule.cs"
        bool csharp2cuda_temp_94;
#line 1973 "WindowModule.cs"
        if (!(((source) == (2))))
#line 1973 "WindowModule.cs"
        {
#line 1973 "WindowModule.cs"
            csharp2cuda_temp_94 = ((source) == (21));
#line 1973 "WindowModule.cs"
        }
#line 1973 "WindowModule.cs"
        else
#line 1973 "WindowModule.cs"
        {
#line 1973 "WindowModule.cs"
            csharp2cuda_temp_94 = true;
#line 1973 "WindowModule.cs"
        }
#line 1973 "WindowModule.cs"
        csharp2cuda_temp_93 = csharp2cuda_temp_94;
#line 1973 "WindowModule.cs"
    }
#line 1973 "WindowModule.cs"
    else
#line 1973 "WindowModule.cs"
    {
#line 1973 "WindowModule.cs"
        csharp2cuda_temp_93 = false;
#line 1973 "WindowModule.cs"
    }
#line 1973 "WindowModule.cs"
    if (csharp2cuda_temp_93)
    {
#line 1977 "WindowModule.cs"
        int lanes = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Lanes_ece008f7a8a29314(blockDim.x);
        int lane = csharp2cuda_i32_rem(thread, lanes);
        int windows = csharp2cuda_i32_div(threads, lanes);
        long long share = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(windows))), ((long long)(1))), ((long long)(windows)));
        int csharp2cuda_temp_95 = csharp2cuda_i32_div(thread, lanes);
#line 1981 "WindowModule.cs"
        long long begin = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_95)), share);
        if (((begin) >= (((long long)(count)))))
#line 1982 "WindowModule.cs"
        {
            return;
#line 1982 "WindowModule.cs"
        }
#line 1984 "WindowModule.cs"
        long long csharp2cuda_temp_96;
#line 1984 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), begin)) < (share)))
#line 1984 "WindowModule.cs"
        {
#line 1984 "WindowModule.cs"
            csharp2cuda_temp_96 = ((long long)(count));
#line 1984 "WindowModule.cs"
        }
#line 1984 "WindowModule.cs"
        else
#line 1984 "WindowModule.cs"
        {
#line 1984 "WindowModule.cs"
            csharp2cuda_temp_96 = csharp2cuda_i64_add(begin, share);
#line 1984 "WindowModule.cs"
        }
#line 1984 "WindowModule.cs"
        long long stop = csharp2cuda_temp_96;
        float* state = csharp2cuda_pointer_sub(scratch, csharp2cuda_i64_mul(((long long)(lane)), capacity));
        if (((source) == (2)))
#line 1986 "WindowModule.cs"
        {
            mathblocks_window_distance_rows(a, b, width, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), fill, sibling, result, boolean_result, ((unsigned int*)(state)), lane, lanes);
#line 1986 "WindowModule.cs"
        }
#line 1986 "WindowModule.cs"
        else
#line 1986 "WindowModule.cs"
        {
#line 1990 "WindowModule.cs"
            mathblocks_window_spearman_rows(a, b, width, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), fill, sibling, result, boolean_result, ((int*)(state)), lane, lanes);
#line 1986 "WindowModule.cs"
        }
#line 1992 "WindowModule.cs"
        if (((lane) == (0)))
        {
            mathblocks_window_clear_owned(a, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), output);
            mathblocks_window_clear_owned(b, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), output);
#line 1993 "WindowModule.cs"
        }
#line 1997 "WindowModule.cs"
        return;
#line 1974 "WindowModule.cs"
    }
#line 1999 "WindowModule.cs"
    bool csharp2cuda_temp_97;
#line 1999 "WindowModule.cs"
    if ((!(masked)))
#line 1999 "WindowModule.cs"
    {
#line 1999 "WindowModule.cs"
        csharp2cuda_temp_97 = ((source) >= (53));
#line 1999 "WindowModule.cs"
    }
#line 1999 "WindowModule.cs"
    else
#line 1999 "WindowModule.cs"
    {
#line 1999 "WindowModule.cs"
        csharp2cuda_temp_97 = false;
#line 1999 "WindowModule.cs"
    }
#line 1999 "WindowModule.cs"
    if (csharp2cuda_temp_97)
    {
        mathblocks_window_accurate_rows(source, a, count, width, fill, sibling, result, boolean_result, thread, threads, output);
#line 2013 "WindowModule.cs"
        return;
#line 2000 "WindowModule.cs"
    }
#line 2015 "WindowModule.cs"
    bool finite = true;
    {
#line 2016 "WindowModule.cs"
        int end = thread;
#line 2016 "WindowModule.cs"
        while (true)
#line 2016 "WindowModule.cs"
        {
#line 2016 "WindowModule.cs"
            if (!(((end) < (count))))
#line 2016 "WindowModule.cs"
                break;
            {
                bool row_valid = false;
                float value = 0.0f;
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
                {
                    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
                    float* window_a = csharp2cuda_pointer_add(a, start);
                    bool* csharp2cuda_temp_100 = &(row_valid);
#line 2027 "WindowModule.cs"
                    float* csharp2cuda_temp_101;
#line 2027 "WindowModule.cs"
                    if (((((void*)(b))) == (((void*)(nullptr)))))
#line 2027 "WindowModule.cs"
                    {
#line 2027 "WindowModule.cs"
                        csharp2cuda_temp_101 = window_a;
#line 2027 "WindowModule.cs"
                    }
#line 2027 "WindowModule.cs"
                    else
#line 2027 "WindowModule.cs"
                    {
#line 2027 "WindowModule.cs"
                        csharp2cuda_temp_101 = csharp2cuda_pointer_add(b, start);
#line 2027 "WindowModule.cs"
                    }
#line 2033 "WindowModule.cs"
                    float* csharp2cuda_temp_102 = &(value);
#line 2024 "WindowModule.cs"
                    bool csharp2cuda_temp_103 = mathblocks_window_value(source, window_a, csharp2cuda_temp_101, csharp2cuda_pointer_add(flags, start), width, first_parameter, second_parameter, scratch, csharp2cuda_temp_102);
#line 2024 "WindowModule.cs"
                    (*(csharp2cuda_temp_100) = csharp2cuda_temp_103);
#line 2021 "WindowModule.cs"
                }
#line 2036 "WindowModule.cs"
                bool* csharp2cuda_temp_104 = &(finite);
#line 2036 "WindowModule.cs"
                bool csharp2cuda_temp_105;
#line 2036 "WindowModule.cs"
                if (finite)
#line 2036 "WindowModule.cs"
                {
#line 2036 "WindowModule.cs"
                    bool csharp2cuda_temp_106;
#line 2036 "WindowModule.cs"
                    if (!(((source) == (25))))
#line 2036 "WindowModule.cs"
                    {
#line 2036 "WindowModule.cs"
                        float csharp2cuda_temp_107 = (a)[end];
#line 2036 "WindowModule.cs"
                        csharp2cuda_temp_106 = isfinite(csharp2cuda_temp_107);
#line 2036 "WindowModule.cs"
                    }
#line 2036 "WindowModule.cs"
                    else
#line 2036 "WindowModule.cs"
                    {
#line 2036 "WindowModule.cs"
                        csharp2cuda_temp_106 = true;
#line 2036 "WindowModule.cs"
                    }
#line 2036 "WindowModule.cs"
                    csharp2cuda_temp_105 = csharp2cuda_temp_106;
#line 2036 "WindowModule.cs"
                }
#line 2036 "WindowModule.cs"
                else
#line 2036 "WindowModule.cs"
                {
#line 2036 "WindowModule.cs"
                    csharp2cuda_temp_105 = false;
#line 2036 "WindowModule.cs"
                }
#line 2036 "WindowModule.cs"
                bool csharp2cuda_temp_108;
#line 2036 "WindowModule.cs"
                if (csharp2cuda_temp_105)
#line 2036 "WindowModule.cs"
                {
#line 2036 "WindowModule.cs"
                    bool csharp2cuda_temp_109;
#line 2036 "WindowModule.cs"
                    if (!(((((void*)(b))) == (((void*)(nullptr))))))
#line 2036 "WindowModule.cs"
                    {
#line 2036 "WindowModule.cs"
                        float csharp2cuda_temp_110 = (b)[end];
#line 2036 "WindowModule.cs"
                        csharp2cuda_temp_109 = isfinite(csharp2cuda_temp_110);
#line 2036 "WindowModule.cs"
                    }
#line 2036 "WindowModule.cs"
                    else
#line 2036 "WindowModule.cs"
                    {
#line 2036 "WindowModule.cs"
                        csharp2cuda_temp_109 = true;
#line 2036 "WindowModule.cs"
                    }
#line 2036 "WindowModule.cs"
                    csharp2cuda_temp_108 = csharp2cuda_temp_109;
#line 2036 "WindowModule.cs"
                }
#line 2036 "WindowModule.cs"
                else
#line 2036 "WindowModule.cs"
                {
#line 2036 "WindowModule.cs"
                    csharp2cuda_temp_108 = false;
#line 2036 "WindowModule.cs"
                }
#line 2036 "WindowModule.cs"
                (*(csharp2cuda_temp_104) = csharp2cuda_temp_108);
                if (sibling)
#line 2037 "WindowModule.cs"
                {
                    int* csharp2cuda_temp_111 = &((boolean_result)[end]);
#line 2038 "WindowModule.cs"
                    (*(csharp2cuda_temp_111) = row_valid);
#line 2037 "WindowModule.cs"
                }
#line 2037 "WindowModule.cs"
                else
#line 2037 "WindowModule.cs"
                {
#line 2040 "WindowModule.cs"
                    float* csharp2cuda_temp_112 = &((result)[end]);
#line 2040 "WindowModule.cs"
                    float csharp2cuda_temp_113;
#line 2040 "WindowModule.cs"
                    if (row_valid)
#line 2040 "WindowModule.cs"
                    {
#line 2040 "WindowModule.cs"
                        csharp2cuda_temp_113 = value;
#line 2040 "WindowModule.cs"
                    }
#line 2040 "WindowModule.cs"
                    else
#line 2040 "WindowModule.cs"
                    {
#line 2040 "WindowModule.cs"
                        csharp2cuda_temp_113 = fill;
#line 2040 "WindowModule.cs"
                    }
#line 2040 "WindowModule.cs"
                    (*(csharp2cuda_temp_112) = csharp2cuda_temp_113);
#line 2037 "WindowModule.cs"
                }
#line 2017 "WindowModule.cs"
            }
#line 2016 "WindowModule.cs"
            int* csharp2cuda_temp_98 = &(end);
#line 2016 "WindowModule.cs"
            int csharp2cuda_temp_99 = *(csharp2cuda_temp_98);
#line 2016 "WindowModule.cs"
            (*(csharp2cuda_temp_98) = csharp2cuda_i32_add(csharp2cuda_temp_99, threads));
#line 2016 "WindowModule.cs"
        }
#line 2016 "WindowModule.cs"
    }
#line 2042 "WindowModule.cs"
    if ((!(finite)))
#line 2042 "WindowModule.cs"
    {
        atomicExch(&((output)->valid), 0);
#line 2042 "WindowModule.cs"
    }
#line 1813 "WindowModule.cs"
}

#line 189 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width)
#line 191 "WindowModule.cs"
{
    long long count = ((long long)(width));
    switch (source)
#line 193 "WindowModule.cs"
    {
#line 195 "WindowModule.cs"
        case 2:
            return cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_ScratchValues_c0017f4fb8193d2b(count, blockDim.x);
        case 21:
            return csharp2cuda_i64_mul(2LL, cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slots_f96b15cd3921d4a6(count, blockDim.x));
        case 4:
            return ((long long)(12));
        case 30:
            return ((long long)(4));
        default:
            return ((long long)(0));
#line 193 "WindowModule.cs"
    }
#line 191 "WindowModule.cs"
}

#line 164 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source)
#line 166 "WindowModule.cs"
{
    switch (source)
#line 167 "WindowModule.cs"
    {
#line 169 "WindowModule.cs"
        case 2:
#line 169 "WindowModule.cs"
        case 4:
#line 169 "WindowModule.cs"
        case 5:
#line 169 "WindowModule.cs"
        case 6:
#line 169 "WindowModule.cs"
        case 7:
#line 169 "WindowModule.cs"
        case 9:
#line 169 "WindowModule.cs"
        case 10:
#line 169 "WindowModule.cs"
        case 18:
#line 169 "WindowModule.cs"
        case 21:
#line 169 "WindowModule.cs"
        case 22:
#line 169 "WindowModule.cs"
        case 23:
#line 169 "WindowModule.cs"
        case 24:
#line 181 "WindowModule.cs"
            return 2;
        default:
            return 1;
#line 167 "WindowModule.cs"
    }
#line 166 "WindowModule.cs"
}

#line 131 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source)
#line 133 "WindowModule.cs"
{
    switch (source)
#line 134 "WindowModule.cs"
    {
#line 136 "WindowModule.cs"
        case 34:
            return 3;
        case 0:
#line 138 "WindowModule.cs"
        case 1:
#line 138 "WindowModule.cs"
        case 2:
#line 138 "WindowModule.cs"
        case 4:
#line 138 "WindowModule.cs"
        case 5:
#line 138 "WindowModule.cs"
        case 6:
#line 138 "WindowModule.cs"
        case 7:
#line 138 "WindowModule.cs"
        case 9:
#line 138 "WindowModule.cs"
        case 10:
#line 138 "WindowModule.cs"
        case 16:
#line 138 "WindowModule.cs"
        case 18:
#line 138 "WindowModule.cs"
        case 21:
#line 138 "WindowModule.cs"
        case 22:
#line 138 "WindowModule.cs"
        case 23:
#line 138 "WindowModule.cs"
        case 24:
#line 138 "WindowModule.cs"
        case 28:
#line 138 "WindowModule.cs"
        case 30:
#line 138 "WindowModule.cs"
        case 36:
#line 138 "WindowModule.cs"
        case 37:
#line 138 "WindowModule.cs"
        case 48:
#line 158 "WindowModule.cs"
            return 2;
        default:
            return 1;
#line 134 "WindowModule.cs"
    }
#line 133 "WindowModule.cs"
}

#line 416 "WindowModule.cs"
__device__ void mathblocks_window_spearman_rows(
    float* x,
    float* y,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    int* state,
    int lane,
    int lanes)
#line 430 "WindowModule.cs"
{
    int* a = state;
    int csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(width, lanes), 1), lanes);
#line 432 "WindowModule.cs"
    int* b = csharp2cuda_pointer_add(state, csharp2cuda_i32_mul(csharp2cuda_temp_0, lanes));
    int center = csharp2cuda_i32_add(width, 1);
#line 435 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_1_storage[4] = {};
#line 435 "WindowModule.cs"
    unsigned long long* sums = csharp2cuda_temp_1_storage;
    bool held = false;
    {
#line 437 "WindowModule.cs"
        int end = first_row;
#line 437 "WindowModule.cs"
        while (true)
#line 437 "WindowModule.cs"
        {
#line 437 "WindowModule.cs"
            if (!(((end) < (last_row))))
#line 437 "WindowModule.cs"
                break;
            {
                int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
                bool csharp2cuda_temp_3;
#line 440 "WindowModule.cs"
                if (!(((first) < (0))))
#line 440 "WindowModule.cs"
                {
#line 440 "WindowModule.cs"
                    csharp2cuda_temp_3 = ((width) > (3024616));
#line 440 "WindowModule.cs"
                }
#line 440 "WindowModule.cs"
                else
#line 440 "WindowModule.cs"
                {
#line 440 "WindowModule.cs"
                    csharp2cuda_temp_3 = true;
#line 440 "WindowModule.cs"
                }
#line 440 "WindowModule.cs"
                if (csharp2cuda_temp_3)
                {
                    if (((lane) == (0)))
                    {
                        if (sibling)
#line 444 "WindowModule.cs"
                        {
                            int* csharp2cuda_temp_4 = &((boolean_result)[end]);
#line 445 "WindowModule.cs"
                            (*(csharp2cuda_temp_4) = false);
#line 444 "WindowModule.cs"
                        }
#line 444 "WindowModule.cs"
                        else
#line 444 "WindowModule.cs"
                        {
#line 447 "WindowModule.cs"
                            float* csharp2cuda_temp_5 = &((result)[end]);
#line 447 "WindowModule.cs"
                            (*(csharp2cuda_temp_5) = fill);
#line 444 "WindowModule.cs"
                        }
#line 443 "WindowModule.cs"
                    }
#line 449 "WindowModule.cs"
                    goto csharp2cuda_for_continue_4;
#line 441 "WindowModule.cs"
                }
#line 451 "WindowModule.cs"
                int slot = csharp2cuda_i32_rem(end, width);
                float new_x = (x)[end];
                float new_y = (y)[end];
                float csharp2cuda_temp_6;
#line 454 "WindowModule.cs"
                if (held)
#line 454 "WindowModule.cs"
                {
#line 454 "WindowModule.cs"
                    csharp2cuda_temp_6 = (x)[csharp2cuda_i32_sub(first, 1)];
#line 454 "WindowModule.cs"
                }
#line 454 "WindowModule.cs"
                else
#line 454 "WindowModule.cs"
                {
#line 454 "WindowModule.cs"
                    csharp2cuda_temp_6 = 0.0f;
#line 454 "WindowModule.cs"
                }
#line 454 "WindowModule.cs"
                float old_x = csharp2cuda_temp_6;
                float csharp2cuda_temp_7;
#line 455 "WindowModule.cs"
                if (held)
#line 455 "WindowModule.cs"
                {
#line 455 "WindowModule.cs"
                    csharp2cuda_temp_7 = (y)[csharp2cuda_i32_sub(first, 1)];
#line 455 "WindowModule.cs"
                }
#line 455 "WindowModule.cs"
                else
#line 455 "WindowModule.cs"
                {
#line 455 "WindowModule.cs"
                    csharp2cuda_temp_7 = 0.0f;
#line 455 "WindowModule.cs"
                }
#line 455 "WindowModule.cs"
                float old_y = csharp2cuda_temp_7;
#line 457 "WindowModule.cs"
                {
#line 457 "WindowModule.cs"
                    int index = 0;
#line 457 "WindowModule.cs"
                    while (true)
#line 457 "WindowModule.cs"
                    {
#line 457 "WindowModule.cs"
                        if (!(((index) < (4))))
#line 457 "WindowModule.cs"
                            break;
                        unsigned long long* csharp2cuda_temp_9 = &((sums)[index]);
#line 458 "WindowModule.cs"
                        (*(csharp2cuda_temp_9) = 0ull);
#line 457 "WindowModule.cs"
                        int* csharp2cuda_temp_8 = &(index);
#line 457 "WindowModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
#line 457 "WindowModule.cs"
                    }
#line 457 "WindowModule.cs"
                }
#line 459 "WindowModule.cs"
                {
#line 459 "WindowModule.cs"
                    int place = lane;
#line 459 "WindowModule.cs"
                    while (true)
#line 459 "WindowModule.cs"
                    {
#line 459 "WindowModule.cs"
                        if (!(((place) < (width))))
#line 459 "WindowModule.cs"
                            break;
                        {
                            int back = csharp2cuda_i32_sub(slot, place);
                            if (((back) < (0)))
#line 462 "WindowModule.cs"
                            {
                                int* csharp2cuda_temp_12 = &(back);
#line 463 "WindowModule.cs"
                                int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 463 "WindowModule.cs"
                                (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, width));
#line 462 "WindowModule.cs"
                            }
#line 464 "WindowModule.cs"
                            float member_x = (x)[csharp2cuda_i32_sub(end, back)];
                            float member_y = (y)[csharp2cuda_i32_sub(end, back)];
                            int rank_x = 1;
                            int rank_y = 1;
                            if (held)
                            {
                                int* csharp2cuda_temp_14 = &(rank_x);
#line 470 "WindowModule.cs"
                                int csharp2cuda_temp_15 = (a)[place];
#line 470 "WindowModule.cs"
                                (*(csharp2cuda_temp_14) = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_15, mathblocks_window_rank_count(new_x, member_x)), mathblocks_window_rank_count(old_x, member_x)));
                                int* csharp2cuda_temp_16 = &(rank_y);
#line 471 "WindowModule.cs"
                                int csharp2cuda_temp_17 = (b)[place];
#line 471 "WindowModule.cs"
                                (*(csharp2cuda_temp_16) = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_17, mathblocks_window_rank_count(new_y, member_y)), mathblocks_window_rank_count(old_y, member_y)));
                                unsigned long long* csharp2cuda_temp_18 = &((sums)[3]);
#line 472 "WindowModule.cs"
                                unsigned long long csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
#line 472 "WindowModule.cs"
                                (*(csharp2cuda_temp_18) = ((csharp2cuda_temp_19) + (((unsigned long long)(csharp2cuda_i64_add(((long long)(mathblocks_window_rank_count(member_x, new_x))), csharp2cuda_i64_shl(((long long)(mathblocks_window_rank_count(member_y, new_y))), 32)))))));
#line 469 "WindowModule.cs"
                            }
#line 468 "WindowModule.cs"
                            else
#line 476 "WindowModule.cs"
                            {
                                {
#line 477 "WindowModule.cs"
                                    int other = first;
#line 477 "WindowModule.cs"
                                    while (true)
#line 477 "WindowModule.cs"
                                    {
#line 477 "WindowModule.cs"
                                        if (!(((other) <= (end))))
#line 477 "WindowModule.cs"
                                            break;
                                        {
                                            int* csharp2cuda_temp_21 = &(rank_x);
#line 479 "WindowModule.cs"
                                            int csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
#line 479 "WindowModule.cs"
                                            float csharp2cuda_temp_23 = (x)[other];
#line 479 "WindowModule.cs"
                                            (*(csharp2cuda_temp_21) = csharp2cuda_i32_add(csharp2cuda_temp_22, mathblocks_window_rank_count(csharp2cuda_temp_23, member_x)));
                                            int* csharp2cuda_temp_24 = &(rank_y);
#line 480 "WindowModule.cs"
                                            int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 480 "WindowModule.cs"
                                            float csharp2cuda_temp_26 = (y)[other];
#line 480 "WindowModule.cs"
                                            (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, mathblocks_window_rank_count(csharp2cuda_temp_26, member_y)));
#line 478 "WindowModule.cs"
                                        }
#line 477 "WindowModule.cs"
                                        int* csharp2cuda_temp_20 = &(other);
#line 477 "WindowModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 477 "WindowModule.cs"
                                    }
#line 477 "WindowModule.cs"
                                }
#line 476 "WindowModule.cs"
                            }
#line 483 "WindowModule.cs"
                            int* csharp2cuda_temp_27 = &((a)[place]);
#line 483 "WindowModule.cs"
                            (*(csharp2cuda_temp_27) = rank_x);
                            int* csharp2cuda_temp_28 = &((b)[place]);
#line 484 "WindowModule.cs"
                            (*(csharp2cuda_temp_28) = rank_y);
                            long long centred_x = ((long long)(csharp2cuda_i32_sub(rank_x, center)));
                            long long centred_y = ((long long)(csharp2cuda_i32_sub(rank_y, center)));
                            unsigned long long* csharp2cuda_temp_29 = &((sums)[0]);
#line 487 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
#line 487 "WindowModule.cs"
                            (*(csharp2cuda_temp_29) = ((csharp2cuda_temp_30) + (((unsigned long long)(csharp2cuda_i64_mul(centred_x, centred_y))))));
                            unsigned long long* csharp2cuda_temp_31 = &((sums)[1]);
#line 488 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
#line 488 "WindowModule.cs"
                            (*(csharp2cuda_temp_31) = ((csharp2cuda_temp_32) + (((unsigned long long)(csharp2cuda_i64_mul(centred_x, centred_x))))));
                            unsigned long long* csharp2cuda_temp_33 = &((sums)[2]);
#line 489 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 489 "WindowModule.cs"
                            (*(csharp2cuda_temp_33) = ((csharp2cuda_temp_34) + (((unsigned long long)(csharp2cuda_i64_mul(centred_y, centred_y))))));
#line 460 "WindowModule.cs"
                        }
#line 459 "WindowModule.cs"
                        int* csharp2cuda_temp_10 = &(place);
#line 459 "WindowModule.cs"
                        int csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 459 "WindowModule.cs"
                        (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_temp_11, lanes));
#line 459 "WindowModule.cs"
                    }
#line 459 "WindowModule.cs"
                }
#line 491 "WindowModule.cs"
                {
#line 491 "WindowModule.cs"
                    int index = 0;
#line 491 "WindowModule.cs"
                    while (true)
#line 491 "WindowModule.cs"
                    {
#line 491 "WindowModule.cs"
                        if (!(((index) < (4))))
#line 491 "WindowModule.cs"
                            break;
                        unsigned long long* csharp2cuda_temp_36 = &((sums)[index]);
#line 492 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_37 = (sums)[index];
#line 492 "WindowModule.cs"
                        long long csharp2cuda_temp_38 = mathblocks_window_warp_sum(csharp2cuda_i64_from_bits(csharp2cuda_temp_37), lanes);
#line 492 "WindowModule.cs"
                        (*(csharp2cuda_temp_36) = ((unsigned long long)(csharp2cuda_temp_38)));
#line 491 "WindowModule.cs"
                        int* csharp2cuda_temp_35 = &(index);
#line 491 "WindowModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 491 "WindowModule.cs"
                    }
#line 491 "WindowModule.cs"
                }
#line 493 "WindowModule.cs"
                if (((lanes) > (1)))
#line 493 "WindowModule.cs"
                {
                    __syncwarp(4294967295u);
#line 493 "WindowModule.cs"
                }
#line 495 "WindowModule.cs"
                if (((lane) == (0)))
                {
                    if (held)
                    {
#line 501 "WindowModule.cs"
                        int csharp2cuda_temp_39 = (a)[slot];
#line 501 "WindowModule.cs"
                        long long stale_x = ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_39, center)));
                        int csharp2cuda_temp_40 = (b)[slot];
#line 502 "WindowModule.cs"
                        long long stale_y = ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_40, center)));
                        int* csharp2cuda_temp_41 = &((a)[slot]);
#line 503 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_42 = (sums)[3];
#line 503 "WindowModule.cs"
                        (*(csharp2cuda_temp_41) = csharp2cuda_i32_add(csharp2cuda_i32_from_bits(csharp2cuda_temp_42), 1));
                        int* csharp2cuda_temp_43 = &((b)[slot]);
#line 504 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_44 = (sums)[3];
#line 504 "WindowModule.cs"
                        (*(csharp2cuda_temp_43) = csharp2cuda_i32_add(csharp2cuda_i32_from_bits(csharp2cuda_u64_shr(csharp2cuda_temp_44, 32)), 1));
                        int csharp2cuda_temp_45 = (a)[slot];
#line 505 "WindowModule.cs"
                        long long fresh_x = ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_45, center)));
                        int csharp2cuda_temp_46 = (b)[slot];
#line 506 "WindowModule.cs"
                        long long fresh_y = ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_46, center)));
                        unsigned long long* csharp2cuda_temp_47 = &((sums)[0]);
#line 507 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
#line 507 "WindowModule.cs"
                        (*(csharp2cuda_temp_47) = ((csharp2cuda_temp_48) + (((unsigned long long)(csharp2cuda_i64_sub(csharp2cuda_i64_mul(fresh_x, fresh_y), csharp2cuda_i64_mul(stale_x, stale_y)))))));
                        unsigned long long* csharp2cuda_temp_49 = &((sums)[1]);
#line 508 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
#line 508 "WindowModule.cs"
                        (*(csharp2cuda_temp_49) = ((csharp2cuda_temp_50) + (((unsigned long long)(csharp2cuda_i64_sub(csharp2cuda_i64_mul(fresh_x, fresh_x), csharp2cuda_i64_mul(stale_x, stale_x)))))));
                        unsigned long long* csharp2cuda_temp_51 = &((sums)[2]);
#line 509 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
#line 509 "WindowModule.cs"
                        (*(csharp2cuda_temp_51) = ((csharp2cuda_temp_52) + (((unsigned long long)(csharp2cuda_i64_sub(csharp2cuda_i64_mul(fresh_y, fresh_y), csharp2cuda_i64_mul(stale_y, stale_y)))))));
#line 498 "WindowModule.cs"
                    }
#line 511 "WindowModule.cs"
                    unsigned long long csharp2cuda_temp_53 = (sums)[0];
#line 511 "WindowModule.cs"
                    float covariance = __fdiv_rn(__fmul_rn(((float)(csharp2cuda_i64_from_bits(csharp2cuda_temp_53))), 0.25f), ((float)(width)));
                    unsigned long long csharp2cuda_temp_54 = (sums)[1];
#line 512 "WindowModule.cs"
                    float left_variance = __fdiv_rn(__fmul_rn(((float)(csharp2cuda_i64_from_bits(csharp2cuda_temp_54))), 0.25f), ((float)(width)));
                    unsigned long long csharp2cuda_temp_55 = (sums)[2];
#line 513 "WindowModule.cs"
                    float right_variance = __fdiv_rn(__fmul_rn(((float)(csharp2cuda_i64_from_bits(csharp2cuda_temp_55))), 0.25f), ((float)(width)));
                    float value = __fdiv_rn(covariance, __fmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance)));
                    bool computed = isfinite(value);
                    if (sibling)
#line 516 "WindowModule.cs"
                    {
                        int* csharp2cuda_temp_56 = &((boolean_result)[end]);
#line 517 "WindowModule.cs"
                        (*(csharp2cuda_temp_56) = computed);
#line 516 "WindowModule.cs"
                    }
#line 516 "WindowModule.cs"
                    else
#line 516 "WindowModule.cs"
                    {
#line 519 "WindowModule.cs"
                        float* csharp2cuda_temp_57 = &((result)[end]);
#line 519 "WindowModule.cs"
                        float csharp2cuda_temp_58;
#line 519 "WindowModule.cs"
                        if (computed)
#line 519 "WindowModule.cs"
                        {
#line 519 "WindowModule.cs"
                            csharp2cuda_temp_58 = value;
#line 519 "WindowModule.cs"
                        }
#line 519 "WindowModule.cs"
                        else
#line 519 "WindowModule.cs"
                        {
#line 519 "WindowModule.cs"
                            csharp2cuda_temp_58 = fill;
#line 519 "WindowModule.cs"
                        }
#line 519 "WindowModule.cs"
                        (*(csharp2cuda_temp_57) = csharp2cuda_temp_58);
#line 516 "WindowModule.cs"
                    }
#line 496 "WindowModule.cs"
                }
#line 522 "WindowModule.cs"
                if (((lanes) > (1)))
#line 522 "WindowModule.cs"
                {
                    __syncwarp(4294967295u);
#line 522 "WindowModule.cs"
                }
#line 524 "WindowModule.cs"
                bool* csharp2cuda_temp_59 = &(held);
#line 524 "WindowModule.cs"
                (*(csharp2cuda_temp_59) = true);
#line 438 "WindowModule.cs"
            }
#line 437 "WindowModule.cs"
            csharp2cuda_for_continue_4:
#line 437 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(end);
#line 437 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 437 "WindowModule.cs"
        }
#line 437 "WindowModule.cs"
    }
#line 430 "WindowModule.cs"
}

#line 567 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value)
#line 572 "WindowModule.cs"
{
    if (((count) <= (0)))
#line 573 "WindowModule.cs"
    {
        return false;
#line 573 "WindowModule.cs"
    }
#line 578 "WindowModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
    float variance = 0.0f;
    {
#line 581 "WindowModule.cs"
        int index = 0;
#line 581 "WindowModule.cs"
        while (true)
#line 581 "WindowModule.cs"
        {
#line 581 "WindowModule.cs"
            if (!(((index) < (count))))
#line 581 "WindowModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 583 "WindowModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
                float* csharp2cuda_temp_2 = &(variance);
#line 584 "WindowModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 584 "WindowModule.cs"
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
#line 582 "WindowModule.cs"
            }
#line 581 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 581 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 581 "WindowModule.cs"
        }
#line 581 "WindowModule.cs"
    }
#line 586 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(variance);
#line 586 "WindowModule.cs"
    float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 586 "WindowModule.cs"
    (*(csharp2cuda_temp_4) = __fdiv_rn(csharp2cuda_temp_5, ((float)(count))));
    float deviation = mathblocks_square_root(variance);
    bool finite = true;
    {
#line 589 "WindowModule.cs"
        int index = 0;
#line 589 "WindowModule.cs"
        while (true)
#line 589 "WindowModule.cs"
        {
#line 589 "WindowModule.cs"
            if (!(((index) < (count))))
#line 589 "WindowModule.cs"
                break;
            float csharp2cuda_temp_7 = (values)[index];
#line 590 "WindowModule.cs"
            float csharp2cuda_temp_8 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_7, scale), mean), deviation);
#line 590 "WindowModule.cs"
            if ((!(isfinite(csharp2cuda_temp_8))))
#line 590 "WindowModule.cs"
            {
                bool* csharp2cuda_temp_9 = &(finite);
#line 591 "WindowModule.cs"
                (*(csharp2cuda_temp_9) = false);
#line 590 "WindowModule.cs"
            }
#line 589 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
#line 589 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 589 "WindowModule.cs"
        }
#line 589 "WindowModule.cs"
    }
#line 592 "WindowModule.cs"
    float* csharp2cuda_temp_10 = value;
#line 592 "WindowModule.cs"
    float csharp2cuda_temp_11 = (values)[csharp2cuda_i32_sub(count, 1)];
#line 592 "WindowModule.cs"
    float csharp2cuda_temp_12 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_11, scale), mean), deviation);
#line 592 "WindowModule.cs"
    (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
    return finite;
#line 572 "WindowModule.cs"
}

#line 1325 "WindowModule.cs"
__device__ float mathblocks_window_term(
    int source,
    const float* a,
    const int* present,
    int width,
    int row,
    float order)
#line 1333 "WindowModule.cs"
{
    bool csharp2cuda_temp_0 = mathblocks_window_includes(present, row);
#line 1334 "WindowModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 1334 "WindowModule.cs"
    {
        return 0.0f;
#line 1334 "WindowModule.cs"
    }
#line 1336 "WindowModule.cs"
    float current = (a)[row];
    if (((source) == (16)))
#line 1337 "WindowModule.cs"
    {
        return mathblocks_power(current, order);
#line 1337 "WindowModule.cs"
    }
#line 1339 "WindowModule.cs"
    if (((source) == (28)))
    {
        int previous = csharp2cuda_i32_sub(row, 1);
        while (true)
#line 1342 "WindowModule.cs"
        {
#line 1342 "WindowModule.cs"
            bool csharp2cuda_temp_1;
#line 1342 "WindowModule.cs"
            if (((previous) >= (0)))
#line 1342 "WindowModule.cs"
            {
#line 1342 "WindowModule.cs"
                csharp2cuda_temp_1 = ((previous) > (csharp2cuda_i32_sub(row, width)));
#line 1342 "WindowModule.cs"
            }
#line 1342 "WindowModule.cs"
            else
#line 1342 "WindowModule.cs"
            {
#line 1342 "WindowModule.cs"
                csharp2cuda_temp_1 = false;
#line 1342 "WindowModule.cs"
            }
#line 1342 "WindowModule.cs"
            bool csharp2cuda_temp_2;
#line 1342 "WindowModule.cs"
            if (csharp2cuda_temp_1)
#line 1342 "WindowModule.cs"
            {
#line 1342 "WindowModule.cs"
                bool csharp2cuda_temp_3 = mathblocks_window_includes(present, previous);
#line 1342 "WindowModule.cs"
                csharp2cuda_temp_2 = (!(csharp2cuda_temp_3));
#line 1342 "WindowModule.cs"
            }
#line 1342 "WindowModule.cs"
            else
#line 1342 "WindowModule.cs"
            {
#line 1342 "WindowModule.cs"
                csharp2cuda_temp_2 = false;
#line 1342 "WindowModule.cs"
            }
#line 1342 "WindowModule.cs"
            if (!(csharp2cuda_temp_2))
#line 1342 "WindowModule.cs"
                break;
            int* csharp2cuda_temp_4 = &(previous);
#line 1343 "WindowModule.cs"
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
#line 1342 "WindowModule.cs"
        }
#line 1344 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 1344 "WindowModule.cs"
        if (!(((previous) < (0))))
#line 1344 "WindowModule.cs"
        {
#line 1344 "WindowModule.cs"
            bool csharp2cuda_temp_6 = mathblocks_window_includes(present, previous);
#line 1344 "WindowModule.cs"
            csharp2cuda_temp_5 = (!(csharp2cuda_temp_6));
#line 1344 "WindowModule.cs"
        }
#line 1344 "WindowModule.cs"
        else
#line 1344 "WindowModule.cs"
        {
#line 1344 "WindowModule.cs"
            csharp2cuda_temp_5 = true;
#line 1344 "WindowModule.cs"
        }
#line 1344 "WindowModule.cs"
        if (csharp2cuda_temp_5)
#line 1344 "WindowModule.cs"
        {
            return 0.0f;
#line 1344 "WindowModule.cs"
        }
#line 1346 "WindowModule.cs"
        float csharp2cuda_temp_7 = (a)[previous];
#line 1346 "WindowModule.cs"
        return mathblocks_power(fabsf(__fsub_rn(current, csharp2cuda_temp_7)), order);
#line 1340 "WindowModule.cs"
    }
#line 1348 "WindowModule.cs"
    if (((source) == (44)))
    {
        float logarithm = mathblocks_natural_logarithm(current);
        float csharp2cuda_temp_8;
#line 1351 "WindowModule.cs"
        if (isfinite(logarithm))
#line 1351 "WindowModule.cs"
        {
#line 1351 "WindowModule.cs"
            csharp2cuda_temp_8 = logarithm;
#line 1351 "WindowModule.cs"
        }
#line 1351 "WindowModule.cs"
        else
#line 1351 "WindowModule.cs"
        {
#line 1351 "WindowModule.cs"
            csharp2cuda_temp_8 = __int_as_float(2143289344);
#line 1351 "WindowModule.cs"
        }
#line 1351 "WindowModule.cs"
        return csharp2cuda_temp_8;
#line 1349 "WindowModule.cs"
    }
#line 1353 "WindowModule.cs"
    if (((current) < (0.0f)))
#line 1353 "WindowModule.cs"
    {
        return __int_as_float(2143289344);
#line 1353 "WindowModule.cs"
    }
#line 1355 "WindowModule.cs"
    if (((source) == (38)))
#line 1355 "WindowModule.cs"
    {
        return __fmul_rn(current, current);
#line 1355 "WindowModule.cs"
    }
#line 1357 "WindowModule.cs"
    bool csharp2cuda_temp_9;
#line 1357 "WindowModule.cs"
    if (!(((source) == (35))))
#line 1357 "WindowModule.cs"
    {
#line 1357 "WindowModule.cs"
        csharp2cuda_temp_9 = ((source) == (39));
#line 1357 "WindowModule.cs"
    }
#line 1357 "WindowModule.cs"
    else
#line 1357 "WindowModule.cs"
    {
#line 1357 "WindowModule.cs"
        csharp2cuda_temp_9 = true;
#line 1357 "WindowModule.cs"
    }
#line 1357 "WindowModule.cs"
    bool csharp2cuda_temp_10;
#line 1357 "WindowModule.cs"
    if (!(csharp2cuda_temp_9))
#line 1357 "WindowModule.cs"
    {
#line 1357 "WindowModule.cs"
        csharp2cuda_temp_10 = ((order) == (1.0f));
#line 1357 "WindowModule.cs"
    }
#line 1357 "WindowModule.cs"
    else
#line 1357 "WindowModule.cs"
    {
#line 1357 "WindowModule.cs"
        csharp2cuda_temp_10 = true;
#line 1357 "WindowModule.cs"
    }
#line 1357 "WindowModule.cs"
    if (csharp2cuda_temp_10)
#line 1357 "WindowModule.cs"
    {
        float csharp2cuda_temp_11;
#line 1358 "WindowModule.cs"
        if (((current) > (0.0f)))
#line 1358 "WindowModule.cs"
        {
#line 1358 "WindowModule.cs"
            csharp2cuda_temp_11 = __fmul_rn(current, mathblocks_natural_logarithm(current));
#line 1358 "WindowModule.cs"
        }
#line 1358 "WindowModule.cs"
        else
#line 1358 "WindowModule.cs"
        {
#line 1358 "WindowModule.cs"
            csharp2cuda_temp_11 = 0.0f;
#line 1358 "WindowModule.cs"
        }
#line 1358 "WindowModule.cs"
        return csharp2cuda_temp_11;
#line 1357 "WindowModule.cs"
    }
#line 1359 "WindowModule.cs"
    return mathblocks_power(current, order);
#line 1333 "WindowModule.cs"
}

#line 530 "WindowModule.cs"
__device__ void mathblocks_window_theil_sen_rows(
    float* x,
    float* y,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result)
#line 541 "WindowModule.cs"
{
    float csharp2cuda_temp_0_storage[66] = {};
#line 542 "WindowModule.cs"
    float* held = csharp2cuda_temp_0_storage;
    int csharp2cuda_temp_1_storage[78] = {};
#line 543 "WindowModule.cs"
    int* tally = csharp2cuda_temp_1_storage;
    bool begun = false;
    {
#line 545 "WindowModule.cs"
        int end = first_row;
#line 545 "WindowModule.cs"
        while (true)
#line 545 "WindowModule.cs"
        {
#line 545 "WindowModule.cs"
            if (!(((end) < (last_row))))
#line 545 "WindowModule.cs"
                break;
            {
                bool row_valid = false;
                float value = 0.0f;
                bool csharp2cuda_temp_3;
#line 549 "WindowModule.cs"
                if (((width) >= (2)))
#line 549 "WindowModule.cs"
                {
#line 549 "WindowModule.cs"
                    csharp2cuda_temp_3 = ((width) <= (453500362));
#line 549 "WindowModule.cs"
                }
#line 549 "WindowModule.cs"
                else
#line 549 "WindowModule.cs"
                {
#line 549 "WindowModule.cs"
                    csharp2cuda_temp_3 = false;
#line 549 "WindowModule.cs"
                }
#line 549 "WindowModule.cs"
                bool csharp2cuda_temp_4;
#line 549 "WindowModule.cs"
                if (csharp2cuda_temp_3)
#line 549 "WindowModule.cs"
                {
#line 549 "WindowModule.cs"
                    csharp2cuda_temp_4 = ((end) >= (csharp2cuda_i32_sub(width, 1)));
#line 549 "WindowModule.cs"
                }
#line 549 "WindowModule.cs"
                else
#line 549 "WindowModule.cs"
                {
#line 549 "WindowModule.cs"
                    csharp2cuda_temp_4 = false;
#line 549 "WindowModule.cs"
                }
#line 549 "WindowModule.cs"
                if (csharp2cuda_temp_4)
                {
                    if (begun)
#line 551 "WindowModule.cs"
                    {
                        cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Advance_4e03fb68e290ec5d(x, y, end, width, held, tally);
#line 551 "WindowModule.cs"
                    }
#line 551 "WindowModule.cs"
                    else
#line 551 "WindowModule.cs"
                    {
#line 554 "WindowModule.cs"
                        cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Begin_5a4474c4d888063e(x, y, end, width, held, tally);
#line 551 "WindowModule.cs"
                    }
#line 555 "WindowModule.cs"
                    bool* csharp2cuda_temp_5 = &(begun);
#line 555 "WindowModule.cs"
                    (*(csharp2cuda_temp_5) = true);
                    bool* csharp2cuda_temp_6 = &(row_valid);
#line 556 "WindowModule.cs"
                    float* csharp2cuda_temp_7 = &(value);
#line 556 "WindowModule.cs"
                    bool csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockTheilSen_Value_41f7dca46d3f1b4a(x, y, end, width, held, tally, csharp2cuda_temp_7);
#line 556 "WindowModule.cs"
                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_8);
#line 550 "WindowModule.cs"
                }
#line 558 "WindowModule.cs"
                if (sibling)
#line 558 "WindowModule.cs"
                {
                    int* csharp2cuda_temp_9 = &((boolean_result)[end]);
#line 559 "WindowModule.cs"
                    (*(csharp2cuda_temp_9) = row_valid);
#line 558 "WindowModule.cs"
                }
#line 558 "WindowModule.cs"
                else
#line 558 "WindowModule.cs"
                {
#line 561 "WindowModule.cs"
                    float* csharp2cuda_temp_10 = &((result)[end]);
#line 561 "WindowModule.cs"
                    float csharp2cuda_temp_11;
#line 561 "WindowModule.cs"
                    if (row_valid)
#line 561 "WindowModule.cs"
                    {
#line 561 "WindowModule.cs"
                        csharp2cuda_temp_11 = value;
#line 561 "WindowModule.cs"
                    }
#line 561 "WindowModule.cs"
                    else
#line 561 "WindowModule.cs"
                    {
#line 561 "WindowModule.cs"
                        csharp2cuda_temp_11 = fill;
#line 561 "WindowModule.cs"
                    }
#line 561 "WindowModule.cs"
                    (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 558 "WindowModule.cs"
                }
#line 546 "WindowModule.cs"
            }
#line 545 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(end);
#line 545 "WindowModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 545 "WindowModule.cs"
        }
#line 545 "WindowModule.cs"
    }
#line 541 "WindowModule.cs"
}

#line 1366 "WindowModule.cs"
__device__ void mathblocks_window_tile_rows(
    int source,
    const float* a,
    const float* b,
    int* present,
    int count,
    int width,
    int missing,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    int thread,
    int threads,
    float* block_scratch,
    long long capacity,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    MathBlockSlot* output)
#line 1386 "WindowModule.cs"
{
    int lanes = blockDim.x;
    int lane = csharp2cuda_i32_rem(thread, lanes);
    int block = csharp2cuda_i32_div(thread, lanes);
    int blocks = csharp2cuda_i32_div(threads, lanes);
    bool term_source = mathblocks_window_has_terms(source);
    float* scratch = csharp2cuda_pointer_add(block_scratch, csharp2cuda_i64_mul(((long long)(csharp2cuda_i32_mul(block, lanes))), capacity));
#line 1394 "WindowModule.cs"
    float* terms = scratch;
    int tile_rows = cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_Rows_cace072bef961918(lanes);
    long long csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockWindowTile_Span_b60bc1250aad44c1(((long long)(count)), ((long long)(width)), lanes);
#line 1396 "WindowModule.cs"
    int span = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
    int* csharp2cuda_temp_1;
#line 1397 "WindowModule.cs"
    if (term_source)
#line 1397 "WindowModule.cs"
    {
#line 1397 "WindowModule.cs"
        csharp2cuda_temp_1 = ((int*)(nullptr));
#line 1397 "WindowModule.cs"
    }
#line 1397 "WindowModule.cs"
    else
#line 1397 "WindowModule.cs"
    {
#line 1397 "WindowModule.cs"
        int csharp2cuda_temp_2;
#line 1397 "WindowModule.cs"
        if (((((void*)(b))) == (((void*)(nullptr)))))
#line 1397 "WindowModule.cs"
        {
#line 1397 "WindowModule.cs"
            csharp2cuda_temp_2 = 1;
#line 1397 "WindowModule.cs"
        }
#line 1397 "WindowModule.cs"
        else
#line 1397 "WindowModule.cs"
        {
#line 1397 "WindowModule.cs"
            csharp2cuda_temp_2 = 2;
#line 1397 "WindowModule.cs"
        }
#line 1397 "WindowModule.cs"
        csharp2cuda_temp_1 = ((int*)(csharp2cuda_pointer_add(scratch, csharp2cuda_i64_mul(((long long)(span)), ((long long)(csharp2cuda_temp_2))))));
#line 1397 "WindowModule.cs"
    }
#line 1397 "WindowModule.cs"
    int* before = csharp2cuda_temp_1;
    bool csharp2cuda_temp_3;
#line 1398 "WindowModule.cs"
    if (term_source)
#line 1398 "WindowModule.cs"
    {
#line 1398 "WindowModule.cs"
        csharp2cuda_temp_3 = ((((void*)(first_parameter))) != (((void*)(nullptr))));
#line 1398 "WindowModule.cs"
    }
#line 1398 "WindowModule.cs"
    else
#line 1398 "WindowModule.cs"
    {
#line 1398 "WindowModule.cs"
        csharp2cuda_temp_3 = false;
#line 1398 "WindowModule.cs"
    }
#line 1398 "WindowModule.cs"
    float csharp2cuda_temp_4;
#line 1398 "WindowModule.cs"
    if (csharp2cuda_temp_3)
#line 1398 "WindowModule.cs"
    {
#line 1398 "WindowModule.cs"
        csharp2cuda_temp_4 = (first_parameter)->scalar_value;
#line 1398 "WindowModule.cs"
    }
#line 1398 "WindowModule.cs"
    else
#line 1398 "WindowModule.cs"
    {
#line 1398 "WindowModule.cs"
        csharp2cuda_temp_4 = 0.0f;
#line 1398 "WindowModule.cs"
    }
#line 1398 "WindowModule.cs"
    float order = csharp2cuda_temp_4;
    bool order_valid = true;
    if (((source) == (16)))
    {
        int whole = 0;
        bool* csharp2cuda_temp_5 = &(order_valid);
#line 1403 "WindowModule.cs"
        int* csharp2cuda_temp_6 = &(whole);
#line 1403 "WindowModule.cs"
        bool csharp2cuda_temp_7 = mathblocks_nonnegative_integer(order, csharp2cuda_temp_6);
#line 1403 "WindowModule.cs"
        (*(csharp2cuda_temp_5) = csharp2cuda_temp_7);
        float* csharp2cuda_temp_8 = &(order);
#line 1404 "WindowModule.cs"
        (*(csharp2cuda_temp_8) = ((float)(whole)));
#line 1401 "WindowModule.cs"
    }
#line 1400 "WindowModule.cs"
    else
#line 1400 "WindowModule.cs"
    {
#line 1406 "WindowModule.cs"
        bool csharp2cuda_temp_9;
#line 1406 "WindowModule.cs"
        if (!(((source) == (28))))
#line 1406 "WindowModule.cs"
        {
#line 1406 "WindowModule.cs"
            csharp2cuda_temp_9 = ((source) == (36));
#line 1406 "WindowModule.cs"
        }
#line 1406 "WindowModule.cs"
        else
#line 1406 "WindowModule.cs"
        {
#line 1406 "WindowModule.cs"
            csharp2cuda_temp_9 = true;
#line 1406 "WindowModule.cs"
        }
#line 1406 "WindowModule.cs"
        bool csharp2cuda_temp_10;
#line 1406 "WindowModule.cs"
        if (!(csharp2cuda_temp_9))
#line 1406 "WindowModule.cs"
        {
#line 1406 "WindowModule.cs"
            csharp2cuda_temp_10 = ((source) == (37));
#line 1406 "WindowModule.cs"
        }
#line 1406 "WindowModule.cs"
        else
#line 1406 "WindowModule.cs"
        {
#line 1406 "WindowModule.cs"
            csharp2cuda_temp_10 = true;
#line 1406 "WindowModule.cs"
        }
#line 1406 "WindowModule.cs"
        if (csharp2cuda_temp_10)
        {
            bool* csharp2cuda_temp_11 = &(order_valid);
#line 1408 "WindowModule.cs"
            (*(csharp2cuda_temp_11) = ((order) > (0.0f)));
#line 1407 "WindowModule.cs"
        }
#line 1400 "WindowModule.cs"
    }
#line 1410 "WindowModule.cs"
    bool finite = true;
    {
#line 1411 "WindowModule.cs"
        long long tile = ((long long)(block));
#line 1411 "WindowModule.cs"
        while (true)
#line 1411 "WindowModule.cs"
        {
#line 1411 "WindowModule.cs"
            if (!(((csharp2cuda_i64_mul(tile, ((long long)(tile_rows)))) < (((long long)(count))))))
#line 1411 "WindowModule.cs"
                break;
            {
                int tile_first = csharp2cuda_i32_from_bits(csharp2cuda_i64_mul(tile, ((long long)(tile_rows))));
                int csharp2cuda_temp_14;
#line 1414 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(count, tile_first)) < (tile_rows)))
#line 1414 "WindowModule.cs"
                {
#line 1414 "WindowModule.cs"
                    csharp2cuda_temp_14 = count;
#line 1414 "WindowModule.cs"
                }
#line 1414 "WindowModule.cs"
                else
#line 1414 "WindowModule.cs"
                {
#line 1414 "WindowModule.cs"
                    csharp2cuda_temp_14 = csharp2cuda_i32_add(tile_first, tile_rows);
#line 1414 "WindowModule.cs"
                }
#line 1414 "WindowModule.cs"
                int tile_end = csharp2cuda_temp_14;
                int csharp2cuda_temp_15;
#line 1415 "WindowModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(tile_first, width), 1)) < (0)))
#line 1415 "WindowModule.cs"
                {
#line 1415 "WindowModule.cs"
                    csharp2cuda_temp_15 = 0;
#line 1415 "WindowModule.cs"
                }
#line 1415 "WindowModule.cs"
                else
#line 1415 "WindowModule.cs"
                {
#line 1415 "WindowModule.cs"
                    csharp2cuda_temp_15 = csharp2cuda_i32_add(csharp2cuda_i32_sub(tile_first, width), 1);
#line 1415 "WindowModule.cs"
                }
#line 1415 "WindowModule.cs"
                int low = csharp2cuda_temp_15;
                int size = csharp2cuda_i32_sub(tile_end, low);
                if ((!(term_source)))
#line 1417 "WindowModule.cs"
                {
#line 1421 "WindowModule.cs"
                    const float* csharp2cuda_temp_16;
#line 1421 "WindowModule.cs"
                    if (((source) == (25)))
#line 1421 "WindowModule.cs"
                    {
#line 1421 "WindowModule.cs"
                        csharp2cuda_temp_16 = ((float*)(csharp2cuda_pointer_add(((int*)(a)), low)));
#line 1421 "WindowModule.cs"
                    }
#line 1421 "WindowModule.cs"
                    else
#line 1421 "WindowModule.cs"
                    {
#line 1421 "WindowModule.cs"
                        csharp2cuda_temp_16 = csharp2cuda_pointer_add(a, low);
#line 1421 "WindowModule.cs"
                    }
                    const float* csharp2cuda_temp_17;
#line 1422 "WindowModule.cs"
                    if (((((void*)(b))) == (((void*)(nullptr)))))
#line 1422 "WindowModule.cs"
                    {
#line 1422 "WindowModule.cs"
                        csharp2cuda_temp_17 = ((float*)(nullptr));
#line 1422 "WindowModule.cs"
                    }
#line 1422 "WindowModule.cs"
                    else
#line 1422 "WindowModule.cs"
                    {
#line 1422 "WindowModule.cs"
                        csharp2cuda_temp_17 = csharp2cuda_pointer_add(b, low);
#line 1422 "WindowModule.cs"
                    }
#line 1418 "WindowModule.cs"
                    mathblocks_window_pack(source, csharp2cuda_temp_16, csharp2cuda_temp_17, csharp2cuda_pointer_add(present, low), size, scratch, before, lane, lanes);
#line 1417 "WindowModule.cs"
                }
#line 1417 "WindowModule.cs"
                else
#line 1417 "WindowModule.cs"
                {
#line 1429 "WindowModule.cs"
                    if (order_valid)
#line 1429 "WindowModule.cs"
                    {
                        {
#line 1430 "WindowModule.cs"
                            int row = csharp2cuda_i32_add(low, lane);
#line 1430 "WindowModule.cs"
                            while (true)
#line 1430 "WindowModule.cs"
                            {
#line 1430 "WindowModule.cs"
                                if (!(((row) < (tile_end))))
#line 1430 "WindowModule.cs"
                                    break;
                                float* csharp2cuda_temp_20 = &((terms)[csharp2cuda_i32_sub(row, low)]);
#line 1431 "WindowModule.cs"
                                float csharp2cuda_temp_21 = mathblocks_window_term(source, a, present, width, row, order);
#line 1431 "WindowModule.cs"
                                (*(csharp2cuda_temp_20) = csharp2cuda_temp_21);
#line 1430 "WindowModule.cs"
                                int* csharp2cuda_temp_18 = &(row);
#line 1430 "WindowModule.cs"
                                int csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
#line 1430 "WindowModule.cs"
                                (*(csharp2cuda_temp_18) = csharp2cuda_i32_add(csharp2cuda_temp_19, lanes));
#line 1430 "WindowModule.cs"
                            }
#line 1430 "WindowModule.cs"
                        }
#line 1429 "WindowModule.cs"
                    }
#line 1417 "WindowModule.cs"
                }
#line 1432 "WindowModule.cs"
                __syncthreads();
                {
#line 1433 "WindowModule.cs"
                    int end = csharp2cuda_i32_add(tile_first, lane);
#line 1433 "WindowModule.cs"
                    while (true)
#line 1433 "WindowModule.cs"
                    {
#line 1433 "WindowModule.cs"
                        if (!(((end) < (tile_end))))
#line 1433 "WindowModule.cs"
                            break;
                        {
                            bool row_valid = false;
                            float value = 0.0f;
                            int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
                            bool csharp2cuda_temp_24;
#line 1438 "WindowModule.cs"
                            if (((end) >= (csharp2cuda_i32_sub(width, 1))))
#line 1438 "WindowModule.cs"
                            {
#line 1438 "WindowModule.cs"
                                csharp2cuda_temp_24 = term_source;
#line 1438 "WindowModule.cs"
                            }
#line 1438 "WindowModule.cs"
                            else
#line 1438 "WindowModule.cs"
                            {
#line 1438 "WindowModule.cs"
                                csharp2cuda_temp_24 = false;
#line 1438 "WindowModule.cs"
                            }
#line 1438 "WindowModule.cs"
                            bool csharp2cuda_temp_25;
#line 1438 "WindowModule.cs"
                            if (csharp2cuda_temp_24)
#line 1438 "WindowModule.cs"
                            {
#line 1438 "WindowModule.cs"
                                csharp2cuda_temp_25 = order_valid;
#line 1438 "WindowModule.cs"
                            }
#line 1438 "WindowModule.cs"
                            else
#line 1438 "WindowModule.cs"
                            {
#line 1438 "WindowModule.cs"
                                csharp2cuda_temp_25 = false;
#line 1438 "WindowModule.cs"
                            }
#line 1438 "WindowModule.cs"
                            if (csharp2cuda_temp_25)
                            {
                                float* window = csharp2cuda_pointer_add(terms, csharp2cuda_i32_sub(start, low));
                                int* csharp2cuda_temp_26;
#line 1441 "WindowModule.cs"
                                if (((((void*)(present))) == (((void*)(nullptr)))))
#line 1441 "WindowModule.cs"
                                {
#line 1441 "WindowModule.cs"
                                    csharp2cuda_temp_26 = ((int*)(nullptr));
#line 1441 "WindowModule.cs"
                                }
#line 1441 "WindowModule.cs"
                                else
#line 1441 "WindowModule.cs"
                                {
#line 1441 "WindowModule.cs"
                                    csharp2cuda_temp_26 = csharp2cuda_pointer_add(present, start);
#line 1441 "WindowModule.cs"
                                }
#line 1441 "WindowModule.cs"
                                int* held = csharp2cuda_temp_26;
                                int rows = width;
                                if (((((void*)(held))) != (((void*)(nullptr)))))
                                {
                                    int* csharp2cuda_temp_27 = &(rows);
#line 1445 "WindowModule.cs"
                                    (*(csharp2cuda_temp_27) = 0);
                                    {
#line 1446 "WindowModule.cs"
                                        int index = 0;
#line 1446 "WindowModule.cs"
                                        while (true)
#line 1446 "WindowModule.cs"
                                        {
#line 1446 "WindowModule.cs"
                                            if (!(((index) < (width))))
#line 1446 "WindowModule.cs"
                                                break;
                                            int* csharp2cuda_temp_29 = &(rows);
#line 1447 "WindowModule.cs"
                                            int csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
#line 1447 "WindowModule.cs"
                                            int csharp2cuda_temp_31 = (held)[index];
#line 1447 "WindowModule.cs"
                                            int csharp2cuda_temp_32;
#line 1447 "WindowModule.cs"
                                            if (((csharp2cuda_temp_31) != (0)))
#line 1447 "WindowModule.cs"
                                            {
#line 1447 "WindowModule.cs"
                                                csharp2cuda_temp_32 = 1;
#line 1447 "WindowModule.cs"
                                            }
#line 1447 "WindowModule.cs"
                                            else
#line 1447 "WindowModule.cs"
                                            {
#line 1447 "WindowModule.cs"
                                                csharp2cuda_temp_32 = 0;
#line 1447 "WindowModule.cs"
                                            }
#line 1447 "WindowModule.cs"
                                            (*(csharp2cuda_temp_29) = csharp2cuda_i32_add(csharp2cuda_temp_30, csharp2cuda_temp_32));
#line 1446 "WindowModule.cs"
                                            int* csharp2cuda_temp_28 = &(index);
#line 1446 "WindowModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 1446 "WindowModule.cs"
                                        }
#line 1446 "WindowModule.cs"
                                    }
#line 1444 "WindowModule.cs"
                                }
#line 1449 "WindowModule.cs"
                                bool csharp2cuda_temp_33;
#line 1449 "WindowModule.cs"
                                if (((source) >= (35)))
#line 1449 "WindowModule.cs"
                                {
#line 1449 "WindowModule.cs"
                                    csharp2cuda_temp_33 = ((source) <= (39));
#line 1449 "WindowModule.cs"
                                }
#line 1449 "WindowModule.cs"
                                else
#line 1449 "WindowModule.cs"
                                {
#line 1449 "WindowModule.cs"
                                    csharp2cuda_temp_33 = false;
#line 1449 "WindowModule.cs"
                                }
#line 1449 "WindowModule.cs"
                                bool distribution = csharp2cuda_temp_33;
                                bool csharp2cuda_temp_34 = mathblocks_window_includes(present, end);
#line 1450 "WindowModule.cs"
                                bool csharp2cuda_temp_35;
#line 1450 "WindowModule.cs"
                                if (csharp2cuda_temp_34)
#line 1450 "WindowModule.cs"
                                {
#line 1450 "WindowModule.cs"
                                    csharp2cuda_temp_35 = ((csharp2cuda_i32_sub(width, rows)) <= (missing));
#line 1450 "WindowModule.cs"
                                }
#line 1450 "WindowModule.cs"
                                else
#line 1450 "WindowModule.cs"
                                {
#line 1450 "WindowModule.cs"
                                    csharp2cuda_temp_35 = false;
#line 1450 "WindowModule.cs"
                                }
#line 1450 "WindowModule.cs"
                                if (csharp2cuda_temp_35)
                                {
                                    if (distribution)
                                    {
                                        float prob_sum = 0.0f;
                                        float prob_corr = 0.0f;
                                        float term_sum = 0.0f;
                                        float term_corr = 0.0f;
                                        bool csharp2cuda_temp_36;
#line 1458 "WindowModule.cs"
                                        if (!(((source) == (35))))
#line 1458 "WindowModule.cs"
                                        {
#line 1458 "WindowModule.cs"
                                            csharp2cuda_temp_36 = ((source) == (39));
#line 1458 "WindowModule.cs"
                                        }
#line 1458 "WindowModule.cs"
                                        else
#line 1458 "WindowModule.cs"
                                        {
#line 1458 "WindowModule.cs"
                                            csharp2cuda_temp_36 = true;
#line 1458 "WindowModule.cs"
                                        }
#line 1458 "WindowModule.cs"
                                        bool csharp2cuda_temp_37;
#line 1458 "WindowModule.cs"
                                        if (!(csharp2cuda_temp_36))
#line 1458 "WindowModule.cs"
                                        {
#line 1458 "WindowModule.cs"
                                            bool csharp2cuda_temp_38;
#line 1458 "WindowModule.cs"
                                            if (!(((source) == (36))))
#line 1458 "WindowModule.cs"
                                            {
#line 1458 "WindowModule.cs"
                                                csharp2cuda_temp_38 = ((source) == (37));
#line 1458 "WindowModule.cs"
                                            }
#line 1458 "WindowModule.cs"
                                            else
#line 1458 "WindowModule.cs"
                                            {
#line 1458 "WindowModule.cs"
                                                csharp2cuda_temp_38 = true;
#line 1458 "WindowModule.cs"
                                            }
#line 1458 "WindowModule.cs"
                                            bool csharp2cuda_temp_39;
#line 1458 "WindowModule.cs"
                                            if (csharp2cuda_temp_38)
#line 1458 "WindowModule.cs"
                                            {
#line 1458 "WindowModule.cs"
                                                csharp2cuda_temp_39 = ((order) == (1.0f));
#line 1458 "WindowModule.cs"
                                            }
#line 1458 "WindowModule.cs"
                                            else
#line 1458 "WindowModule.cs"
                                            {
#line 1458 "WindowModule.cs"
                                                csharp2cuda_temp_39 = false;
#line 1458 "WindowModule.cs"
                                            }
#line 1458 "WindowModule.cs"
                                            csharp2cuda_temp_37 = csharp2cuda_temp_39;
#line 1458 "WindowModule.cs"
                                        }
#line 1458 "WindowModule.cs"
                                        else
#line 1458 "WindowModule.cs"
                                        {
#line 1458 "WindowModule.cs"
                                            csharp2cuda_temp_37 = true;
#line 1458 "WindowModule.cs"
                                        }
#line 1458 "WindowModule.cs"
                                        bool entropy_form = csharp2cuda_temp_37;
                                        bool compensated_term = ((source) == (38));
                                        {
#line 1460 "WindowModule.cs"
                                            int index = 0;
#line 1460 "WindowModule.cs"
                                            while (true)
#line 1460 "WindowModule.cs"
                                            {
#line 1460 "WindowModule.cs"
                                                if (!(((index) < (width))))
#line 1460 "WindowModule.cs"
                                                    break;
                                                {
                                                    if (mathblocks_window_includes(held, index))
                                                    {
                                                        float probability = (a)[csharp2cuda_i32_add(start, index)];
                                                        float prob_next = __fadd_rn(prob_sum, probability);
                                                        float* csharp2cuda_temp_41 = &(prob_corr);
#line 1466 "WindowModule.cs"
                                                        float csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
#line 1466 "WindowModule.cs"
                                                        float csharp2cuda_temp_43;
#line 1466 "WindowModule.cs"
                                                        if (((fabsf(prob_sum)) >= (fabsf(probability))))
#line 1466 "WindowModule.cs"
                                                        {
#line 1466 "WindowModule.cs"
                                                            csharp2cuda_temp_43 = __fadd_rn(__fsub_rn(prob_sum, prob_next), probability);
#line 1466 "WindowModule.cs"
                                                        }
#line 1466 "WindowModule.cs"
                                                        else
#line 1466 "WindowModule.cs"
                                                        {
#line 1466 "WindowModule.cs"
                                                            csharp2cuda_temp_43 = __fadd_rn(__fsub_rn(probability, prob_next), prob_sum);
#line 1466 "WindowModule.cs"
                                                        }
#line 1466 "WindowModule.cs"
                                                        (*(csharp2cuda_temp_41) = __fadd_rn(csharp2cuda_temp_42, csharp2cuda_temp_43));
#line 1469 "WindowModule.cs"
                                                        float* csharp2cuda_temp_44 = &(prob_sum);
#line 1469 "WindowModule.cs"
                                                        (*(csharp2cuda_temp_44) = prob_next);
#line 1471 "WindowModule.cs"
                                                        float term = (window)[index];
                                                        if (compensated_term)
                                                        {
                                                            float term_next = __fadd_rn(term_sum, term);
                                                            float* csharp2cuda_temp_45 = &(term_corr);
#line 1475 "WindowModule.cs"
                                                            float csharp2cuda_temp_46 = *(csharp2cuda_temp_45);
#line 1475 "WindowModule.cs"
                                                            float csharp2cuda_temp_47;
#line 1475 "WindowModule.cs"
                                                            if (((fabsf(term_sum)) >= (fabsf(term))))
#line 1475 "WindowModule.cs"
                                                            {
#line 1475 "WindowModule.cs"
                                                                csharp2cuda_temp_47 = __fadd_rn(__fsub_rn(term_sum, term_next), term);
#line 1475 "WindowModule.cs"
                                                            }
#line 1475 "WindowModule.cs"
                                                            else
#line 1475 "WindowModule.cs"
                                                            {
#line 1475 "WindowModule.cs"
                                                                csharp2cuda_temp_47 = __fadd_rn(__fsub_rn(term, term_next), term_sum);
#line 1475 "WindowModule.cs"
                                                            }
#line 1475 "WindowModule.cs"
                                                            (*(csharp2cuda_temp_45) = __fadd_rn(csharp2cuda_temp_46, csharp2cuda_temp_47));
#line 1478 "WindowModule.cs"
                                                            float* csharp2cuda_temp_48 = &(term_sum);
#line 1478 "WindowModule.cs"
                                                            (*(csharp2cuda_temp_48) = term_next);
#line 1473 "WindowModule.cs"
                                                        }
#line 1472 "WindowModule.cs"
                                                        else
#line 1472 "WindowModule.cs"
                                                        {
#line 1480 "WindowModule.cs"
                                                            if (entropy_form)
                                                            {
                                                                float* csharp2cuda_temp_49 = &(term_sum);
#line 1482 "WindowModule.cs"
                                                                float csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
#line 1482 "WindowModule.cs"
                                                                (*(csharp2cuda_temp_49) = __fsub_rn(csharp2cuda_temp_50, term));
#line 1481 "WindowModule.cs"
                                                            }
#line 1480 "WindowModule.cs"
                                                            else
#line 1485 "WindowModule.cs"
                                                            {
                                                                float* csharp2cuda_temp_51 = &(term_sum);
#line 1486 "WindowModule.cs"
                                                                float csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
#line 1486 "WindowModule.cs"
                                                                (*(csharp2cuda_temp_51) = __fadd_rn(csharp2cuda_temp_52, term));
#line 1485 "WindowModule.cs"
                                                            }
#line 1472 "WindowModule.cs"
                                                        }
#line 1463 "WindowModule.cs"
                                                    }
#line 1461 "WindowModule.cs"
                                                }
#line 1460 "WindowModule.cs"
                                                int* csharp2cuda_temp_40 = &(index);
#line 1460 "WindowModule.cs"
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_40));
#line 1460 "WindowModule.cs"
                                            }
#line 1460 "WindowModule.cs"
                                        }
#line 1490 "WindowModule.cs"
                                        if (((fabsf(__fsub_rn(__fadd_rn(prob_sum, prob_corr), 1.0f))) <= (1E-05f)))
                                        {
                                            if (compensated_term)
#line 1492 "WindowModule.cs"
                                            {
                                                float* csharp2cuda_temp_53 = &(value);
#line 1493 "WindowModule.cs"
                                                (*(csharp2cuda_temp_53) = __fsub_rn(1.0f, __fadd_rn(term_sum, term_corr)));
#line 1492 "WindowModule.cs"
                                            }
#line 1492 "WindowModule.cs"
                                            else
#line 1492 "WindowModule.cs"
                                            {
#line 1494 "WindowModule.cs"
                                                if (entropy_form)
#line 1494 "WindowModule.cs"
                                                {
                                                    float* csharp2cuda_temp_54 = &(value);
#line 1495 "WindowModule.cs"
                                                    float csharp2cuda_temp_55;
#line 1495 "WindowModule.cs"
                                                    if (((source) == (39)))
#line 1495 "WindowModule.cs"
                                                    {
#line 1495 "WindowModule.cs"
                                                        csharp2cuda_temp_55 = __fdiv_rn(term_sum, 0.6931472f);
#line 1495 "WindowModule.cs"
                                                    }
#line 1495 "WindowModule.cs"
                                                    else
#line 1495 "WindowModule.cs"
                                                    {
#line 1495 "WindowModule.cs"
                                                        csharp2cuda_temp_55 = term_sum;
#line 1495 "WindowModule.cs"
                                                    }
#line 1495 "WindowModule.cs"
                                                    (*(csharp2cuda_temp_54) = csharp2cuda_temp_55);
#line 1494 "WindowModule.cs"
                                                }
#line 1494 "WindowModule.cs"
                                                else
#line 1494 "WindowModule.cs"
                                                {
#line 1496 "WindowModule.cs"
                                                    if (((source) == (36)))
#line 1496 "WindowModule.cs"
                                                    {
                                                        float* csharp2cuda_temp_56 = &(value);
#line 1497 "WindowModule.cs"
                                                        float csharp2cuda_temp_57 = __fdiv_rn(mathblocks_natural_logarithm(term_sum), __fsub_rn(1.0f, order));
#line 1497 "WindowModule.cs"
                                                        (*(csharp2cuda_temp_56) = csharp2cuda_temp_57);
#line 1496 "WindowModule.cs"
                                                    }
#line 1496 "WindowModule.cs"
                                                    else
#line 1496 "WindowModule.cs"
                                                    {
#line 1499 "WindowModule.cs"
                                                        float* csharp2cuda_temp_58 = &(value);
#line 1499 "WindowModule.cs"
                                                        float csharp2cuda_temp_59 = __fdiv_rn(__fsub_rn(1.0f, term_sum), __fsub_rn(order, 1.0f));
#line 1499 "WindowModule.cs"
                                                        (*(csharp2cuda_temp_58) = csharp2cuda_temp_59);
#line 1496 "WindowModule.cs"
                                                    }
#line 1494 "WindowModule.cs"
                                                }
#line 1492 "WindowModule.cs"
                                            }
#line 1500 "WindowModule.cs"
                                            bool* csharp2cuda_temp_60 = &(row_valid);
#line 1500 "WindowModule.cs"
                                            (*(csharp2cuda_temp_60) = isfinite(value));
#line 1491 "WindowModule.cs"
                                        }
#line 1453 "WindowModule.cs"
                                    }
#line 1452 "WindowModule.cs"
                                    else
#line 1452 "WindowModule.cs"
                                    {
#line 1503 "WindowModule.cs"
                                        if (((source) == (44)))
                                        {
                                            float* csharp2cuda_temp_61 = &(value);
#line 1505 "WindowModule.cs"
                                            float csharp2cuda_temp_62 = __fdiv_rn(mathblocks_compensated_sum(window, width), ((float)(rows)));
#line 1505 "WindowModule.cs"
                                            (*(csharp2cuda_temp_61) = mathblocks_exponential(csharp2cuda_temp_62));
                                            bool* csharp2cuda_temp_63 = &(row_valid);
#line 1506 "WindowModule.cs"
                                            (*(csharp2cuda_temp_63) = isfinite(value));
#line 1504 "WindowModule.cs"
                                        }
#line 1503 "WindowModule.cs"
                                        else
#line 1509 "WindowModule.cs"
                                        {
#line 1512 "WindowModule.cs"
                                            int first_term = 0;
                                            if (((source) == (28)))
                                            {
                                                while (true)
#line 1515 "WindowModule.cs"
                                                {
#line 1515 "WindowModule.cs"
                                                    bool csharp2cuda_temp_64 = mathblocks_window_includes(held, first_term);
#line 1515 "WindowModule.cs"
                                                    if (!((!(csharp2cuda_temp_64))))
#line 1515 "WindowModule.cs"
                                                        break;
                                                    int* csharp2cuda_temp_65 = &(first_term);
#line 1516 "WindowModule.cs"
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_65));
#line 1515 "WindowModule.cs"
                                                }
#line 1517 "WindowModule.cs"
                                                int* csharp2cuda_temp_66 = &(first_term);
#line 1517 "WindowModule.cs"
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_66));
#line 1514 "WindowModule.cs"
                                            }
#line 1519 "WindowModule.cs"
                                            float sum = 0.0f;
                                            {
#line 1520 "WindowModule.cs"
                                                int index = first_term;
#line 1520 "WindowModule.cs"
                                                while (true)
#line 1520 "WindowModule.cs"
                                                {
#line 1520 "WindowModule.cs"
                                                    if (!(((index) < (width))))
#line 1520 "WindowModule.cs"
                                                        break;
                                                    float* csharp2cuda_temp_68 = &(sum);
#line 1521 "WindowModule.cs"
                                                    float csharp2cuda_temp_69 = *(csharp2cuda_temp_68);
#line 1521 "WindowModule.cs"
                                                    float csharp2cuda_temp_70 = (window)[index];
#line 1521 "WindowModule.cs"
                                                    (*(csharp2cuda_temp_68) = __fadd_rn(csharp2cuda_temp_69, csharp2cuda_temp_70));
#line 1520 "WindowModule.cs"
                                                    int* csharp2cuda_temp_67 = &(index);
#line 1520 "WindowModule.cs"
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_67));
#line 1520 "WindowModule.cs"
                                                }
#line 1520 "WindowModule.cs"
                                            }
#line 1522 "WindowModule.cs"
                                            float* csharp2cuda_temp_71 = &(value);
#line 1522 "WindowModule.cs"
                                            float csharp2cuda_temp_72;
#line 1522 "WindowModule.cs"
                                            if (((source) == (16)))
#line 1522 "WindowModule.cs"
                                            {
#line 1522 "WindowModule.cs"
                                                csharp2cuda_temp_72 = __fdiv_rn(sum, ((float)(rows)));
#line 1522 "WindowModule.cs"
                                            }
#line 1522 "WindowModule.cs"
                                            else
#line 1522 "WindowModule.cs"
                                            {
#line 1522 "WindowModule.cs"
                                                csharp2cuda_temp_72 = sum;
#line 1522 "WindowModule.cs"
                                            }
#line 1522 "WindowModule.cs"
                                            (*(csharp2cuda_temp_71) = csharp2cuda_temp_72);
                                            bool* csharp2cuda_temp_73 = &(row_valid);
#line 1523 "WindowModule.cs"
                                            (*(csharp2cuda_temp_73) = isfinite(value));
#line 1509 "WindowModule.cs"
                                        }
#line 1452 "WindowModule.cs"
                                    }
#line 1451 "WindowModule.cs"
                                }
#line 1439 "WindowModule.cs"
                            }
#line 1438 "WindowModule.cs"
                            else
#line 1438 "WindowModule.cs"
                            {
#line 1527 "WindowModule.cs"
                                bool csharp2cuda_temp_74;
#line 1527 "WindowModule.cs"
                                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
#line 1527 "WindowModule.cs"
                                {
#line 1527 "WindowModule.cs"
                                    csharp2cuda_temp_74 = (!(term_source));
#line 1527 "WindowModule.cs"
                                }
#line 1527 "WindowModule.cs"
                                else
#line 1527 "WindowModule.cs"
                                {
#line 1527 "WindowModule.cs"
                                    csharp2cuda_temp_74 = false;
#line 1527 "WindowModule.cs"
                                }
#line 1527 "WindowModule.cs"
                                if (csharp2cuda_temp_74)
                                {
#line 1530 "WindowModule.cs"
                                    int from = (before)[csharp2cuda_i32_sub(start, low)];
                                    int csharp2cuda_temp_75 = (before)[csharp2cuda_i32_add(csharp2cuda_i32_sub(end, low), 1)];
#line 1531 "WindowModule.cs"
                                    int rows = csharp2cuda_i32_sub(csharp2cuda_temp_75, from);
                                    int csharp2cuda_temp_76 = (present)[end];
#line 1532 "WindowModule.cs"
                                    bool csharp2cuda_temp_77;
#line 1532 "WindowModule.cs"
                                    if (((csharp2cuda_temp_76) != (0)))
#line 1532 "WindowModule.cs"
                                    {
#line 1532 "WindowModule.cs"
                                        csharp2cuda_temp_77 = ((csharp2cuda_i32_sub(width, rows)) <= (missing));
#line 1532 "WindowModule.cs"
                                    }
#line 1532 "WindowModule.cs"
                                    else
#line 1532 "WindowModule.cs"
                                    {
#line 1532 "WindowModule.cs"
                                        csharp2cuda_temp_77 = false;
#line 1532 "WindowModule.cs"
                                    }
#line 1532 "WindowModule.cs"
                                    if (csharp2cuda_temp_77)
                                    {
                                        float* window_a = csharp2cuda_pointer_add(scratch, from);
                                        bool* csharp2cuda_temp_78 = &(row_valid);
#line 1538 "WindowModule.cs"
                                        float* csharp2cuda_temp_79;
#line 1538 "WindowModule.cs"
                                        if (((((void*)(b))) == (((void*)(nullptr)))))
#line 1538 "WindowModule.cs"
                                        {
#line 1538 "WindowModule.cs"
                                            csharp2cuda_temp_79 = window_a;
#line 1538 "WindowModule.cs"
                                        }
#line 1538 "WindowModule.cs"
                                        else
#line 1538 "WindowModule.cs"
                                        {
#line 1538 "WindowModule.cs"
                                            csharp2cuda_temp_79 = csharp2cuda_pointer_add(csharp2cuda_pointer_add(scratch, size), from);
#line 1538 "WindowModule.cs"
                                        }
#line 1544 "WindowModule.cs"
                                        float* csharp2cuda_temp_80 = &(value);
#line 1535 "WindowModule.cs"
                                        bool csharp2cuda_temp_81 = mathblocks_window_value(source, window_a, csharp2cuda_temp_79, csharp2cuda_pointer_add(((int*)(scratch)), from), rows, first_parameter, second_parameter, scratch, csharp2cuda_temp_80);
#line 1535 "WindowModule.cs"
                                        (*(csharp2cuda_temp_78) = csharp2cuda_temp_81);
#line 1547 "WindowModule.cs"
                                        bool csharp2cuda_temp_82;
#line 1547 "WindowModule.cs"
                                        if (row_valid)
#line 1547 "WindowModule.cs"
                                        {
#line 1547 "WindowModule.cs"
                                            bool csharp2cuda_temp_83;
#line 1547 "WindowModule.cs"
                                            if (!(((source) == (49))))
#line 1547 "WindowModule.cs"
                                            {
#line 1547 "WindowModule.cs"
                                                csharp2cuda_temp_83 = ((source) == (50));
#line 1547 "WindowModule.cs"
                                            }
#line 1547 "WindowModule.cs"
                                            else
#line 1547 "WindowModule.cs"
                                            {
#line 1547 "WindowModule.cs"
                                                csharp2cuda_temp_83 = true;
#line 1547 "WindowModule.cs"
                                            }
#line 1547 "WindowModule.cs"
                                            csharp2cuda_temp_82 = csharp2cuda_temp_83;
#line 1547 "WindowModule.cs"
                                        }
#line 1547 "WindowModule.cs"
                                        else
#line 1547 "WindowModule.cs"
                                        {
#line 1547 "WindowModule.cs"
                                            csharp2cuda_temp_82 = false;
#line 1547 "WindowModule.cs"
                                        }
#line 1547 "WindowModule.cs"
                                        if (csharp2cuda_temp_82)
                                        {
                                            int found = csharp2cuda_i32_add(from, csharp2cuda_f64_to_i32(value));
                                            int first_slot = csharp2cuda_i32_sub(start, low);
                                            int lower = first_slot;
                                            int high = csharp2cuda_i32_sub(end, low);
                                            while (true)
#line 1553 "WindowModule.cs"
                                            {
#line 1553 "WindowModule.cs"
                                                if (!(((lower) < (high))))
#line 1553 "WindowModule.cs"
                                                    break;
                                                {
                                                    int csharp2cuda_temp_84 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, lower), 2);
#line 1555 "WindowModule.cs"
                                                    int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_84);
                                                    int csharp2cuda_temp_85 = (before)[csharp2cuda_i32_add(middle, 1)];
#line 1556 "WindowModule.cs"
                                                    if (((csharp2cuda_temp_85) > (found)))
#line 1556 "WindowModule.cs"
                                                    {
                                                        int* csharp2cuda_temp_86 = &(high);
#line 1557 "WindowModule.cs"
                                                        (*(csharp2cuda_temp_86) = middle);
#line 1556 "WindowModule.cs"
                                                    }
#line 1556 "WindowModule.cs"
                                                    else
#line 1556 "WindowModule.cs"
                                                    {
#line 1559 "WindowModule.cs"
                                                        int* csharp2cuda_temp_87 = &(lower);
#line 1559 "WindowModule.cs"
                                                        (*(csharp2cuda_temp_87) = csharp2cuda_i32_add(middle, 1));
#line 1556 "WindowModule.cs"
                                                    }
#line 1554 "WindowModule.cs"
                                                }
#line 1553 "WindowModule.cs"
                                            }
#line 1561 "WindowModule.cs"
                                            float* csharp2cuda_temp_88 = &(value);
#line 1561 "WindowModule.cs"
                                            (*(csharp2cuda_temp_88) = ((float)(csharp2cuda_i32_sub(lower, first_slot))));
#line 1548 "WindowModule.cs"
                                        }
#line 1533 "WindowModule.cs"
                                    }
#line 1528 "WindowModule.cs"
                                }
#line 1438 "WindowModule.cs"
                            }
#line 1566 "WindowModule.cs"
                            bool* csharp2cuda_temp_89 = &(finite);
#line 1566 "WindowModule.cs"
                            bool csharp2cuda_temp_90;
#line 1566 "WindowModule.cs"
                            if (finite)
#line 1566 "WindowModule.cs"
                            {
#line 1566 "WindowModule.cs"
                                bool csharp2cuda_temp_91;
#line 1566 "WindowModule.cs"
                                if (!(((source) == (25))))
#line 1566 "WindowModule.cs"
                                {
#line 1566 "WindowModule.cs"
                                    float csharp2cuda_temp_92 = (a)[end];
#line 1566 "WindowModule.cs"
                                    csharp2cuda_temp_91 = isfinite(csharp2cuda_temp_92);
#line 1566 "WindowModule.cs"
                                }
#line 1566 "WindowModule.cs"
                                else
#line 1566 "WindowModule.cs"
                                {
#line 1566 "WindowModule.cs"
                                    csharp2cuda_temp_91 = true;
#line 1566 "WindowModule.cs"
                                }
#line 1566 "WindowModule.cs"
                                csharp2cuda_temp_90 = csharp2cuda_temp_91;
#line 1566 "WindowModule.cs"
                            }
#line 1566 "WindowModule.cs"
                            else
#line 1566 "WindowModule.cs"
                            {
#line 1566 "WindowModule.cs"
                                csharp2cuda_temp_90 = false;
#line 1566 "WindowModule.cs"
                            }
#line 1566 "WindowModule.cs"
                            bool csharp2cuda_temp_93;
#line 1566 "WindowModule.cs"
                            if (csharp2cuda_temp_90)
#line 1566 "WindowModule.cs"
                            {
#line 1566 "WindowModule.cs"
                                bool csharp2cuda_temp_94;
#line 1566 "WindowModule.cs"
                                if (!(((((void*)(b))) == (((void*)(nullptr))))))
#line 1566 "WindowModule.cs"
                                {
#line 1566 "WindowModule.cs"
                                    float csharp2cuda_temp_95 = (b)[end];
#line 1566 "WindowModule.cs"
                                    csharp2cuda_temp_94 = isfinite(csharp2cuda_temp_95);
#line 1566 "WindowModule.cs"
                                }
#line 1566 "WindowModule.cs"
                                else
#line 1566 "WindowModule.cs"
                                {
#line 1566 "WindowModule.cs"
                                    csharp2cuda_temp_94 = true;
#line 1566 "WindowModule.cs"
                                }
#line 1566 "WindowModule.cs"
                                csharp2cuda_temp_93 = csharp2cuda_temp_94;
#line 1566 "WindowModule.cs"
                            }
#line 1566 "WindowModule.cs"
                            else
#line 1566 "WindowModule.cs"
                            {
#line 1566 "WindowModule.cs"
                                csharp2cuda_temp_93 = false;
#line 1566 "WindowModule.cs"
                            }
#line 1566 "WindowModule.cs"
                            (*(csharp2cuda_temp_89) = csharp2cuda_temp_93);
                            if (sibling)
#line 1567 "WindowModule.cs"
                            {
                                int* csharp2cuda_temp_96 = &((boolean_result)[end]);
#line 1568 "WindowModule.cs"
                                (*(csharp2cuda_temp_96) = row_valid);
#line 1567 "WindowModule.cs"
                            }
#line 1567 "WindowModule.cs"
                            else
#line 1567 "WindowModule.cs"
                            {
#line 1570 "WindowModule.cs"
                                float* csharp2cuda_temp_97 = &((result)[end]);
#line 1570 "WindowModule.cs"
                                float csharp2cuda_temp_98;
#line 1570 "WindowModule.cs"
                                if (row_valid)
#line 1570 "WindowModule.cs"
                                {
#line 1570 "WindowModule.cs"
                                    csharp2cuda_temp_98 = value;
#line 1570 "WindowModule.cs"
                                }
#line 1570 "WindowModule.cs"
                                else
#line 1570 "WindowModule.cs"
                                {
#line 1570 "WindowModule.cs"
                                    csharp2cuda_temp_98 = fill;
#line 1570 "WindowModule.cs"
                                }
#line 1570 "WindowModule.cs"
                                (*(csharp2cuda_temp_97) = csharp2cuda_temp_98);
#line 1567 "WindowModule.cs"
                            }
#line 1434 "WindowModule.cs"
                        }
#line 1433 "WindowModule.cs"
                        int* csharp2cuda_temp_22 = &(end);
#line 1433 "WindowModule.cs"
                        int csharp2cuda_temp_23 = *(csharp2cuda_temp_22);
#line 1433 "WindowModule.cs"
                        (*(csharp2cuda_temp_22) = csharp2cuda_i32_add(csharp2cuda_temp_23, lanes));
#line 1433 "WindowModule.cs"
                    }
#line 1433 "WindowModule.cs"
                }
#line 1572 "WindowModule.cs"
                __syncthreads();
#line 1412 "WindowModule.cs"
            }
#line 1411 "WindowModule.cs"
            long long* csharp2cuda_temp_12 = &(tile);
#line 1411 "WindowModule.cs"
            long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 1411 "WindowModule.cs"
            (*(csharp2cuda_temp_12) = csharp2cuda_i64_add(csharp2cuda_temp_13, ((long long)(blocks))));
#line 1411 "WindowModule.cs"
        }
#line 1411 "WindowModule.cs"
    }
#line 1574 "WindowModule.cs"
    if ((!(finite)))
#line 1574 "WindowModule.cs"
    {
        atomicExch(&((output)->valid), 0);
#line 1574 "WindowModule.cs"
    }
#line 1386 "WindowModule.cs"
}

#line 775 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    int count,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    float* scratch,
    float* value)
#line 786 "WindowModule.cs"
{
    switch (source)
#line 787 "WindowModule.cs"
    {
#line 789 "WindowModule.cs"
        case 0:
            {
                int lag = 0;
                float csharp2cuda_temp_0 = (first_parameter)->scalar_value;
#line 792 "WindowModule.cs"
                int* csharp2cuda_temp_1 = &(lag);
#line 792 "WindowModule.cs"
                bool csharp2cuda_temp_2 = mathblocks_sequence_positive_integer(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 792 "WindowModule.cs"
                bool csharp2cuda_temp_3;
#line 792 "WindowModule.cs"
                if (!((!(csharp2cuda_temp_2))))
#line 792 "WindowModule.cs"
                {
#line 792 "WindowModule.cs"
                    csharp2cuda_temp_3 = ((lag) >= (count));
#line 792 "WindowModule.cs"
                }
#line 792 "WindowModule.cs"
                else
#line 792 "WindowModule.cs"
                {
#line 792 "WindowModule.cs"
                    csharp2cuda_temp_3 = true;
#line 792 "WindowModule.cs"
                }
#line 792 "WindowModule.cs"
                if (csharp2cuda_temp_3)
#line 792 "WindowModule.cs"
                {
                    return false;
#line 792 "WindowModule.cs"
                }
#line 794 "WindowModule.cs"
                float* csharp2cuda_temp_4 = value;
#line 794 "WindowModule.cs"
                (*(csharp2cuda_temp_4) = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), csharp2cuda_i32_sub(count, lag)));
                break;
#line 790 "WindowModule.cs"
            }
#line 797 "WindowModule.cs"
        case 1:
#line 797 "WindowModule.cs"
            {
                float csharp2cuda_temp_5 = (first_parameter)->scalar_value;
#line 798 "WindowModule.cs"
                return mathblocks_window_central_moment(a, count, csharp2cuda_temp_5, value);
#line 797 "WindowModule.cs"
            }
#line 799 "WindowModule.cs"
        case 5:
#line 799 "WindowModule.cs"
        case 6:
#line 799 "WindowModule.cs"
        case 7:
#line 799 "WindowModule.cs"
        case 9:
#line 799 "WindowModule.cs"
        case 10:
#line 799 "WindowModule.cs"
        case 18:
#line 805 "WindowModule.cs"
            {
                if (((count) <= (0)))
#line 806 "WindowModule.cs"
                {
                    return false;
#line 806 "WindowModule.cs"
                }
#line 808 "WindowModule.cs"
                bool csharp2cuda_temp_6;
#line 808 "WindowModule.cs"
                if (!(((source) == (10))))
#line 808 "WindowModule.cs"
                {
#line 808 "WindowModule.cs"
                    csharp2cuda_temp_6 = ((source) == (18));
#line 808 "WindowModule.cs"
                }
#line 808 "WindowModule.cs"
                else
#line 808 "WindowModule.cs"
                {
#line 808 "WindowModule.cs"
                    csharp2cuda_temp_6 = true;
#line 808 "WindowModule.cs"
                }
#line 808 "WindowModule.cs"
                if (csharp2cuda_temp_6)
                {
                    float covariance = mathblocks_statistics_population_covariance(a, b, count);
                    float* csharp2cuda_temp_7 = value;
#line 811 "WindowModule.cs"
                    float csharp2cuda_temp_8;
#line 811 "WindowModule.cs"
                    if (((source) == (10)))
#line 811 "WindowModule.cs"
                    {
#line 811 "WindowModule.cs"
                        csharp2cuda_temp_8 = covariance;
#line 811 "WindowModule.cs"
                    }
#line 811 "WindowModule.cs"
                    else
#line 811 "WindowModule.cs"
                    {
#line 811 "WindowModule.cs"
                        csharp2cuda_temp_8 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
#line 811 "WindowModule.cs"
                    }
#line 811 "WindowModule.cs"
                    (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 809 "WindowModule.cs"
                }
#line 808 "WindowModule.cs"
                else
#line 808 "WindowModule.cs"
                {
#line 815 "WindowModule.cs"
                    if (((source) == (7)))
                    {
                        float* csharp2cuda_temp_9 = value;
#line 817 "WindowModule.cs"
                        (*(csharp2cuda_temp_9) = mathblocks_statistics_linear_slope(a, b, count));
#line 816 "WindowModule.cs"
                    }
#line 815 "WindowModule.cs"
                    else
#line 815 "WindowModule.cs"
                    {
#line 819 "WindowModule.cs"
                        if (((source) == (5)))
                        {
                            float* csharp2cuda_temp_10 = value;
#line 821 "WindowModule.cs"
                            (*(csharp2cuda_temp_10) = mathblocks_statistics_linear_intercept(a, b, count));
#line 820 "WindowModule.cs"
                        }
#line 819 "WindowModule.cs"
                        else
#line 824 "WindowModule.cs"
                        {
                            float correlation = mathblocks_statistics_pearson(a, b, count);
                            float* csharp2cuda_temp_11 = value;
#line 826 "WindowModule.cs"
                            float csharp2cuda_temp_12;
#line 826 "WindowModule.cs"
                            if (((source) == (6)))
#line 826 "WindowModule.cs"
                            {
#line 826 "WindowModule.cs"
                                csharp2cuda_temp_12 = __fmul_rn(correlation, correlation);
#line 826 "WindowModule.cs"
                            }
#line 826 "WindowModule.cs"
                            else
#line 826 "WindowModule.cs"
                            {
#line 826 "WindowModule.cs"
                                csharp2cuda_temp_12 = correlation;
#line 826 "WindowModule.cs"
                            }
#line 826 "WindowModule.cs"
                            (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 824 "WindowModule.cs"
                        }
#line 815 "WindowModule.cs"
                    }
#line 808 "WindowModule.cs"
                }
#line 828 "WindowModule.cs"
                break;
#line 805 "WindowModule.cs"
            }
#line 830 "WindowModule.cs"
        case 11:
#line 830 "WindowModule.cs"
        case 12:
#line 832 "WindowModule.cs"
            return mathblocks_statistics_shape_moment_value(a, count, ((source) == (11)), value);
        case 13:
#line 833 "WindowModule.cs"
        case 14:
#line 833 "WindowModule.cs"
        case 19:
#line 833 "WindowModule.cs"
        case 20:
#line 837 "WindowModule.cs"
            {
                if (((count) <= (0)))
#line 838 "WindowModule.cs"
                {
                    return false;
#line 838 "WindowModule.cs"
                }
#line 840 "WindowModule.cs"
                bool csharp2cuda_temp_13;
#line 840 "WindowModule.cs"
                if (!(((source) == (13))))
#line 840 "WindowModule.cs"
                {
#line 840 "WindowModule.cs"
                    csharp2cuda_temp_13 = ((source) == (19));
#line 840 "WindowModule.cs"
                }
#line 840 "WindowModule.cs"
                else
#line 840 "WindowModule.cs"
                {
#line 840 "WindowModule.cs"
                    csharp2cuda_temp_13 = true;
#line 840 "WindowModule.cs"
                }
#line 840 "WindowModule.cs"
                if (csharp2cuda_temp_13)
                {
                    float* csharp2cuda_temp_14 = value;
#line 842 "WindowModule.cs"
                    (*(csharp2cuda_temp_14) = mathblocks_statistics_standard_deviation(a, count, ((source) == (19))));
                    break;
#line 841 "WindowModule.cs"
                }
#line 845 "WindowModule.cs"
                float* csharp2cuda_temp_15 = value;
#line 845 "WindowModule.cs"
                (*(csharp2cuda_temp_15) = mathblocks_statistics_variance(a, count, ((source) == (20))));
                break;
#line 837 "WindowModule.cs"
            }
#line 848 "WindowModule.cs"
        case 17:
#line 848 "WindowModule.cs"
            {
                float* csharp2cuda_temp_16 = value;
#line 849 "WindowModule.cs"
                (*(csharp2cuda_temp_16) = mathblocks_root_mean_square(a, count));
                break;
#line 848 "WindowModule.cs"
            }
#line 851 "WindowModule.cs"
        case 23:
#line 851 "WindowModule.cs"
        case 24:
#line 853 "WindowModule.cs"
            return mathblocks_statistics_weighted_value(a, b, count, count, ((source) == (24)), value);
        case 25:
#line 854 "WindowModule.cs"
            {
                float* csharp2cuda_temp_17 = value;
#line 855 "WindowModule.cs"
                (*(csharp2cuda_temp_17) = mathblocks_sequence_longest_run_value(flags, count));
                return true;
#line 854 "WindowModule.cs"
            }
#line 857 "WindowModule.cs"
        case 26:
            return mathblocks_sequence_decline_value(a, count, false, value);
        case 27:
            return mathblocks_window_relative_decline(a, count, value);
        case 29:
            return mathblocks_sequence_variation_value(a, count, 2.0f, false, value);
        case 31:
            return mathblocks_sequence_variation_value(a, count, 1.0f, true, value);
        case 32:
#line 865 "WindowModule.cs"
        case 33:
#line 865 "WindowModule.cs"
            {
#line 867 "WindowModule.cs"
                float* csharp2cuda_temp_18 = value;
#line 867 "WindowModule.cs"
                (*(csharp2cuda_temp_18) = mathblocks_sequence_sign_change_value(a, count, ((source) == (32))));
                return true;
#line 865 "WindowModule.cs"
            }
#line 869 "WindowModule.cs"
        case 34:
#line 869 "WindowModule.cs"
            {
                float* csharp2cuda_temp_19 = value;
#line 873 "WindowModule.cs"
                float csharp2cuda_temp_20 = (first_parameter)->scalar_value;
                int csharp2cuda_temp_21 = (second_parameter)->boolean_value;
#line 870 "WindowModule.cs"
                (*(csharp2cuda_temp_19) = mathblocks_sequence_first_passage_value(a, count, csharp2cuda_temp_20, ((csharp2cuda_temp_21) != (0))));
#line 875 "WindowModule.cs"
                return true;
#line 869 "WindowModule.cs"
            }
#line 876 "WindowModule.cs"
        case 40:
#line 876 "WindowModule.cs"
        case 41:
#line 878 "WindowModule.cs"
            {
                float sum = mathblocks_compensated_sum(a, count);
                float* csharp2cuda_temp_22 = value;
#line 880 "WindowModule.cs"
                float csharp2cuda_temp_23;
#line 880 "WindowModule.cs"
                if (((source) == (41)))
#line 880 "WindowModule.cs"
                {
#line 880 "WindowModule.cs"
                    csharp2cuda_temp_23 = __fdiv_rn(sum, ((float)(count)));
#line 880 "WindowModule.cs"
                }
#line 880 "WindowModule.cs"
                else
#line 880 "WindowModule.cs"
                {
#line 880 "WindowModule.cs"
                    csharp2cuda_temp_23 = sum;
#line 880 "WindowModule.cs"
                }
#line 880 "WindowModule.cs"
                (*(csharp2cuda_temp_22) = csharp2cuda_temp_23);
                break;
#line 878 "WindowModule.cs"
            }
#line 883 "WindowModule.cs"
        case 42:
#line 883 "WindowModule.cs"
        case 43:
#line 885 "WindowModule.cs"
            {
                if (((count) <= (0)))
#line 886 "WindowModule.cs"
                {
                    return false;
#line 886 "WindowModule.cs"
                }
#line 888 "WindowModule.cs"
                float selected = (a)[0];
                {
#line 889 "WindowModule.cs"
                    int index = 1;
#line 889 "WindowModule.cs"
                    while (true)
#line 889 "WindowModule.cs"
                    {
#line 889 "WindowModule.cs"
                        if (!(((index) < (count))))
#line 889 "WindowModule.cs"
                            break;
                        float* csharp2cuda_temp_25 = &(selected);
#line 890 "WindowModule.cs"
                        float csharp2cuda_temp_26;
#line 890 "WindowModule.cs"
                        if (((source) == (43)))
#line 890 "WindowModule.cs"
                        {
                            float csharp2cuda_temp_27 = (a)[index];
#line 890 "WindowModule.cs"
                            csharp2cuda_temp_26 = mathblocks_maximum(selected, csharp2cuda_temp_27);
#line 890 "WindowModule.cs"
                        }
#line 890 "WindowModule.cs"
                        else
#line 890 "WindowModule.cs"
                        {
#line 892 "WindowModule.cs"
                            float csharp2cuda_temp_28 = (a)[index];
#line 890 "WindowModule.cs"
                            csharp2cuda_temp_26 = mathblocks_minimum(selected, csharp2cuda_temp_28);
#line 890 "WindowModule.cs"
                        }
#line 890 "WindowModule.cs"
                        (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
#line 889 "WindowModule.cs"
                        int* csharp2cuda_temp_24 = &(index);
#line 889 "WindowModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 889 "WindowModule.cs"
                    }
#line 889 "WindowModule.cs"
                }
#line 893 "WindowModule.cs"
                float* csharp2cuda_temp_29 = value;
#line 893 "WindowModule.cs"
                (*(csharp2cuda_temp_29) = selected);
                return true;
#line 885 "WindowModule.cs"
            }
#line 896 "WindowModule.cs"
        case 45:
#line 896 "WindowModule.cs"
            {
                float* csharp2cuda_temp_30 = value;
#line 897 "WindowModule.cs"
                (*(csharp2cuda_temp_30) = mathblocks_compensated_absolute_sum(a, count));
                break;
#line 896 "WindowModule.cs"
            }
#line 899 "WindowModule.cs"
        case 46:
#line 899 "WindowModule.cs"
            {
                float* csharp2cuda_temp_31 = value;
#line 900 "WindowModule.cs"
                (*(csharp2cuda_temp_31) = mathblocks_l2_norm(a, count));
                break;
#line 899 "WindowModule.cs"
            }
#line 902 "WindowModule.cs"
        case 49:
#line 902 "WindowModule.cs"
        case 50:
#line 904 "WindowModule.cs"
            return mathblocks_vector_arg_extreme_value(a, count, ((source) == (49)), value);
        case 52:
            return mathblocks_window_standardize_last(a, count, value);
        default:
            return false;
#line 787 "WindowModule.cs"
    }
#line 910 "WindowModule.cs"
    float csharp2cuda_temp_32 = *(value);
#line 910 "WindowModule.cs"
    return isfinite(csharp2cuda_temp_32);
#line 786 "WindowModule.cs"
}

#line 222 "WindowModule.cs"
__device__ float mathblocks_window_warp_shuffle(float value, int offset)
#line 224 "WindowModule.cs"
{
#line 226 "WindowModule.cs"
    int csharp2cuda_temp_0 = __shfl_down_sync(4294967295u, __float_as_int(value), ((unsigned int)(offset)), 32);
#line 225 "WindowModule.cs"
    return __int_as_float(csharp2cuda_temp_0);
#line 224 "WindowModule.cs"
}

#line 210 "WindowModule.cs"
__device__ long long mathblocks_window_warp_sum(long long value, int lanes)
#line 212 "WindowModule.cs"
{
    {
#line 213 "WindowModule.cs"
        int offset = csharp2cuda_i32_div(lanes, 2);
#line 213 "WindowModule.cs"
        while (true)
#line 213 "WindowModule.cs"
        {
#line 213 "WindowModule.cs"
            if (!(((offset) > (0))))
#line 213 "WindowModule.cs"
                break;
            {
                int low = __shfl_down_sync(4294967295u, csharp2cuda_i32_from_bits(value), ((unsigned int)(offset)), 32);
                int high = __shfl_down_sync(4294967295u, csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(value, 32)), ((unsigned int)(offset)), 32);
                long long* csharp2cuda_temp_2 = &(value);
#line 217 "WindowModule.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_i64_from_bits(((((unsigned long long)(value))) + (((csharp2cuda_u64_shl(((unsigned long long)(((unsigned int)(high)))), 32)) | (((unsigned long long)(((unsigned int)(low))))))))));
#line 214 "WindowModule.cs"
            }
#line 213 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(offset);
#line 213 "WindowModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 213 "WindowModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_div(csharp2cuda_temp_1, 2));
#line 213 "WindowModule.cs"
        }
#line 213 "WindowModule.cs"
    }
#line 219 "WindowModule.cs"
    return value;
#line 212 "WindowModule.cs"
}