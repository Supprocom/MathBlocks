using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

public static partial class MathBlockScalar
{
    // UGG override: UGG7001
    // Why: the range splits of the arctangent, sine, exponential and logarithm reductions and the largest exponent field of a normal single.
    private const float TangentThreeEighthsPi = 2.4142135623730950488f, TangentEighthPi = 0.4142135623730950488f, QuarterPi = 0.78539816339744830962f,
        ExponentialOverflow = 88.72283905206835f, ExponentialUnderflow = -103.97208065307015f, SquareRootHalf = 0.70710678118654752440f;

    // UGG override: UGG7001
    // Why: 254 is the exponent field of the largest finite single; a result beyond it is scaled by the general path.
    private const uint LargestNormalExponentField = 254u;

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static float DeterministicArcTangent(float value)
    {
        // Odd function: f(-0) = -0 and f(+0) = +0, as IEEE 754 gives it.
        if (value == 0f)
            return value;
        var sign = value < 0f ? -1f : 1f;
        var x = Math.Abs(value);
        var offset = 0f;
        if (x > TangentThreeEighthsPi)
        {
            offset = Math.PI / 2f;
            x = -1f / x;
        }
        else if (x > TangentEighthPi)
        {
            offset = Math.PI / 4f;
            x = (x - 1f) / (x + 1f);
        }

        var z = x * x;
        var numerator = ((((
            -0.8750608600031904122785f * z - 16.15753718733365076637f) * z -
            75.00855792314704667340f) * z - 122.8866684490136173410f) * z -
            64.85021904942025371773f);
        var denominator = (((((
            z + 24.85846490142306297962f) * z + 165.0270098316988542046f) * z +
            432.8810604912902668951f) * z + 485.3903996359136964868f) * z +
            194.5506571482613964425f);
        return sign * (offset + x + x * z * numerator / denominator);
    }

    // UGG override: UGG7001
    // Why: the count of quarter turns is split at 2^12 into two halves that are each exact in single precision; this keeps the low one.
    private const int LowQuarterTurnBits = 4095;

    // UGG override: UGG7001
    // Why: exponentiation by squaring consumes one bit of the exponent per step.
    private const int SquaringStepBits = 1;

    // Sine and cosine reduce the argument by quarter turns. pi/2 is split into seven pieces of at most 12 significant bits each (84 bits;
    // the pieces are 3217/2^11, -2391/2^29, -3829/2^42, 1121/2^54, 3377/2^69, 1587/2^82 and 1303/2^96, the signed remainders of rounding each
    // step to 12 bits, so the last piece leaves 8.5e-32 of pi/2 out), and the quarter-turn count n < 2^24 is split into two 12-bit halves,
    // n = high + low. Every product of a half with a piece has at most 24 significant bits, so it is exact. The first three subtractions
    // (high and low times the first piece, high times the second) are exact too: the result is a multiple of the smaller quantum and below 2^13.
    // The remaining products are at most 0.02; they are summed from the smallest to the largest and subtracted once, so the reduced argument
    // has the error of one rounding, at most 3.1e-8 over every float tried. The count comes from a single-precision product, which can be off
    // by one above 2^23; a second pass with the count corrected by the sign test of the first pass's reduced argument (selects, no loop)
    // restores |reduced| <= 0.82, so the cost is the same for every argument. The pieces are derived in the tests (TrigonometricReductionTests).
    private static int DeterministicQuarterTurns(float x)
    {
        var count = (int)(x * 0.63661975f + 0.5f);
        var high = (float)((count >> 12) << 12);
        var low = (float)(count & LowQuarterTurnBits);
        var leading = ((x - high * 1.5708008f) - low * 1.5708008f) - high * -4.4535846e-06f;
        var correction = (leading > QuarterPi ? 1 : 0) - (leading < -QuarterPi ? 1 : 0);
        return count + correction;
    }

    private static float DeterministicReduceByQuarterTurns(float x, int count)
    {
        var high = (float)((count >> 12) << 12);
        var low = (float)(count & LowQuarterTurnBits);
        var leading = ((x - high * 1.5708008f) - low * 1.5708008f) - high * -4.4535846e-06f;
        var trailing = low * 1.6446172e-26f + high * 1.6446172e-26f;
        trailing = trailing + low * 3.281839e-22f;
        trailing = trailing + high * 3.281839e-22f;
        trailing = trailing + low * 5.7208605e-18f;
        trailing = trailing + high * 5.7208605e-18f;
        trailing = trailing + low * 6.2228e-14f;
        trailing = trailing + high * 6.2228e-14f;
        trailing = trailing + low * -8.706138e-10f;
        trailing = trailing + high * -8.706138e-10f;
        trailing = trailing + low * -4.4535846e-06f;
        return leading - trailing;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static float DeterministicSine(float value)
    {
        // Odd function: f(-0) = -0 and f(+0) = +0, as IEEE 754 gives it.
        if (value == 0f)
            return value;
        var sign = 1f;
        var x = value;
        if (x < 0f)
        {
            sign = -1f;
            x = -x;
        }
        // Beyond the domain, and for NaN and the infinities, there is no value.
        if (!(x <= Math.TrigonometricArgumentLimit))
            return Math.NaN;
        var count = DeterministicQuarterTurns(x);
        var reduced = DeterministicReduceByQuarterTurns(x, count);
        var quadrant = count & 3;
        if ((quadrant & 2) != 0)
            sign = -sign;
        var square = reduced * reduced;
        if ((quadrant & 1) != 0)
        {
            var polynomial = (((((
                -0.0000000000113585365213876817300f * square +
                0.00000000208757008419747316778f) * square -
                0.000000275573141792967388112f) * square +
                0.0000248015872888517045348f) * square -
                0.00138888888888730564116f) * square +
                0.0416666666666665929218f);
            return sign * (1f - 0.5f * square + square * square * polynomial);
        }
        var sinePolynomial = (((((
            0.000000000158962301576546568060f * square -
            0.0000000250507477628578072866f) * square +
            0.00000275573136213857245213f) * square -
            0.000198412698295895385996f) * square +
            0.00833333333332211858878f) * square -
            0.166666666666666307295f);
        return sign * (reduced + reduced * square * sinePolynomial);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static float DeterministicCosine(float value)
    {
        var x = Math.Abs(value);
        // Beyond the domain, and for NaN and the infinities, there is no value.
        if (!(x <= Math.TrigonometricArgumentLimit))
            return Math.NaN;
        var count = DeterministicQuarterTurns(x);
        var reduced = DeterministicReduceByQuarterTurns(x, count);
        var quadrant = count & 3;
        var sign = 1f;
        if (((quadrant + 1) & 2) != 0)
            sign = -sign;
        var square = reduced * reduced;
        if ((quadrant & 1) != 0)
        {
            var sinePolynomial = (((((
                0.000000000158962301576546568060f * square -
                0.0000000250507477628578072866f) * square +
                0.00000275573136213857245213f) * square -
                0.000198412698295895385996f) * square +
                0.00833333333332211858878f) * square -
                0.166666666666666307295f);
            return sign * (reduced + reduced * square * sinePolynomial);
        }
        var polynomial = (((((
            -0.0000000000113585365213876817300f * square +
            0.00000000208757008419747316778f) * square -
            0.000000275573141792967388112f) * square +
            0.0000248015872888517045348f) * square -
            0.00138888888888730564116f) * square +
            0.0416666666666665929218f);
        return sign * (1f - 0.5f * square + square * square * polynomial);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static float DeterministicExponential(float value)
    {
        // Above the logarithm of the largest single the result is infinite; below the logarithm of half the smallest subnormal it is zero.
        if (value > ExponentialOverflow)
            return Math.PositiveInfinity;
        if (value < ExponentialUnderflow)
            return 0f;

        var result = ReduceExponential(value, out var exponent);
        // The result is e^r for |r| of at most 0.35, so it is NaN or a normal number between 0.7 and 1.42. When its exponent field plus the count stays in 1..254 the product is the same sign and significand with the field moved: one
        // integer add, the normal branch of ScaleB. Every other case (subnormal or overflowing product, NaN, infinity) is ScaleB itself.
        var bits = MathBlockBits32.ToBits(result);
        if ((uint)((int)((bits >> MathBlockBits32.ExponentShift) & 0xffu) + exponent - 1) < LargestNormalExponentField)
            return MathBlockBits32.FromBits(bits + ((uint)exponent << MathBlockBits32.ExponentShift));
        return Math.ScaleB(result, exponent);
    }

    // exp(value) = result * 2^exponent, with result near 1: the range reduction and rational approximation of
    // DeterministicExponential before the final scaling.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static float ReduceExponential(float value, out int exponent)
    {
        // The count is the floor of the scaled argument, read from its bits: the argument is in [-104, 89] or NaN, where the floor is an integer of
        // at most 8 bits, so (float)exponent is Floor(...) exactly, and for NaN it is 0 (the reduced argument is then the argument, which has the bits
        // the old NaN chain gave it: every operand of that chain was the argument's NaN).
        exponent = FloorToInteger(1.44269504088896340736f * value + 0.5f);
        var exponentValue = (float)exponent;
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

    // The floor of a finite value of magnitude below 2^23, from the exponent and significand fields; 0 for a NaN, an infinity and a larger magnitude.
    private static int FloorToInteger(float value)
    {
        var bits = MathBlockBits32.ToBits(value);
        var exponent = (int)((bits >> MathBlockBits32.ExponentShift) & 0xffu) - MathBlockBits32.Bias;
        var negative = (bits & MathBlockBits32.SignMask) != 0u;
        if (exponent < 0)
            return negative && (bits & MathBlockBits32.MagnitudeMask) != 0u ? -1 : 0;
        if (exponent >= MathBlockBits32.ExponentShift)
            return 0;
        var significand = (bits & MathBlockBits32.MantissaMask) | MathBlockBits32.ImplicitBit;
        var shift = 23 - exponent;
        var whole = (int)(significand >> shift);
        var inexact = (significand & ((1u << shift) - 1u)) != 0u;
        return negative ? -whole - (inexact ? 1 : 0) : whole;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static float DeterministicNaturalLogarithm(float value)
    {
        if (value == 0f)
            return Math.NegativeInfinity;
        if (value < 0f || Math.IsNaN(value))
            return Math.NaN;
        if (float.IsPositiveInfinity(value))
            return Math.PositiveInfinity;

        // value = reduced * 2^exponent with reduced in [0.5, 1), read from the exponent and significand fields. The value is positive and finite here, so
        // this is exactly ILogB(value) + 1 and the exact scaling of the value by 2^-exponent (no rounding, subnormals included).
        var reduced = MathBlockBits32.Frexp(value, out var exponent);
        if (reduced < SquareRootHalf)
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

    private static float IntegerPower(float value, long exponent)
    {
        var negative = exponent < 0;
        var remaining = negative ? unchecked((ulong)(-(exponent + 1)) + 1ul) : (ulong)exponent;
        var powerBase = value;
        var result = 1f;
        while (remaining != 0ul)
        {
            if ((remaining & 1ul) != 0ul)
                result *= powerBase;
            remaining >>= SquaringStepBits;
            if (remaining != 0ul)
                powerBase *= powerBase;
        }
        return negative ? 1f / result : result;
    }
}

internal static partial class ScalarMathBlocks
{

    private static void AddDimensionlessUnary(
        ICollection<MathBlockOperation> operations,
        string identifier,
        Func<float, float> function,
        float sample,
        float expected) =>
        operations.Add(MathBlockOperationFactory.ScalarUnary(
            identifier, function, sample, expected, MathBlockTypeRules.DimensionlessScalar));

    private static MathBlockOperation CreateBooleanBinary(
        string identifier,
        Func<bool, bool, bool> function,
        bool left,
        bool right,
        bool expected) => MathBlockOperationFactory.Create(
        identifier, 2,
        types => MathBlockTypeRules.SameBinary(types, MathBlockValueKind.Boolean),
        inputs => MathBlockValue.Boolean(function(inputs[0].AsBoolean(), inputs[1].AsBoolean())),
        [MathBlockValue.Boolean(left), MathBlockValue.Boolean(right)],
        MathBlockValue.Boolean(expected),
        performanceIterations: 512);
}
