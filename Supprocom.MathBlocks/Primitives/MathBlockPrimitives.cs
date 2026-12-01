using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

internal static class MathBlockPrimitives
{
    public const float PI = 3.141592653589793238462643383279502884f;
    /// <summary>The largest magnitude for which sine, cosine and tangent have a value (2^24); beyond it, and for NaN and the infinities, the row is invalid.</summary>
    public const float TrigonometricArgumentLimit = 16777216f;
    public const float E = 2.718281828459045235360287471352662498f;

    public static float PositiveInfinity => FromBits(0x7f80_0000u);
    public static float NegativeInfinity => FromBits(0xff80_0000u);
    public static float NaN => FromBits(0x7fc0_0000u);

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
            return MathBlockBits32.IsNaN(left) || MathBlockBits32.IsNaN(right) ? NaN : MathF.Min(left, right);
        return MathBlockBits32.Min(left, right);
    }

    public static int Min(int left, int right) => left < right ? left : right;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Max(float left, float right)
    {
        if (MathBlockImplementationChoices.MaxSingle == MathBlockImplementation.Hybrid)
            return MathBlockBits32.IsNaN(left) || MathBlockBits32.IsNaN(right) ? NaN : MathF.Max(left, right);
        return MathBlockBits32.Max(left, right);
    }

    public static int Max(int left, int right) => left > right ? left : right;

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

    public static float Exp(float value) => MathBlockScalar.Exponential(value);
    public static float Log(float value) => MathBlockScalar.NaturalLogarithm(value);
    public static float Log2(float value) => MathBlockScalar.BinaryLogarithm(value);
    public static float Pow(float value, float exponent) => MathBlockScalar.Power(value, exponent);
    public static float Sin(float value) => MathBlockScalar.Sine(value);
    public static float Cos(float value) => MathBlockScalar.Cosine(value);
    public static float Atan2(float y, float x) => MathBlockScalar.ArcTangent2(y, x);
    public static float Cbrt(float value) => MathBlockScalar.CubeRoot(value);

    public static float Asin(float value)
    {
        if (value < -1f || value > 1f || IsNaN(value))
            return QuietNaN();
        return Atan2(value, Sqrt((1f - value) * (1f + value)));
    }

    public static float Acos(float value)
    {
        if (value < -1f || value > 1f || IsNaN(value))
            return QuietNaN();
        return Atan2(Sqrt((1f - value) * (1f + value)), value);
    }

    public static bool IsFinite(float value) => MathBlockBits32.IsFinite(value);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static bool IsNaN(float value) =>
        MathBlockImplementationChoices.IsNaNSingle == MathBlockImplementation.Hardware ? float.IsNaN(value) : MathBlockBits32.IsNaN(value);

    public static bool IsPositiveInfinity(float value) => ToBits(value) == 0x7f80_0000u;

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

    internal static unsafe uint ToBits(float value) => *(uint*)&value;
    internal static unsafe float FromBits(uint value) => *(float*)&value;
}
