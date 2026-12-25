using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

// The error function and log-gamma references. erf is its Maclaurin series 2/sqrt(pi) sum (-1)^k x^(2k+1) / (k! (2k+1)) in fixed point (the largest term is e^(x^2),
// so |x| up to 10 loses about 150 of the 384 bits, far from enough to matter; beyond 10 erf is 1 - 2^-140 or closer). log-gamma shifts the argument above 100 by the
// recurrence lgamma(x) = lgamma(x + N) - ln(x (x + 1) ... (x + N - 1)) and sums Stirling's series with exact Bernoulli numbers there (the terms fall below 2^-390
// well before the series turns); negative arguments use the reflection lgamma(x) = ln(pi / |sin(pi x)|) - lgamma(1 - x) with the sine taken of the exact
// fractional part, so the result is accurate even next to the zeros of lgamma.
internal static partial class HighPrecisionReference
{
    private const int StirlingShiftTarget = 100;
    private const int StirlingTerms = 124;

    private static class BernoulliTable
    {
        // B_0 .. B_250 (B_1 = +1/2) by the Akiyama-Tanigawa algorithm on exact fractions.
        public static readonly (BigInteger Numerator, BigInteger Denominator)[] Values = Compute(250);

        private static (BigInteger Numerator, BigInteger Denominator)[] Compute(int count)
        {
            var work = new (BigInteger Numerator, BigInteger Denominator)[count + 1];
            var result = new (BigInteger Numerator, BigInteger Denominator)[count + 1];
            for (var m = 0; m <= count; m++)
            {
                work[m] = (BigInteger.One, m + 1);
                for (var j = m; j > 0; j--)
                {
                    var (n1, d1) = work[j - 1];
                    var (n2, d2) = work[j];
                    var numerator = j * ((n1 * d2) - (n2 * d1));
                    var denominator = d1 * d2;
                    var gcd = BigInteger.GreatestCommonDivisor(numerator, denominator);
                    if (gcd.IsZero)
                        gcd = BigInteger.One;
                    work[j - 1] = (numerator / gcd, denominator / gcd);
                }

                result[m] = work[0];
            }

            return result;
        }
    }

    /// <summary>erf(x) for a finite double x, with relative accuracy for tiny x.</summary>
    public static HighPrecisionValue Erf(double x)
    {
        var v = HighPrecisionValue.FromDouble(x);
        if (v.Mantissa.IsZero)
            return v;
        var a = Magnitude(v);
        HighPrecisionValue result;
        if (!IsTiny(a) && a.LeadingExponent >= 3 && a.Approximate() > 10d)
        {
            result = HighPrecisionValue.One.Subtract(new HighPrecisionValue(1, -140));
        }
        else
        {
            var f = Fixed384.FromBigInteger(ToFixedValue(a));
            var square = Fixed384.Multiply(in f, in f);
            var series = Fixed384.One;
            var t = Fixed384.One;
            var k = 0;
            while (true)
            {
                k++;
                var prod = Fixed384.Multiply(in t, in square);
                t = Fixed384.Divide(in prod, -k);
                if (t.IsZero)
                    break;
                var step = Fixed384.Divide(in t, (2 * k) + 1);
                series = Fixed384.Add(in series, in step);
            }

            var seriesBig = series.ToBigInteger();
            result = IsTiny(a)
                ? new HighPrecisionValue(a.Mantissa * Multiply(seriesBig, Constants.TwoOverSqrtPi), a.Exponent - Bits)
                : FromFixed(Multiply(Multiply(seriesBig, ToFixedValue(a)), Constants.TwoOverSqrtPi));
        }

        return v.Mantissa.Sign < 0 ? Negate(result) : result;
    }

    // lgamma of a positive exact value.
    private static HighPrecisionValue LogGammaPositive(HighPrecisionValue x)
    {
        var approximate = x.Approximate();
        var shift = approximate < StirlingShiftTarget ? (int)Math.Ceiling(StirlingShiftTarget - approximate) : 0;
        var shiftTerm = BigInteger.Zero;
        var z = x;
        if (shift > 0)
        {
            var xf = ToFixedValue(x);
            var product = FixedOne;
            for (var k = 1; k < shift; k++)
                product = Multiply(product, xf + (new BigInteger(k) << Bits));
            shiftTerm = LogMantissaAndExponent(x) + LogMantissaAndExponent(FromFixed(product));
            z = x.Add(new HighPrecisionValue(shift, 0));
        }

        var zf = ToFixedValue(z);
        var sum = Multiply(zf - (FixedOne >> 1), LogMantissaAndExponent(z)) - zf + Constants.HalfLogTwoPi;
        var inverse = DivideFixed(FixedOne, zf);
        var inverseSquare = Multiply(inverse, inverse);
        var power = inverse;
        for (var k = 1; k < StirlingTerms; k++)
        {
            var (numerator, denominator) = BernoulliTable.Values[2 * k];
            sum += BigInteger.Divide(power * numerator, denominator * 2 * k * ((2 * k) - 1));
            power = Multiply(power, inverseSquare);
            if (power.IsZero)
                break;
        }

        return FromFixed(sum - shiftTerm);
    }

    /// <summary>ln|gamma(x)| for a finite double x that is not zero or a negative integer, |x| below 2^52.</summary>
    public static HighPrecisionValue LogGamma(double x)
    {
        var v = HighPrecisionValue.FromDouble(x);
        if (x > 0d)
            return LogGammaPositive(v);
        var nearest = new BigInteger(Math.Round(x, MidpointRounding.ToEven));
        var fraction = v.Subtract(new HighPrecisionValue(nearest, 0));
        var (sine, _) = SineCosineOf(new HighPrecisionValue(fraction.Mantissa * Constants.Pi, fraction.Exponent - Bits));
        var logSine = LogMantissaAndExponent(Magnitude(sine));
        var reflected = FromFixed(LogMantissaAndExponent(PiValue) - logSine);
        return reflected.Subtract(LogGammaPositive(HighPrecisionValue.One.Subtract(v)));
    }
}
