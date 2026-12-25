using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The test-only high-precision reference (exp and log here; the circular, hyperbolic, power and special functions in the partial files): 384-bit fixed point
/// (the brief asks for at least 200), argument reduction by ln 2 and 65-point dyadic tables, Taylor series for exp and the atanh series for ln. Results are
/// exact to about 2^-375 of an absolute error (and relative for the tiny-argument expm1 and log1p, which use their own series), far below any double ulp.
/// </summary>
internal static partial class HighPrecisionReference
{
    private const int Bits = 384;
    private const int Halvings = 10;
    private static readonly BigInteger FixedOne = BigInteger.One << Bits;
    private static readonly BigInteger FixedLog2 = ComputeLog2();
    private static readonly Fixed384 FixedLog2Fast = Fixed384.FromBigInteger(FixedLog2);
    private static readonly Fixed384 FixedInvLog2 = Fixed384.FromBigInteger(DivideFixed(FixedOne, FixedLog2));
    private static readonly Fixed384[] LogGridPoints = BuildLogGridPoints();
    private static readonly Fixed384[] LogTable = BuildLogTable();
    private static readonly BigInteger FixedLog10 = LogMantissaAndExponentBootstrap(new HighPrecisionValue(10, 0));
    private static readonly Fixed384 FixedInvLog10 = Fixed384.FromBigInteger(DivideFixed(FixedOne, FixedLog10));
    private static readonly Fixed384[] ExpGridPoints = BuildExpGridPoints();
    private static readonly Fixed384[] ExpTable = BuildExpTable();
    private static readonly double SeriesLimit = Math.ScaleB(1d, -30);

    private static Fixed384[] BuildLogGridPoints()
    {
        var pts = new Fixed384[65];
        for (var m = 0; m <= 64; m++)
            pts[m] = Fixed384.FromDouble(1.0 + (m / 64.0));
        return pts;
    }

    private static Fixed384[] BuildLogTable()
    {
        var table = new Fixed384[65];
        for (var m = 0; m <= 64; m++)
            table[m] = Fixed384.FromBigInteger(LogMantissaAndExponentBootstrap(new HighPrecisionValue(64 + m, -6)));
        return table;
    }

    private static Fixed384[] BuildExpGridPoints()
    {
        var pts = new Fixed384[65];
        for (var m = 0; m <= 64; m++)
            pts[m] = Fixed384.FromDouble((m - 32) / 64.0);
        return pts;
    }

    private static Fixed384[] BuildExpTable()
    {
        var table = new Fixed384[65];
        for (var m = 0; m <= 64; m++)
        {
            var arg = ((BigInteger)(m - 32)) << (Bits - 6);
            table[m] = Fixed384.FromBigInteger(ExpBootstrapSmall(arg));
        }
        return table;
    }

    /// <summary>exp(x) for a finite double x. Beyond +-800 the value is a sentinel far past the double range.</summary>
    public static HighPrecisionValue Exp(double x)
    {
        if (x > 800d)
            return new HighPrecisionValue(1, 2000);
        if (x < -800d)
            return new HighPrecisionValue(1, -2000);
        Fixed384.FromDouble(x, out var fx);
        return ExpFixedFast(in fx);
    }

    /// <summary>2^x for a finite double x.</summary>
    public static HighPrecisionValue Exp2(double x)
    {
        if (x > 1200d)
            return new HighPrecisionValue(1, 2000);
        if (x < -1200d)
            return new HighPrecisionValue(1, -2000);
        Fixed384.FromDouble(x, out var fx);
        Fixed384.Multiply(in fx, in FixedLog2Fast, out var scaled);
        return ExpFixedFast(in scaled);
    }

    /// <summary>exp(x) - 1, with relative accuracy for tiny x.</summary>
    public static HighPrecisionValue ExpMinusOne(double x)
    {
        if (Math.Abs(x) < SeriesLimit)
        {
            Fixed384.FromDouble(x, out var fixedX);
            var sum = Fixed384.One;
            var term = Fixed384.One;
            for (var j = 1; j < 40; j++)
            {
                Fixed384.Multiply(in term, in fixedX, out var prod);
                Fixed384.Divide(in prod, j + 1, out term);
                if (term.IsZero)
                    break;
                Fixed384.AddInPlace(ref sum, in term);
            }

            return Scale(HighPrecisionValue.FromDouble(x), sum.ToBigInteger());
        }

        return Exp(x).Subtract(HighPrecisionValue.One);
    }

    /// <summary>ln(x) for a positive finite double x.</summary>
    public static HighPrecisionValue Ln(double x)
    {
        LogDoubleFast(x, out var ln);
        return new HighPrecisionValue(ln.ToBigInteger(), -Bits);
    }

    /// <summary>log2(x) for a positive finite double x.</summary>
    public static HighPrecisionValue Log2(double x)
    {
        LogDoubleFast(x, out var ln);
        Fixed384.Multiply(in ln, in FixedInvLog2, out var l2);
        return new HighPrecisionValue(l2.ToBigInteger(), -Bits);
    }

    /// <summary>log10(x) for a positive finite double x.</summary>
    public static HighPrecisionValue Log10(double x)
    {
        LogDoubleFast(x, out var ln);
        Fixed384.Multiply(in ln, in FixedInvLog10, out var l10);
        return new HighPrecisionValue(l10.ToBigInteger(), -Bits);
    }

    /// <summary>ln(1 + x) for a finite double x &gt; -1, with relative accuracy for tiny x.</summary>
    public static HighPrecisionValue Log1p(double x)
    {
        if (Math.Abs(x) < SeriesLimit)
        {
            Fixed384.FromDouble(-x, out var fixedX);
            var sum = Fixed384.One;
            var power = Fixed384.One;
            for (var j = 1; j < 40; j++)
            {
                Fixed384.Multiply(in power, in fixedX, out var nextPower);
                power = nextPower;
                Fixed384.Divide(in power, j + 1, out var term);
                if (term.IsZero)
                    break;
                Fixed384.AddInPlace(ref sum, in term);
            }

            return Scale(HighPrecisionValue.FromDouble(x), sum.ToBigInteger());
        }

        if (Math.Abs(x) >= 0.5d)
        {
            var value = HighPrecisionValue.One.Add(HighPrecisionValue.FromDouble(x));
            return new HighPrecisionValue(LogMantissaAndExponent(value), -Bits);
        }

        // For |x| < 0.5, 1 + x in [0.5, 1.5) is representable without BigInteger!
        Fixed384.FromDouble(x, out var fx);
        var one = Fixed384.One;
        Fixed384.Add(in one, in fx, out var onePlusX);
        int exp = 0;
        if (onePlusX.Top <= Fixed384.FractionLimbs)
        {
            onePlusX = onePlusX.ShiftLeftSmall(1);
            exp = -1;
        }
        LogNormalizedFast(in onePlusX, exp, out var ln1p);
        return new HighPrecisionValue(ln1p.ToBigInteger(), -Bits);
    }

    private static BigInteger Shift(BigInteger value, int right) =>
        right <= 0 ? value << -right : value.Sign >= 0 ? value >> right : -(-value >> right);

    private static BigInteger Multiply(BigInteger a, BigInteger b) => Shift(a * b, Bits);

    private static BigInteger Divide(BigInteger a, int divisor) => BigInteger.Divide(a, divisor);

    private static BigInteger DivideFixed(BigInteger a, BigInteger b) => BigInteger.Divide(a << Bits, b);

    private static HighPrecisionValue Scale(HighPrecisionValue exact, BigInteger fixedFactor) =>
        new(exact.Mantissa * fixedFactor, exact.Exponent - Bits);

    private static BigInteger ToFixed(double x)
    {
        var exact = HighPrecisionValue.FromDouble(x);
        return Shift(exact.Mantissa, -(exact.Exponent + Bits));
    }

    private static BigInteger ComputeLog2()
    {
        var sum = BigInteger.Zero;
        for (var k = 1; k <= Bits + 16; k++)
            sum += (FixedOne >> k) / k;
        return sum;
    }

    private static unsafe void LogDoubleFast(double x, out Fixed384 ln)
    {
        var bits = (ulong)BitConverter.DoubleToInt64Bits(x);
        var field = (int)((bits >> 52) & 0x7ffu);
        var frac = bits & 0x000f_ffff_ffff_fffful;
        var f = default(Fixed384);
        int exp;
        if (field > 0)
        {
            exp = field - 1023;
            f.Limbs[5] = frac << 12;
            f.Limbs[6] = 1ul;
            f.Top = 7;
        }
        else
        {
            var lz = BitOperations.LeadingZeroCount(frac);
            exp = -1022 - (lz - 11);
            f.Limbs[5] = (lz + 1) < 64 ? frac << (lz + 1) : 0ul;
            f.Limbs[6] = 1ul;
            f.Top = 7;
        }

        LogNormalizedFast(in f, exp, out ln);
    }

    // f in [1, 2) as Fixed384, value = f * 2^exponent.
#pragma warning disable RCS1242 // Fixed384 is an 88-byte struct with a fixed limb buffer; pass by read-only ref to avoid copies
    private static void LogNormalizedFast(in Fixed384 f, int exponent, out Fixed384 ln)
#pragma warning restore RCS1242
    {
        var m = Math.Clamp((int)Math.Round((f.ToDouble() - 1.0) * 64.0, MidpointRounding.ToEven), 0, 64);
        ref readonly var cm = ref LogGridPoints[m];
        Fixed384.Subtract(in f, in cm, out var num);
        Fixed384.Add(in f, in cm, out var den);
        Fixed384.DivideFixed(in num, in den, out var z);
        Fixed384.Multiply(in z, in z, out var z2);
        var term = z;
        var sum = z;
        for (var k = 3; k < 100; k += 2)
        {
            Fixed384.Multiply(in term, in z2, out var nextTerm);
            term = nextTerm;
            if (term.IsZero)
                break;
            Fixed384.Divide(in term, k, out var step);
            Fixed384.AddInPlace(ref sum, in step);
        }

        ln = sum.ShiftLeftSmall(1);
        Fixed384.AddInPlace(ref ln, in LogTable[m]);
        if (exponent != 0)
        {
            Fixed384.MultiplyInt(in FixedLog2Fast, exponent, out var eLn2);
            Fixed384.AddInPlace(ref ln, in eLn2);
        }
    }

    private static BigInteger LogMantissaAndExponent(HighPrecisionValue value)
    {
        var length = (int)value.Mantissa.GetBitLength();
        var exponent = value.Exponent + length - 1;
        var fBig = Shift(value.Mantissa, length - 1 - Bits);
        var f = Fixed384.FromBigInteger(fBig);
        if (Math.Abs((long)exponent) < 1_000_000L)
        {
            LogNormalizedFast(in f, exponent, out var ln);
            return ln.ToBigInteger();
        }

        LogNormalizedFast(in f, 0, out var lnFrac);
        return (exponent * FixedLog2) + lnFrac.ToBigInteger();
    }

    private static BigInteger LogMantissaAndExponentBootstrap(HighPrecisionValue value)
    {
        var length = (int)value.Mantissa.GetBitLength();
        var f = Shift(value.Mantissa, length - Bits);
        var exponent = value.Exponent + length;
        if (f * f < (FixedOne * FixedOne) >> 1)
        {
            f <<= 1;
            exponent--;
        }

        var z = DivideFixed(f - FixedOne, f + FixedOne);
        var z2 = Multiply(z, z);
        var term = z;
        var sum = z;
        for (var k = 3; k < 4000; k += 2)
        {
            term = Multiply(term, z2);
            if (term.IsZero)
                break;
            sum += Divide(term, k);
        }

        return (exponent * FixedLog2) + (sum << 1);
    }

    private static BigInteger ExpBootstrapSmall(BigInteger x)
    {
        var small = x >> Halvings;
        var term = FixedOne;
        var sum = FixedOne;
        for (var k = 1; k < 200; k++)
        {
            term = Divide(Multiply(term, small), k);
            if (term.IsZero)
                break;
            sum += term;
        }
        for (var i = 0; i < Halvings; i++)
            sum = Multiply(sum, sum);
        return sum;
    }

#pragma warning disable RCS1242 // Fixed384 is an 88-byte struct with a fixed limb buffer; pass by read-only ref to avoid copies
    private static HighPrecisionValue ExpFixedFast(in Fixed384 x)
#pragma warning restore RCS1242
    {
        const double InvLn2 = 1.4426950408889634;
        var n = (int)Math.Round(x.ToDouble() * InvLn2, MidpointRounding.ToEven);
        Fixed384.MultiplyInt(in FixedLog2Fast, n, out var nLn2);
        Fixed384.Subtract(in x, in nLn2, out var reduced);
        var rDouble = reduced.ToDouble();
        if (rDouble > 0.3465736)
        {
            n++;
            Fixed384.Subtract(in reduced, in FixedLog2Fast, out reduced);
            rDouble = reduced.ToDouble();
        }
        else if (rDouble < -0.3465736)
        {
            n--;
            Fixed384.Add(in reduced, in FixedLog2Fast, out reduced);
            rDouble = reduced.ToDouble();
        }

        var m = Math.Clamp((int)Math.Round(rDouble * 64.0, MidpointRounding.ToEven) + 32, 0, 64);
        Fixed384.Subtract(in reduced, in ExpGridPoints[m], out var s);
        var term = Fixed384.One;
        var sum = Fixed384.One;
        for (var k = 1; k < 60; k++)
        {
            Fixed384.Multiply(in term, in s, out var prod);
            Fixed384.Divide(in prod, k, out term);
            if (term.IsZero)
                break;
            Fixed384.AddInPlace(ref sum, in term);
        }

        Fixed384.Multiply(in sum, in ExpTable[m], out var full);
        return new HighPrecisionValue(full.ToBigInteger(), n - Bits);
    }

    private static HighPrecisionValue ExpFixed(BigInteger x)
    {
        var fx = Fixed384.FromBigInteger(x);
        return ExpFixedFast(in fx);
    }
}
