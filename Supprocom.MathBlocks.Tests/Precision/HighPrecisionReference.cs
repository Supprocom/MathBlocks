using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The test-only high-precision reference (exp and log here; the circular, hyperbolic, power and special functions in the partial files): BigInteger fixed point with 384 fraction bits (the brief asks for at least 200),
/// argument reduction by ln 2 and by halving, Taylor series for exp and the atanh series for ln. Results are exact to about 2^-370 of an absolute
/// error (and relative for the tiny-argument expm1 and log1p, which use their own series), far below any double ulp.
/// </summary>
internal static partial class HighPrecisionReference
{
    private const int Bits = 384;
    private const int Halvings = 10;
    private static readonly BigInteger FixedOne = BigInteger.One << Bits;
    private static readonly BigInteger FixedLog2 = ComputeLog2();
    private static readonly Fixed384 FixedLog2Fast = Fixed384.FromBigInteger(FixedLog2);
    private static readonly BigInteger FixedLog10 = LogMantissaAndExponent(new HighPrecisionValue(10, 0));
    private static readonly double SeriesLimit = Math.ScaleB(1d, -30);

    /// <summary>exp(x) for a finite double x. Beyond +-800 the value is a sentinel far past the double range.</summary>
    public static HighPrecisionValue Exp(double x)
    {
        if (x > 800d)
            return new HighPrecisionValue(1, 2000);
        if (x < -800d)
            return new HighPrecisionValue(1, -2000);
        return ExpFixed(ToFixed(x));
    }

    /// <summary>2^x for a finite double x.</summary>
    public static HighPrecisionValue Exp2(double x)
    {
        if (x > 1200d)
            return new HighPrecisionValue(1, 2000);
        if (x < -1200d)
            return new HighPrecisionValue(1, -2000);
        return ExpFixed(Multiply(ToFixed(x), FixedLog2));
    }

    /// <summary>exp(x) - 1, with relative accuracy for tiny x.</summary>
    public static HighPrecisionValue ExpMinusOne(double x)
    {
        if (Math.Abs(x) < SeriesLimit)
        {
            // x * sum x^j / (j + 1)!, the sum in fixed point (it is 1 plus tiny terms).
            var fixedX = Fixed384.FromBigInteger(ToFixed(x));
            var sum = Fixed384.One;
            var term = Fixed384.One;
            for (var j = 1; j < 40; j++)
            {
                var prod = Fixed384.Multiply(in term, in fixedX);
                term = Fixed384.Divide(in prod, j + 1);
                if (term.IsZero)
                    break;
                sum = Fixed384.Add(in sum, in term);
            }

            return Scale(HighPrecisionValue.FromDouble(x), sum.ToBigInteger());
        }

        return Exp(x).Subtract(HighPrecisionValue.One);
    }

    /// <summary>ln(x) for a positive finite double x.</summary>
    public static HighPrecisionValue Ln(double x) => new(LogMantissaAndExponent(HighPrecisionValue.FromDouble(x)), -Bits);

    /// <summary>log2(x) for a positive finite double x.</summary>
    public static HighPrecisionValue Log2(double x) => new(DivideFixed(LogMantissaAndExponent(HighPrecisionValue.FromDouble(x)), FixedLog2), -Bits);

    /// <summary>log10(x) for a positive finite double x.</summary>
    public static HighPrecisionValue Log10(double x) => new(DivideFixed(LogMantissaAndExponent(HighPrecisionValue.FromDouble(x)), FixedLog10), -Bits);

    /// <summary>ln(1 + x) for a finite double x &gt; -1, with relative accuracy for tiny x.</summary>
    public static HighPrecisionValue Log1p(double x)
    {
        if (Math.Abs(x) < SeriesLimit)
        {
            // x * sum (-x)^j / (j + 1).
            var fixedX = Fixed384.FromBigInteger(ToFixed(-x));
            var sum = Fixed384.One;
            var power = Fixed384.One;
            for (var j = 1; j < 40; j++)
            {
                power = Fixed384.Multiply(in power, in fixedX);
                var term = Fixed384.Divide(in power, j + 1);
                if (term.IsZero)
                    break;
                sum = Fixed384.Add(in sum, in term);
            }

            return Scale(HighPrecisionValue.FromDouble(x), sum.ToBigInteger());
        }

        var value = HighPrecisionValue.One.Add(HighPrecisionValue.FromDouble(x));
        return new HighPrecisionValue(LogMantissaAndExponent(value), -Bits);
    }

    private static BigInteger Shift(BigInteger value, int right) =>
        right <= 0 ? value << -right : value.Sign >= 0 ? value >> right : -(-value >> right);

    private static BigInteger Multiply(BigInteger a, BigInteger b) => Shift(a * b, Bits);

    private static BigInteger Divide(BigInteger a, int divisor) => BigInteger.Divide(a, divisor);

    private static BigInteger DivideFixed(BigInteger a, BigInteger b) => BigInteger.Divide(a << Bits, b);

    // mantissa * 2^exponent * (fixed / 2^Bits) as a value.
    private static HighPrecisionValue Scale(HighPrecisionValue exact, BigInteger fixedFactor) =>
        new(exact.Mantissa * fixedFactor, exact.Exponent - Bits);

    private static BigInteger ToFixed(double x)
    {
        var exact = HighPrecisionValue.FromDouble(x);
        return Shift(exact.Mantissa, -(exact.Exponent + Bits));
    }

    // ln 2 = sum 1 / (k 2^k).
    private static BigInteger ComputeLog2()
    {
        var sum = BigInteger.Zero;
        for (var k = 1; k <= Bits + 16; k++)
            sum += (FixedOne >> k) / k;
        return sum;
    }

    // ln of a positive exact value: ln(f 2^e) = e ln 2 + 2 atanh((f - 1) / (f + 1)) with f in [sqrt(1/2), sqrt(2)).
    private static BigInteger LogMantissaAndExponent(HighPrecisionValue value)
    {
        var length = (int)value.Mantissa.GetBitLength();
        var f = Shift(value.Mantissa, length - Bits);
        var exponent = value.Exponent + length;
        if (f * f < (FixedOne * FixedOne) >> 1)
        {
            f <<= 1;
            exponent--;
        }

        var z = Fixed384.FromBigInteger(DivideFixed(f - FixedOne, f + FixedOne));
        var z2 = Fixed384.Multiply(in z, in z);
        var term = z;
        var sum = z;
        for (var k = 3; k < 4000; k += 2)
        {
            term = Fixed384.Multiply(in term, in z2);
            if (term.IsZero)
                break;
            var step = Fixed384.Divide(in term, k);
            sum = Fixed384.Add(in sum, in step);
        }

        return (exponent * FixedLog2) + (sum.ToBigInteger() << 1);
    }

    private static HighPrecisionValue ExpFixed(BigInteger x)
    {
        var half = FixedLog2 >> 1;
        var n = BigInteger.Divide(x + half, FixedLog2);
        if (x + half < 0 && (x + half) % FixedLog2 != 0)
            n -= 1;
        var reduced = x - (n * FixedLog2);
        var small = Fixed384.FromBigInteger(reduced >> Halvings);
        var term = Fixed384.One;
        var sum = Fixed384.One;
        for (var k = 1; k < 200; k++)
        {
            var prod = Fixed384.Multiply(in term, in small);
            term = Fixed384.Divide(in prod, k);
            if (term.IsZero)
                break;
            sum = Fixed384.Add(in sum, in term);
        }

        for (var i = 0; i < Halvings; i++)
            sum = Fixed384.Multiply(in sum, in sum);
        return new HighPrecisionValue(sum.ToBigInteger(), (int)n - Bits);
    }
}
