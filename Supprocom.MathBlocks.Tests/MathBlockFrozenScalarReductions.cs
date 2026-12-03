namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The single-precision exponential, natural logarithm and power exactly as they were before the bit-level argument reduction and reconstruction (feat/precision-modes 10eae16,
/// ScalarMathBlocks.cs): the reference the new implementations must match bit for bit. The library's primitives are internal, so each call is replaced by the bit-level reference of
/// the same operation (floor, the exponent of the leading bit, exact scaling by a power of two), which the proofs of the bit-level primitives show equal to the hardware candidates.
/// </summary>
internal static class MathBlockFrozenScalarReductions
{
    private static float PositiveInfinity => MathBlockBits32.FromBits(0x7f80_0000u);

    private static float NegativeInfinity => MathBlockBits32.FromBits(0xff80_0000u);

    private static float QuietNaN => MathBlockBits32.FromBits(0x7fc0_0000u);

    internal static float Exponential(float value)
    {
        // Above the logarithm of the largest single the result is infinite; below the logarithm of half the smallest subnormal it is zero.
        if (value > 88.72283905206835f)
            return PositiveInfinity;
        if (value < -103.97208065307015f)
            return 0f;

        var result = ReduceExponential(value, out var exponent);
        return MathBlockBits32.ScaleB(result, exponent);
    }

    private static float ReduceExponential(float value, out int exponent)
    {
        var exponentValue = MathBlockBits32.Floor(1.44269504088896340736f * value + 0.5f);
        exponent = (int)exponentValue;
        var reduced = value - exponentValue * 0.693359375f;
        reduced -= exponentValue * -0.000212194440054690582768f;
        var square = reduced * reduced;
        var numerator = reduced * ((
            0.000126177193074810590878f * square + 0.03029944077074419613f) * square + 1f);
        var denominator = (((
            0.00000300198505138664455042f * square + 0.00252448340349684104192f) * square +
            0.227265548208155028766f) * square + 2f);
        return 1f + 2f * numerator / (denominator - numerator);
    }

    internal static float NaturalLogarithm(float value)
    {
        if (value == 0f)
            return NegativeInfinity;
        if (value < 0f || MathBlockBits32.IsNaN(value))
            return QuietNaN;
        if (MathBlockBits32.ToBits(value) == 0x7f80_0000u)
            return PositiveInfinity;

        var exponent = MathBlockBits32.ILogB(value) + 1;
        var reduced = MathBlockBits32.ScaleB(value, -exponent);
        if (reduced < 0.70710678118654752440f)
        {
            exponent--;
            reduced = 2f * reduced - 1f;
        }
        else
        {
            reduced -= 1f;
        }

        var square = reduced * reduced;
        var numerator = (((((
            0.000101875663804580931796f * reduced + 0.497494994976747001425f) * reduced +
            4.70579119878881725854f) * reduced + 14.4989225341610930846f) * reduced +
            17.9368678507819816313f) * reduced + 7.70838733755885391666f);
        var denominator = (((((
            reduced + 11.2873587189167450590f) * reduced + 45.2279145837532221105f) * reduced +
            82.9875266912776603211f) * reduced + 71.1544750618563894466f) * reduced +
            23.1251620126765340583f);
        var correction = reduced * (square * numerator / denominator);
        correction -= exponent * 0.000212194440054690582768f;
        correction -= 0.5f * square;
        return reduced + correction + exponent * 0.693359375f;
    }

    internal static float Power(float value, float exponent)
    {
        if (exponent == MathBlockBits32.Truncate(exponent) && MathBlockBits32.Abs(exponent) <= long.MaxValue)
            return IntegerPower(value, (long)exponent);
        if (value < 0f)
            return QuietNaN;
        if (value == 0f)
            return exponent > 0f ? 0f : PositiveInfinity;
        return Exponential(exponent * NaturalLogarithm(value));
    }

    private static float IntegerPower(float value, long exponent)
    {
        if (exponent == 0)
            return 1f;
        var negative = exponent < 0;
        var remaining = negative ? unchecked((ulong)(-(exponent + 1)) + 1ul) : (ulong)exponent;
        var powerBase = value;
        var result = 1f;
        while (remaining != 0ul)
        {
            if ((remaining & 1ul) != 0ul)
                result *= powerBase;
            remaining >>= 1;
            if (remaining != 0ul)
                powerBase *= powerBase;
        }

        return negative ? 1f / result : result;
    }
}
