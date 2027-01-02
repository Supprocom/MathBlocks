using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

internal static class MathBlockPrimitives
{
    public const float PI = MathF.PI;
    /// <summary>2^24: the largest range in which float holds every integer.</summary>
    public const float LargestExactIntegerRange = 16777216f;
    /// <summary>One: the largest value of a probability, a damping weight or a smoothing weight.</summary>
    public const float WholeShare = MathBlockSampleSizes.Single;
    /// <summary>The constant e in single precision.</summary>
    public const float E = MathF.E;
    /// <summary>How far from 1 the sum of a probability distribution may be.</summary>
    public const float DistributionSumTolerance = 1e-5f;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static bool IsDistributionSum(float sum)
    {
        var deviation = MathBlockBits32.Abs(sum - WholeShare);
        if (deviation <= DistributionSumTolerance)
            return true;
        MathBlockTrace.RecordLimit(
            300,
            BitConverter.SingleToInt32Bits(deviation),
            BitConverter.SingleToInt32Bits(DistributionSumTolerance));
        return false;
    }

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
    public static float CopySign(float magnitude, float sign) => MathF.CopySign(magnitude, sign);

    public static int Sign(float value) => MathBlockBits32.Sign(value);

    // IEEE 754-2019 minimum and maximum: a NaN operand gives the canonical NaN, and -0 is less than +0. These are the base library's MathF.Min and MathF.Max
    // behind a NaN test, with the bits of the bit-level reference (MathBlockBits32).
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Min(float left, float right) => IsNaN(left) || IsNaN(right) ? NaN : MathF.Min(left, right);

    public static int Min(int left, int right) => left < right ? left : right;

    public static long Min(long left, long right) => left < right ? left : right;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Max(float left, float right) => IsNaN(left) || IsNaN(right) ? NaN : MathF.Max(left, right);

    public static int Max(int left, int right) => left > right ? left : right;

    public static long Max(long left, long right) => left > right ? left : right;

    public static float Clamp(float value, float lower, float upper)
    {
        if (lower > upper)
            throw new ArgumentException("The lower limit exceeds the upper limit.");
        return value < lower ? lower : value > upper ? upper : value;
    }

    // Truncate, Floor, Ceiling and Round return a NaN operand with its bits: the NaN test comes before the base library's rounding, because the hardware
    // instruction quiets a signalling NaN.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Truncate(float value) => MathBlockBits32.IsNaN(value) ? value : MathF.Truncate(value);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Floor(float value) => MathBlockBits32.IsNaN(value) ? value : MathF.Floor(value);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Ceiling(float value) => MathBlockBits32.IsNaN(value) ? value : MathF.Ceiling(value);

    // Half to even.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Round(float value) => MathBlockBits32.IsNaN(value) ? value : MathF.Round(value, MidpointRounding.ToEven);

    public static float Round(float value, MidpointRounding mode)
    {
        if (mode != MidpointRounding.ToEven)
            throw new ArgumentOutOfRangeException(nameof(mode));
        return Round(value);
    }

    // IEEE 754 requires the square root to be correctly rounded, so the base library's MathF.Sqrt (the hardware
    // instruction) and CUDA's single-precision sqrt give the same bits for every input.
    public static float Sqrt(float value)
    {
        if (value == 0f || IsPositiveInfinity(value))
            return value;
        if (value < 0f || IsNaN(value))
            return QuietNaN();
        return MathF.Sqrt(value);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static int ILogB(float value) => MathF.ILogB(value);

    // value * 2^exponent rounded once to nearest, ties to even (IEEE 754 scaleB, C ldexp), including subnormal results.
    public static float ScaleB(float value, int exponent) => MathBlockBits32.ScaleB(value, exponent);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static bool IsFinite(float value) => MathBlockBits32.IsFinite(value);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static bool IsNaN(float value) => float.IsNaN(value);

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

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static uint ToBits(float value) => BitConverter.SingleToUInt32Bits(value);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static float FromBits(uint value) => BitConverter.UInt32BitsToSingle(value);
}
