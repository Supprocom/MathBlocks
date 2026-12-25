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
    private const int FastStirlingTerms = 36;

    private static class BernoulliTable
    {
        // B_0 .. B_250 (B_1 = +1/2) by the Akiyama-Tanigawa algorithm on exact fractions.
        public static readonly (BigInteger Numerator, BigInteger Denominator)[] Values = Compute(250);
        public static readonly Fixed384[] FastCoefficients = BuildFastCoefficients();

        private static Fixed384[] BuildFastCoefficients()
        {
            var coeffs = new Fixed384[FastStirlingTerms];
            for (var k = 1; k < FastStirlingTerms; k++)
            {
                var (num, den) = Values[2 * k];
                var scaled = BigInteger.Divide(num << Bits, den * 2 * k * ((2 * k) - 1));
                coeffs[k] = Fixed384.FromBigInteger(scaled);
            }
            return coeffs;
        }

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
            Fixed384.Multiply(in f, in f, out var square);
            var series = Fixed384.One;
            var t = Fixed384.One;
            var k = 0;
            while (true)
            {
                k++;
                Fixed384.Multiply(in t, in square, out var prod);
                Fixed384.Divide(in prod, -k, out t);
                if (t.IsZero)
                    break;
                Fixed384.Divide(in t, (2 * k) + 1, out var step);
                Fixed384.AddInPlace(ref series, in step);
            }

            if (IsTiny(a))
            {
                Fixed384.Multiply(in series, in Constants.TwoOverSqrtPiFast, out var scaledTiny);
                result = new HighPrecisionValue(a.Mantissa * scaledTiny.ToBigInteger(), a.Exponent - Bits);
            }
            else
            {
                Fixed384.Multiply(in series, in f, out var sf);
                Fixed384.Multiply(in sf, in Constants.TwoOverSqrtPiFast, out var erfFixed);
                result = FromFixed(erfFixed.ToBigInteger());
            }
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
            var xf = Fixed384.FromBigInteger(ToFixedValue(x));
            var product = Fixed384.One;
            var prodShift = 0;
            var one = Fixed384.One;
            for (var k = 1; k < shift; k++)
            {
                Fixed384.MultiplyInt(in one, k, out var kFixed);
                Fixed384.Add(in xf, in kFixed, out var factor);
                Fixed384.Multiply(in product, in factor, out var nextProd);
                product = nextProd;
                if (product.Top >= 8)
                {
                    product = product.ShiftRightSmall(32);
                    prodShift += 32;
                }
            }

            shiftTerm = LogMantissaAndExponent(x);
            if (shift > 1)
                shiftTerm += LogMantissaAndExponent(new HighPrecisionValue(product.ToBigInteger(), prodShift - Bits));
            z = x.Add(new HighPrecisionValue(shift, 0));
        }

        if (z.LeadingExponent < 56)
        {
            var zfFast = Fixed384.FromBigInteger(ToFixedValue(z));
            var half = Fixed384.FromDouble(0.5);
            Fixed384.Subtract(in zfFast, in half, out var zMinusHalf);
            var lnZ = Fixed384.FromBigInteger(LogMantissaAndExponent(z));
            Fixed384.Multiply(in zMinusHalf, in lnZ, out var mainTerm);
            Fixed384.Subtract(in mainTerm, in zfFast, out var sumFast);
            Fixed384.AddInPlace(ref sumFast, in Constants.HalfLogTwoPiFast);

            Fixed384.Reciprocal(in zfFast, out var invFast);
            Fixed384.Multiply(in invFast, in invFast, out var invSqFast);
            var powerFast = invFast;
            var coeffs = BernoulliTable.FastCoefficients;
            for (var k = 1; k < FastStirlingTerms; k++)
            {
                Fixed384.Multiply(in powerFast, in coeffs[k], out var term);
                if (term.IsZero)
                    break;
                Fixed384.AddInPlace(ref sumFast, in term);
                Fixed384.Multiply(in powerFast, in invSqFast, out var nextPower);
                powerFast = nextPower;
                if (powerFast.IsZero)
                    break;
            }

            return FromFixed(sumFast.ToBigInteger() - shiftTerm);
        }

        var zf = ToFixedValue(z);
        var sum = Multiply(zf - (FixedOne >> 1), LogMantissaAndExponent(z)) - zf + Constants.HalfLogTwoPi;
        if (z.LeadingExponent < Bits)
        {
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
        }

        return FromFixed(sum - shiftTerm);
    }

    /// <summary>ln|gamma(x)| for a finite double x that is not zero or a negative integer.</summary>
    public static HighPrecisionValue LogGamma(double x)
    {
        var v = HighPrecisionValue.FromDouble(x);
        if (x > 0d)
            return LogGammaPositive(v);
        var nearest = new BigInteger(Math.Round(x, MidpointRounding.ToEven));
        var fraction = v.Subtract(new HighPrecisionValue(nearest, 0));
        var (sine, _) = SineCosineOf(new HighPrecisionValue(fraction.Mantissa * Constants.Pi, fraction.Exponent - Bits), wantSine: true, wantCosine: false);
        var logSine = LogMantissaAndExponent(Magnitude(sine));
        var reflected = FromFixed(Constants.LogPi - logSine);
        return reflected.Subtract(LogGammaPositive(HighPrecisionValue.One.Subtract(v)));
    }
}
