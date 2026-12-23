using System.Numerics;
using System.Runtime.CompilerServices;
using Lane = System.Numerics.Vector<float>;
using Word = System.Numerics.Vector<int>;

namespace Supprocom.MathBlocks;

// MathBlockSingleElementary on whole vectors for CoreCLR: the same operations in the same order on every lane, so the bits are the same. A lane with a
// special argument (NaN, an infinity, outside the domain) takes the scalar function's value.
internal static class MathBlockSingleElementaryVector
{
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane All(float value) => new(value);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Word All(int value) => new(value);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane FromBits(Word bits) => Vector.AsVectorSingle(bits);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Word ToBits(Lane value) => Vector.AsVectorInt32(value);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane Pick(Word condition, Lane first, Lane second) => Vector.ConditionalSelect(condition, first, second);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Word Pick(Word condition, Word first, Word second) => Vector.ConditionalSelect(condition, first, second);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane Magnitude(Lane value) => FromBits(ToBits(value) & All(0x7fffffff));

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane Signed(Lane value, Lane signSource) => FromBits(ToBits(value) | (ToBits(signSource) & All(int.MinValue)));

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane PowerOfTwo(Word exponent) => FromBits(Vector.ShiftLeft(exponent + All(127), 23));

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Word Halve(Word value) => Vector.ShiftRightArithmetic(value + Vector.ShiftRightLogical(value, 31), 1);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Word Clamp(Word value) => Vector.Max(Vector.Min(value, All(100)), All(-100));

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane Scale(Lane value, Word exponent)
    {
        var first = Clamp(Halve(exponent));
        var rest = exponent - first;
        var second = Clamp(rest);
        return value * PowerOfTwo(first) * PowerOfTwo(second) * PowerOfTwo(rest - second);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane Sum(Lane a, Lane b, out Lane error)
    {
        var sum = a + b;
        var added = sum - a;
        error = (a - (sum - added)) + (b - added);
        return sum;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane ProductError(Lane a, Lane b, Lane product)
    {
        var aHigh = FromBits(ToBits(a) & All(-4096));
        var bHigh = FromBits(ToBits(b) & All(-4096));
        var aLow = a - aHigh;
        var bLow = b - bHigh;
        return (((aHigh * bHigh - product) + aHigh * bLow) + aLow * bHigh) + aLow * bLow;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane Divide(Lane aHigh, Lane aLow, Lane bHigh, Lane bLow, out Lane low)
    {
        var quotient = aHigh / bHigh;
        var product = quotient * bHigh;
        low = ((((aHigh - product) - ProductError(quotient, bHigh, product)) + aLow) - quotient * bLow) / bHigh;
        return quotient;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane Reduce(Lane x, Lane xLow, out Lane low, out Word exponent)
    {
        var count = (x * All(1.44269502163f) + All(12582912f)) - All(12582912f);
        exponent = Vector.ConvertToInt32(count);
        var r = Sum(x - count * All(MathBlockSingleElementary.Ln2High), xLow - count * All(MathBlockSingleElementary.Ln2Low), out var error);
        var tail = All(0.166666671634f) + r * (All(0.0416666679084f) + r * (All(0.00833333376795f) + r * (All(0.00138888892252f)
            + r * (All(0.000198412701138f) + r * All(2.48015876e-05f)))));
        low = (r * r) * (All(0.5f) + r * tail) + (error + error * r);
        return r;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane ExponentialParts(Lane x, Lane xLow, out Lane low, out Word exponent)
    {
        var r = Reduce(x, xLow, out var rLow, out exponent);
        var high = Sum(All(1f), r, out var error);
        return Sum(high, error + rLow, out low);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane LogarithmStep(Lane n, Lane nLow, Lane d, Lane dLow, out Lane qLow, out Word exponent)
    {
        var lift = Pick(Vector.LessThan(n, All(7.8886090522e-31f)), All(64), All(0));
        var liftedN = n * PowerOfTwo(lift);
        var estimate = liftedN / d;
        exponent = Vector.ShiftRightArithmetic(ToBits(estimate) - All(MathBlockSingleElementary.RootHalfBits), 23);
        var half = Halve(exponent);
        var firstScale = PowerOfTwo(-half);
        var secondScale = PowerOfTwo(half - exponent);
        var scaledN = liftedN * firstScale * secondScale;
        var scaledLow = nLow * PowerOfTwo(lift) * firstScale * secondScale;
        exponent -= lift;
        var top = Sum(scaledN - d, scaledLow - dLow, out var topLow);
        var bottom = Sum(scaledN, d, out var bottomError);
        bottom = Sum(bottom, bottomError + (scaledLow + dLow), out var bottomLow);
        return Divide(All(2f) * top, All(2f) * topLow, bottom, bottomLow, out qLow);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane Logarithm(Lane n, Lane nLow, Lane d, Lane dLow, out Lane low)
    {
        var q = LogarithmStep(n, nLow, d, dLow, out var qLow, out var exponent);
        var square = q * q;
        var series = (q * square) * (All(0.0833333358169f) + square * (All(0.0125000001863f) + square * (All(0.00223214295693f)
            + square * (All(0.000434027777f) + square * All(8.877840909e-05f)))));
        var count = Vector.ConvertToSingle(exponent);
        var high = Sum(count * All(MathBlockSingleElementary.Ln2High), q, out var error);
        return Sum(high, error + ((count * All(MathBlockSingleElementary.Ln2Low) + qLow) + series), out low);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane LogarithmForPower(Lane x, out Lane low)
    {
        var q = LogarithmStep(x, Lane.Zero, All(1f), Lane.Zero, out var qLow, out var exponent);
        var square = q * q;
        var squareError = ProductError(q, q, square);
        var cube = q * square;
        var cubeLow = ProductError(q, square, cube) + q * squareError + All(3f) * square * qLow;
        var third = cube * All(0.0833333358169f);
        var thirdLow = ProductError(cube, All(0.0833333358169f), third) + cube * All(-2.48352686e-09f) + cubeLow * All(0.0833333358169f);
        var rest = (cube * square) * (All(0.0125000001863f) + square * (All(0.00223214295693f) + square * (All(0.000434027777f)
            + square * (All(8.877840909e-05f) + square * All(1.87800481e-05f)))));
        var middle = Sum(q, third, out var middleError);
        var count = Vector.ConvertToSingle(exponent);
        var high = Sum(count * All(MathBlockSingleElementary.Ln2High), middle, out var error);
        return Sum(high, error + (middleError + (count * All(MathBlockSingleElementary.Ln2Low) + (qLow + (thirdLow + rest)))), out low);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Lane Special(Lane result, Word ordinary, Lane value, Func<float, float> scalar)
    {
        if (Vector.EqualsAll(ordinary, All(-1)))
            return result;
        Span<float> lanes = stackalloc float[Lane.Count];
        result.CopyTo(lanes);
        for (var lane = 0; lane < Lane.Count; lane++)
        {
            if (ordinary[lane] == 0)
                lanes[lane] = scalar(value[lane]);
        }

        return new Lane(lanes);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane HyperbolicTangentLanes(Lane value)
    {
        var magnitude = Magnitude(value);
        magnitude = Pick(Vector.LessThan(magnitude, All(10f)), magnitude, All(10f));
        var r = Reduce(All(2f) * magnitude, Lane.Zero, out var rLow, out var exponent);
        var scale = PowerOfTwo(exponent);
        var offset = Sum(scale, All(-1f), out var offsetError);
        var high = Sum(offset, scale * r, out var error);
        var m = Sum(high, error + (offsetError + scale * rLow), out var mLow);
        var denominator = Sum(All(2f), m, out var denominatorError);
        var q = Divide(m, mLow, denominator, denominatorError + mLow, out var qLow);
        return Special(Signed(q + qLow, value), Vector.Equals(value, value), value, MathBlockSingleElementary.HyperbolicTangent);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane HyperbolicSineLanes(Lane value)
    {
        var magnitude = Magnitude(value);
        magnitude = Pick(Vector.LessThan(magnitude, All(100f)), magnitude, All(100f));
        var r = Reduce(magnitude, Lane.Zero, out var rLow, out var exponent);
        var shift = Pick(Vector.GreaterThan(exponent, All(100)), All(40), All(0));
        var scale = PowerOfTwo(exponent - shift);
        var one = PowerOfTwo(-shift);
        var offset = Sum(scale, -one, out var offsetError);
        var high = Sum(offset, scale * r, out var error);
        var m = Sum(high, error + (offsetError + scale * rLow), out var mLow);
        var denominator = Sum(m, one, out var denominatorError);
        var q = Divide(m, mLow, denominator, denominatorError + mLow, out var qLow);
        var total = Sum(m, q * one, out var totalError);
        var result = (total + (totalError + (mLow + qLow * one))) * All(0.5f) * PowerOfTwo(Halve(shift)) * PowerOfTwo(Halve(shift));
        return Special(Signed(result, value), Vector.Equals(value, value), value, MathBlockSingleElementary.HyperbolicSine);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane InverseHyperbolicSineLanes(Lane value)
    {
        var x = Magnitude(value);
        var clamped = Pick(Vector.LessThan(x, All(4096f)), x, All(4096f));
        var root = Vector.SquareRoot(All(1f) + clamped * clamped);
        var small = Vector.LessThan(x, All(4096f));
        var xSmall = Pick(small, x, Lane.Zero);
        var square = xSmall * xSmall;
        var squareError = ProductError(xSmall, xSmall, square);
        var radicand = Sum(All(1f), square, out var radicandError);
        var rootSquare = root * root;
        var rootLow = Pick(small, (((radicand - rootSquare) - ProductError(root, root, rootSquare)) + (radicandError + squareError)) / (All(2f) * root), Lane.Zero);
        var h = Pick(small, root, x);
        var below = Sum(All(1f), h, out var belowError);
        var ratio = Divide(x, Lane.Zero, below, belowError + rootLow, out var ratioLow);
        var shift = Pick(Vector.GreaterThan(x, All(1.2676506002e30f)), All(8), All(0));
        var down = PowerOfTwo(-shift);
        var part = x * ratio;
        var partLow = ProductError(x * down, ratio, part * down) * PowerOfTwo(shift) + x * ratioLow;
        var first = Sum(x * down, part * down, out var firstError);
        var total = Sum(down, first, out var totalError);
        var high = Logarithm(total, totalError + (firstError + partLow * down), down, Lane.Zero, out var low);
        return Special(Signed(high + low, value), Vector.LessThan(x, All(float.PositiveInfinity)), value, InverseHyperbolicSineScalar);
    }

    private static float InverseHyperbolicSineScalar(float value) => MathBlockScalar.InverseHyperbolicSine(value);

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane InverseHyperbolicCosineLanes(Lane value)
    {
        var clamped = Pick(Vector.LessThan(value, All(4096f)), value, All(4096f));
        var root = Vector.SquareRoot((clamped - All(1f)) * (clamped + All(1f)));
        var small = Vector.LessThan(value, All(4096f));
        var x = Pick(small, value, All(1f));
        var minus = Sum(x, All(-1f), out var minusError);
        var plus = Sum(x, All(1f), out var plusError);
        var radicand = minus * plus;
        var radicandLow = ProductError(minus, plus, radicand) + (minus * plusError + minusError * plus);
        var rootSquare = root * root;
        var rootLow = Pick(small & Vector.GreaterThan(root, Lane.Zero),
            (((radicand - rootSquare) - ProductError(root, root, rootSquare)) + radicandLow) / (All(2f) * root), Lane.Zero);
        var h = Pick(small, root, value);
        var shift = Pick(Vector.GreaterThan(value, All(1.2676506002e30f)), All(8), All(0));
        var down = PowerOfTwo(-shift);
        var total = Sum(value * down, h * down, out var totalError);
        var high = Logarithm(total, totalError + rootLow * down, down, Lane.Zero, out var low);
        var ordinary = Vector.GreaterThanOrEqual(value, All(1f)) & Vector.LessThan(value, All(float.PositiveInfinity));
        return Special(high + low, ordinary, value, InverseHyperbolicCosineScalar);
    }

    private static float InverseHyperbolicCosineScalar(float value) => MathBlockScalar.InverseHyperbolicCosine(value);

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane InverseHyperbolicTangentLanes(Lane value)
    {
        var x = Magnitude(value);
        var plus = Sum(All(1f), x, out var plusError);
        var minus = Sum(All(1f), -x, out var minusError);
        var high = Logarithm(plus, plusError, minus, minusError, out var low);
        var result = Pick(Vector.LessThan(x, All(0.000244140625f)), value, Signed(All(0.5f) * (high + low), value));
        return Special(result, Vector.LessThan(x, All(1f)), value, MathBlockSingleElementary.InverseHyperbolicTangent);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane LogOnePlusLanes(Lane value)
    {
        var total = Sum(All(1f), value, out var error);
        var high = Logarithm(total, error, All(1f), Lane.Zero, out var low);
        var result = Pick(Vector.LessThan(Magnitude(value), All(2.9802322388e-08f)), value, high + low);
        var ordinary = Vector.GreaterThan(value, All(-1f)) & Vector.LessThan(value, All(float.PositiveInfinity));
        return Special(result, ordinary, value, MathBlockSingleElementary.LogOnePlus);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane LogitLanes(Lane probability)
    {
        var rest = Sum(All(1f), -probability, out var restError);
        var high = Logarithm(probability, Lane.Zero, rest, restError, out var low);
        var ordinary = Vector.GreaterThan(probability, Lane.Zero) & Vector.LessThan(probability, All(1f));
        return Special(high + low, ordinary, probability, MathBlockSingleElementary.Logit);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane LogisticLanes(Lane value)
    {
        var magnitude = Magnitude(value);
        magnitude = Pick(Vector.LessThan(magnitude, All(110f)), magnitude, All(110f));
        var e = ExponentialParts(-magnitude, Lane.Zero, out var eLow, out var exponent);
        var z = Scale(e, exponent);
        var zLow = Scale(eLow, exponent);
        var denominator = Sum(All(1f), z, out var denominatorError);
        var negative = Vector.LessThan(value, Lane.Zero);
        var q = Divide(Pick(negative, e, All(1f)), Pick(negative, eLow, Lane.Zero), denominator, denominatorError + zLow, out var qLow);
        return Special(Scale(q + qLow, Pick(negative, exponent, All(0))), Vector.Equals(value, value), value, MathBlockSingleElementary.Logistic);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane SoftplusLanes(Lane value)
    {
        var magnitude = Magnitude(value);
        magnitude = Pick(Vector.LessThan(magnitude, All(110f)), magnitude, All(110f));
        var e = ExponentialParts(-magnitude, Lane.Zero, out var eLow, out var exponent);
        var z = Scale(e, exponent);
        var zLow = Scale(eLow, exponent);
        var total = Sum(All(1f), z, out var error);
        var high = Logarithm(total, error + zLow, All(1f), Lane.Zero, out var low);
        var tiny = Vector.LessThan(z, All(2.9802322388e-08f));
        var tail = Pick(tiny, Scale(e + eLow, exponent), high);
        var tailLow = Pick(tiny, Lane.Zero, low);
        var sum = Sum(Pick(Vector.GreaterThan(value, Lane.Zero), value, Lane.Zero), tail, out var sumError);
        return Special(sum + (sumError + tailLow), Vector.LessThan(value, All(float.PositiveInfinity)), value, MathBlockSingleElementary.Softplus);
    }

    // x^y by the logarithm for a positive finite x, a finite exponent that is no integer below 2^24 and a result in range; every other lane takes the
    // scalar value.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane PowerLanes(Lane value, Lane exponent)
    {
        var logarithm = LogarithmForPower(value, out var logarithmLow);
        var product = exponent * logarithm;
        var productLow = ProductError(exponent, logarithm, product) + exponent * logarithmLow;
        var e = ExponentialParts(product, productLow, out var eLow, out var scale);
        var result = Scale(e + eLow, scale);
        var size = Magnitude(exponent);
        var whole = Vector.LessThan(size, All(16777216f)) & Vector.Equals(Vector.ConvertToSingle(Vector.ConvertToInt32(exponent)), exponent);
        var ordinary = Vector.GreaterThan(value, Lane.Zero) & Vector.LessThan(value, All(float.PositiveInfinity)) & Vector.LessThan(size, All(float.PositiveInfinity))
            & Vector.LessThan(Magnitude(product), All(150f)) & ~whole;
        if (Vector.EqualsAll(ordinary, All(-1)))
            return result;
        Span<float> lanes = stackalloc float[Lane.Count];
        result.CopyTo(lanes);
        for (var lane = 0; lane < Lane.Count; lane++)
        {
            if (ordinary[lane] == 0)
                lanes[lane] = MathBlockSingleElementary.Power(value[lane], exponent[lane]);
        }

        return new Lane(lanes);
    }

    // MathBlockSingleElementary's repeated multiplication in doubles, for one integer exponent below 2^24 on every lane.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static Lane IntegerPowerLanes(Lane value, int exponent)
    {
        Vector.Widen(value, out var lower, out var upper);
        var remaining = exponent < 0 ? -exponent : exponent;
        var lowerResult = Vector<double>.One;
        var upperResult = Vector<double>.One;
        while (remaining != 0)
        {
            if ((remaining & 1) != 0)
            {
                lowerResult *= lower;
                upperResult *= upper;
            }

            remaining >>= 1;
            if (remaining != 0)
            {
                lower *= lower;
                upper *= upper;
            }
        }

        return exponent < 0
            ? Vector.Narrow(Vector<double>.One / lowerResult, Vector<double>.One / upperResult)
            : Vector.Narrow(lowerResult, upperResult);
    }

    // The whole-vector form of the one-argument source operation with this identity, or null where rows are evaluated one by one.
    internal static Action<ReadOnlySpan<float>, Span<float>>? Find(string identity) => identity switch
    {
        "scalar.hyperbolic-tangent@1" => HyperbolicTangent,
        "scalar.hyperbolic-sine@1" => HyperbolicSine,
        "scalar.inverse-hyperbolic-sine@1" => InverseHyperbolicSine,
        "scalar.inverse-hyperbolic-cosine@1" => InverseHyperbolicCosine,
        "scalar.inverse-hyperbolic-tangent@1" => InverseHyperbolicTangent,
        "scalar.log-one-plus@1" => LogOnePlus,
        "scalar.logit@1" => Logit,
        "scalar.logistic@1" => Logistic,
        "scalar.softplus@1" => Softplus,
        _ => null
    };

    // The sum, left to right, of bases[i] ^ exponent; bases is overwritten by the powers.
    internal static float PowerSum(Span<float> bases, float exponent)
    {
        Power(bases, exponent, bases);
        var sum = 0f;
        foreach (var power in bases)
            sum += power;
        return sum;
    }

    // Writes function(values[i]) to output, a full vector at a time and the rest one by one.
    private static void Map(ReadOnlySpan<float> values, Span<float> output, Func<Lane, Lane> lanes, Func<float, float> scalar)
    {
        var index = 0;
        for (; index <= output.Length - Lane.Count; index += Lane.Count)
            lanes(new Lane(values[index..])).CopyTo(output[index..]);
        for (; index < output.Length; index++)
            output[index] = scalar(values[index]);
    }

    internal static void HyperbolicTangent(ReadOnlySpan<float> values, Span<float> output) => Map(values, output, HyperbolicTangentLanes, MathBlockSingleElementary.HyperbolicTangent);

    internal static void HyperbolicSine(ReadOnlySpan<float> values, Span<float> output) => Map(values, output, HyperbolicSineLanes, MathBlockSingleElementary.HyperbolicSine);

    internal static void InverseHyperbolicSine(ReadOnlySpan<float> values, Span<float> output) => Map(values, output, InverseHyperbolicSineLanes, InverseHyperbolicSineScalar);

    internal static void InverseHyperbolicCosine(ReadOnlySpan<float> values, Span<float> output) => Map(values, output, InverseHyperbolicCosineLanes, InverseHyperbolicCosineScalar);

    internal static void InverseHyperbolicTangent(ReadOnlySpan<float> values, Span<float> output) => Map(values, output, InverseHyperbolicTangentLanes, MathBlockSingleElementary.InverseHyperbolicTangent);

    internal static void LogOnePlus(ReadOnlySpan<float> values, Span<float> output) => Map(values, output, LogOnePlusLanes, MathBlockSingleElementary.LogOnePlus);

    internal static void Logit(ReadOnlySpan<float> values, Span<float> output) => Map(values, output, LogitLanes, MathBlockSingleElementary.Logit);

    internal static void Logistic(ReadOnlySpan<float> values, Span<float> output) => Map(values, output, LogisticLanes, MathBlockSingleElementary.Logistic);

    internal static void Softplus(ReadOnlySpan<float> values, Span<float> output) => Map(values, output, SoftplusLanes, MathBlockSingleElementary.Softplus);

    // values[i] ^ exponents[i]. output may be either argument.
    internal static void Power(ReadOnlySpan<float> values, ReadOnlySpan<float> exponents, Span<float> output)
    {
        var index = 0;
        for (; index <= output.Length - Lane.Count; index += Lane.Count)
            PowerLanes(new Lane(values[index..]), new Lane(exponents[index..])).CopyTo(output[index..]);
        for (; index < output.Length; index++)
            output[index] = MathBlockSingleElementary.Power(values[index], exponents[index]);
    }

    // values[i] ^ exponent for one exponent. output may be values.
    internal static void Power(ReadOnlySpan<float> values, float exponent, Span<float> output)
    {
        var whole = Math.Abs(exponent) < 16777216f && (float)(int)exponent == exponent;
        var index = 0;
        for (; index <= output.Length - Lane.Count; index += Lane.Count)
        {
            var value = new Lane(values[index..]);
            (whole ? IntegerPowerLanes(value, (int)exponent) : PowerLanes(value, All(exponent))).CopyTo(output[index..]);
        }

        for (; index < output.Length; index++)
            output[index] = MathBlockSingleElementary.Power(values[index], exponent);
    }
}
