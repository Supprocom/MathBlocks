using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

internal static class MathBlockPrimitives
{
    // UGG override: UGG7001
    // Why: the constant pi in single precision.
    public const float PI = 3.141592653589793238462643383279502884f;
    /// <summary>2^24: the largest range in which float holds every integer.</summary>
    // UGG override: UGG7001
    // Why: 2^24, up to which every integer is a single.
    public const float LargestExactIntegerRange = 16777216f;
    /// <summary>The largest magnitude for which sine, cosine and tangent have a value (2^24); beyond it, and for NaN and the infinities, the row is invalid.</summary>
    // UGG override: UGG7001
    // Why: the single trigonometric domain is every argument that is still an exact integer range value, 2^24.
    public const float TrigonometricArgumentLimit = LargestExactIntegerRange;
    // UGG override: UGG7001
    // Why: one, the largest value of a probability, a damping factor or a smoothing factor.
    public const float WholeShare = 1f;
    /// <summary>How far from 1 the sum of a probability distribution may be.</summary>
    // UGG override: UGG7001
    // Why: the published tolerance of a distribution's sum, and the constant e in single precision.
    public const float
        DistributionSumTolerance = 1e-5f,
        E = 2.718281828459045235360287471352662498f;

    public static float PositiveInfinity => FromBits(0x7f80_0000u);
    public static float NegativeInfinity => FromBits(0xff80_0000u);
    public static float NaN => FromBits(0x7fc0_0000u);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Abs(float value) => MathBlockBits32.Abs(value);

    public static int Abs(int value)
    {
        if (value >= 0)
            return value;
        if (value == int.MinValue)
            throw new OverflowException("The absolute integer value exceeds Int32.");
        return -value;
    }

    public static long Abs(long value)
    {
        if (value >= 0L)
            return value;
        if (value == long.MinValue)
            throw new OverflowException("The absolute integer value exceeds Int64.");
        return -value;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float CopySign(float magnitude, float sign) =>
        MathBlockImplementationChoices.CopySignSingle == MathBlockImplementation.Hardware
            ? MathF.CopySign(magnitude, sign)
            : MathBlockBits32.CopySign(magnitude, sign);

    public static int Sign(float value) => MathBlockBits32.Sign(value);

    // IEEE 754-2019 minimum and maximum: a NaN operand gives the canonical NaN, and -0 is less than +0. The implementation is the one the choice table names for
    // this CPU: the bit-level reference, or the base library's MathF.Min with the NaN test of the reference (proven bit-identical over every operand class).
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Min(float left, float right)
    {
        if (MathBlockImplementationChoices.MinSingle == MathBlockImplementation.Hybrid)
            return IsNaN(left) || IsNaN(right) ? NaN : MathF.Min(left, right);
        return MathBlockBits32.Min(left, right);
    }

    public static int Min(int left, int right) => left < right ? left : right;

    public static long Min(long left, long right) => left < right ? left : right;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Max(float left, float right)
    {
        if (MathBlockImplementationChoices.MaxSingle == MathBlockImplementation.Hybrid)
            return IsNaN(left) || IsNaN(right) ? NaN : MathF.Max(left, right);
        return MathBlockBits32.Max(left, right);
    }

    public static int Max(int left, int right) => left > right ? left : right;

    public static long Max(long left, long right) => left > right ? left : right;

    public static float Clamp(float value, float lower, float upper)
    {
        if (lower > upper)
            throw new ArgumentException("The lower limit exceeds the upper limit.");
        return value < lower ? lower : value > upper ? upper : value;
    }

    // Truncate, Floor, Ceiling and Round return a NaN operand with its bits. The hybrid implementations are the base library's rounding with that test of the
    // reference first, because the hardware instruction quiets a signalling NaN; the choice table names the implementation for this CPU.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Truncate(float value)
    {
        if (MathBlockImplementationChoices.TruncateSingle == MathBlockImplementation.Hybrid)
            return MathBlockBits32.IsNaN(value) ? value : MathF.Truncate(value);
        return MathBlockBits32.Truncate(value);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Floor(float value)
    {
        if (MathBlockImplementationChoices.FloorSingle == MathBlockImplementation.Hybrid)
            return MathBlockBits32.IsNaN(value) ? value : MathF.Floor(value);
        return MathBlockBits32.Floor(value);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Ceiling(float value)
    {
        if (MathBlockImplementationChoices.CeilingSingle == MathBlockImplementation.Hybrid)
            return MathBlockBits32.IsNaN(value) ? value : MathF.Ceiling(value);
        return MathBlockBits32.Ceiling(value);
    }

    // Half to even.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Round(float value)
    {
        if (MathBlockImplementationChoices.RoundSingle == MathBlockImplementation.Hybrid)
            return MathBlockBits32.IsNaN(value) ? value : MathF.Round(value, MidpointRounding.ToEven);
        return MathBlockBits32.Round(value);
    }

    public static float Round(float value, MidpointRounding mode)
    {
        if (mode != MidpointRounding.ToEven)
            throw new ArgumentOutOfRangeException(nameof(mode));
        return Round(value);
    }

    // IEEE 754 requires the square root to be correctly rounded, so the base library's MathF.Sqrt (the hardware
    // instruction) and CUDA's single-precision sqrt give the same bits for every input. It is the one member of
    // the base library's math classes that the library calls.
    public static float Sqrt(float value)
    {
        if (value == 0f || IsPositiveInfinity(value))
            return value;
        if (value < 0f || IsNaN(value))
            return QuietNaN();
        return MathF.Sqrt(value);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static int ILogB(float value) =>
        MathBlockImplementationChoices.ILogBSingle == MathBlockImplementation.Hardware ? MathF.ILogB(value) : MathBlockBits32.ILogB(value);

    // value * 2^exponent rounded once to nearest, ties to even (IEEE 754 scaleB, C ldexp), including subnormal results.
    public static float ScaleB(float value, int exponent) => MathBlockBits32.ScaleB(value, exponent);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static bool IsFinite(float value) => MathBlockBits32.IsFinite(value);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static bool IsNaN(float value) =>
        MathBlockImplementationChoices.IsNaNSingle == MathBlockImplementation.Hardware ? float.IsNaN(value) : MathBlockBits32.IsNaN(value);

    public static bool IsPositiveInfinity(float value) => ToBits(value) == MathBlockBits32.ExponentMask;

    public static int FloorLog2(uint value)
    {
        ArgumentOutOfRangeException.ThrowIfEqual(value, 0u);
        var result = 0;
        while ((value >>= 1) != 0u)
            result++;
        return result;
    }

    public static int PopulationCount(uint value)
    {
        var result = 0;
        while (value != 0u)
        {
            value &= value - 1u;
            result++;
        }
        return result;
    }

    private static float QuietNaN() => FromBits(0x7fc0_0000u);

    // UGG override: UGG4002
    // Why: a float and a uint have the same size, and every bit pattern is a value of both.
    internal static unsafe uint ToBits(float value) => *(uint*)&value;
    // UGG override: UGG4002
    // Why: a float and a uint have the same size, and every bit pattern is a value of both.
    internal static unsafe float FromBits(uint value) => *(float*)&value;
}
