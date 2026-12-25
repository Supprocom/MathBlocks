using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

// The circular, inverse circular, hyperbolic, cube root and power references: the same 384-bit fixed point as exp and log, pi by Machin's formula, sine and
// cosine by Taylor series after reduction by exact multiples of pi/2 (valid far beyond 2^53: the error is |x| 2^-384), arctangent by eight argument
// halvings and its series, the rest from these and from exp and ln. Each function takes the exact double argument and returns the exact-to-2^-370 value;
// tiny arguments use their own series so the relative accuracy holds, and results beyond the double range are the sentinels 2^2000 and 2^-2000.
internal static partial class HighPrecisionReference
{
    private const int TinyLeadingExponent = -30;
    private const int ArctangentHalvings = 8;
    private const int CubeRootGuardBits = 200;
    private static readonly HighPrecisionValue Overflow = new(1, 2000);
    private static readonly HighPrecisionValue Underflow = new(1, -2000);

    private static class Constants
    {
        public static readonly BigInteger Pi = ComputePi();
        public static readonly BigInteger HalfPi = Pi >> 1;
        public static readonly BigInteger TwoOverSqrtPi = DivideFixed(FixedOne << 1, SquareRootFixed(Pi));
        public static readonly Fixed384 TwoOverSqrtPiFast = Fixed384.FromBigInteger(TwoOverSqrtPi);
        public static readonly BigInteger HalfLogTwoPi = LogMantissaAndExponent(new HighPrecisionValue(Pi << 1, -Bits)) >> 1;
        public static readonly Fixed384 HalfLogTwoPiFast = Fixed384.FromBigInteger(HalfLogTwoPi);
        public static readonly BigInteger LogPi = LogMantissaAndExponent(new HighPrecisionValue(Pi, -Bits));
        public static readonly Fixed384[] AtanGridPoints = BuildAtanGridPoints();
        public static readonly Fixed384[] AtanTable = BuildAtanTable();

        private static Fixed384[] BuildAtanGridPoints()
        {
            var pts = new Fixed384[65];
            for (var m = 0; m <= 64; m++)
                pts[m] = Fixed384.FromDouble(m / 64.0);
            return pts;
        }

        private static Fixed384[] BuildAtanTable()
        {
            var table = new Fixed384[65];
            for (var m = 0; m <= 64; m++)
                table[m] = Fixed384.FromBigInteger(ArctangentBootstrap(((BigInteger)m) << (Bits - 6)));
            return table;
        }

        private static BigInteger ArctangentBootstrap(BigInteger z)
        {
            for (var i = 0; i < ArctangentHalvings; i++)
                z = DivideFixed(z, FixedOne + SquareRootFixed(FixedOne + Multiply(z, z)));
            var square = Multiply(z, z);
            var term = z;
            var sum = z;
            var k = 1;
            var sign = -1;
            while (true)
            {
                term = Multiply(term, square);
                if (term.IsZero)
                    break;
                k += 2;
                sum += sign * Divide(term, k);
                sign = -sign;
            }
            return sum << ArctangentHalvings;
        }

        private static BigInteger ArctangentOfInverse(int n)
        {
            var sum = FixedOne / n;
            var term = sum;
            var square = n * n;
            var k = 1;
            var sign = -1;
            while (!term.IsZero)
            {
                term /= square;
                k += 2;
                sum += sign * (term / k);
                sign = -sign;
            }

            return sum;
        }

        private static BigInteger ComputePi() => (16 * ArctangentOfInverse(5)) - (4 * ArctangentOfInverse(239));
    }

    /// <summary>pi as a value.</summary>
    public static HighPrecisionValue PiValue => new(Constants.Pi, -Bits);

    /// <summary>pi/2 as a value.</summary>
    public static HighPrecisionValue HalfPiValue => new(Constants.HalfPi, -Bits);

    private static BigInteger IntegerSquareRoot(BigInteger n)
    {
        if (n < 2)
            return n;
        var bl = (int)n.GetBitLength();
        BigInteger x;
        if (bl <= 62)
        {
            var root = (ulong)Math.Sqrt((ulong)n);
            while ((root + 1ul) * (root + 1ul) <= (ulong)n)
                root++;
            while (root * root > (ulong)n)
                root--;
            return root;
        }

        var shift = bl - 62;
        if ((shift & 1) != 0)
            shift--;
        var top = (ulong)(n >> shift);
        var seed = (ulong)Math.Ceiling(Math.Sqrt(top)) + 2ul;
        x = ((BigInteger)seed) << (shift >> 1);
        while (true)
        {
            var y = (x + (n / x)) >> 1;
            if (y >= x)
                return x;
            x = y;
        }
    }

    private static BigInteger IntegerCubeRoot(BigInteger n)
    {
        if (n.IsZero)
            return n;
        var bl = (int)n.GetBitLength();
        var shift = Math.Max(0, bl - 60);
        shift -= shift % 3;
        var top = (ulong)(n >> shift);
        var seed = (ulong)Math.Ceiling(Math.Cbrt(top)) + 2ul;
        var x = ((BigInteger)seed) << (shift / 3);
        while (true)
        {
            var y = ((2 * x) + (n / (x * x))) / 3;
            if (y >= x)
                return x;
            x = y;
        }
    }

    private static BigInteger SquareRootFixed(BigInteger a) => IntegerSquareRoot(a << Bits);

    private static BigInteger FloorDivide(BigInteger a, BigInteger b)
    {
        var quotient = BigInteger.DivRem(a, b, out var remainder);
        return remainder.Sign < 0 ? quotient - 1 : quotient;
    }

    private static HighPrecisionValue Negate(HighPrecisionValue v) => new(-v.Mantissa, v.Exponent);

    private static HighPrecisionValue Magnitude(HighPrecisionValue v) => new(BigInteger.Abs(v.Mantissa), v.Exponent);

    private static HighPrecisionValue FromFixed(BigInteger fixedValue) => new(fixedValue, -Bits);

    private static BigInteger ToFixedValue(HighPrecisionValue v) => Shift(v.Mantissa, -(v.Exponent + Bits));

    private static HighPrecisionValue DivideValues(HighPrecisionValue a, HighPrecisionValue b)
    {
        if (a.Mantissa.IsZero)
            return new HighPrecisionValue(0, 0);
        if (a.Exponent == -Bits && b.Exponent == -Bits)
        {
            var bLead = b.LeadingExponent;
            var aLead = a.LeadingExponent;
            if (bLead is >= -80 and <= 80 && aLead is >= -300 and <= 160 && aLead - bLead <= 240)
            {
                var af = Fixed384.FromBigInteger(a.Mantissa);
                var bf = Fixed384.FromBigInteger(b.Mantissa);
                var neg = bf.Negative;
                if (neg)
                    bf = bf.Negate();
                Fixed384.DivideFixed(in af, in bf, out var qf);
                if (neg)
                    qf = qf.Negate();
                if (qf.Top >= Fixed384.FractionLimbs - 1)
                    return new HighPrecisionValue(qf.ToBigInteger(), -Bits);
            }
        }

        var shift = 400 + Math.Max(0, (int)(BigInteger.Abs(b.Mantissa).GetBitLength() - BigInteger.Abs(a.Mantissa).GetBitLength()));
        var quotient = BigInteger.Divide(a.Mantissa << shift, b.Mantissa);
        return new HighPrecisionValue(quotient, a.Exponent - b.Exponent - shift);
    }

    private static HighPrecisionValue Product(HighPrecisionValue a, HighPrecisionValue b) => new(a.Mantissa * b.Mantissa, a.Exponent + b.Exponent);

    private static bool IsTiny(HighPrecisionValue v) => v.LeadingExponent < TinyLeadingExponent;

    // sin r and cos r by Taylor series for a fixed-point |r| up to pi/4.
    private static (BigInteger Sine, BigInteger Cosine) SineCosineSeries(BigInteger r, bool needSine, bool needCosine)
    {
        var rf = Fixed384.FromBigInteger(r);
        Fixed384.Multiply(in rf, in rf, out var square);
        var sineBig = BigInteger.Zero;
        if (needSine)
        {
            var sine = rf;
            var term = rf;
            var k = 1;
            while (true)
            {
                Fixed384.Multiply(in term, in square, out var prod);
                Fixed384.Divide(in prod, -((k + 1) * (k + 2)), out term);
                k += 2;
                if (term.IsZero)
                    break;
                Fixed384.AddInPlace(ref sine, in term);
            }
            sineBig = sine.ToBigInteger();
        }

        var cosineBig = BigInteger.Zero;
        if (needCosine)
        {
            var cosine = Fixed384.One;
            var term = Fixed384.One;
            var k = 0;
            while (true)
            {
                Fixed384.Multiply(in term, in square, out var prod);
                Fixed384.Divide(in prod, -((k + 1) * (k + 2)), out term);
                k += 2;
                if (term.IsZero)
                    break;
                Fixed384.AddInPlace(ref cosine, in term);
            }
            cosineBig = cosine.ToBigInteger();
        }

        return (sineBig, cosineBig);
    }

    // sin(z)/z and cos(z) as fixed point from z^2 (fixed point), for a tiny z.
    private static (BigInteger SineOverArgument, BigInteger Cosine) TinySeries(BigInteger square, bool needSine, bool needCosine)
    {
        var sq = Fixed384.FromBigInteger(square);
        var sBig = BigInteger.Zero;
        if (needSine)
        {
            var s = Fixed384.One;
            var t = Fixed384.One;
            var k = 0;
            while (true)
            {
                var prod = Fixed384.Multiply(in t, in sq);
                t = Fixed384.Divide(in prod, -((2 * k + 2) * (2 * k + 3)));
                k++;
                if (t.IsZero)
                    break;
                s = Fixed384.Add(in s, in t);
            }
            sBig = s.ToBigInteger();
        }

        var cBig = BigInteger.Zero;
        if (needCosine)
        {
            var c = Fixed384.One;
            var t = Fixed384.One;
            var k = 0;
            while (true)
            {
                var prod = Fixed384.Multiply(in t, in sq);
                t = Fixed384.Divide(in prod, -((2 * k + 1) * (2 * k + 2)));
                k++;
                if (t.IsZero)
                    break;
                c = Fixed384.Add(in c, in t);
            }
            cBig = c.ToBigInteger();
        }

        return (sBig, cBig);
    }

    // sin and cos of an exact value.
    private static (HighPrecisionValue Sine, HighPrecisionValue Cosine) SineCosineOf(HighPrecisionValue v, bool wantSine = true, bool wantCosine = true)
    {
        if (v.Mantissa.IsZero)
            return (new HighPrecisionValue(0, 0), HighPrecisionValue.One);
        var f = ToFixedValue(v);
        if (IsTiny(v))
        {
            var (s, c) = TinySeries(Multiply(f, f), wantSine, wantCosine);
            return (wantSine ? new HighPrecisionValue(v.Mantissa * s, v.Exponent - Bits) : default, wantCosine ? FromFixed(c) : default);
        }

        var n = FloorDivide(f + (Constants.HalfPi >> 1), Constants.HalfPi);
        var quadrant = (int)(((n % 4) + 4) % 4);
        var odd = (quadrant & 1) != 0;
        var needSeriesSine = odd ? wantCosine : wantSine;
        var needSeriesCosine = odd ? wantSine : wantCosine;
        var (sine, cosine) = SineCosineSeries(f - (n * Constants.HalfPi), needSeriesSine, needSeriesCosine);
        return quadrant switch
        {
            0 => (FromFixed(sine), FromFixed(cosine)),
            1 => (FromFixed(cosine), FromFixed(-sine)),
            2 => (FromFixed(-sine), FromFixed(-cosine)),
            _ => (FromFixed(-cosine), FromFixed(sine)),
        };
    }

    /// <summary>sin(x) for a finite double x.</summary>
    public static HighPrecisionValue Sin(double x) => SineCosineOf(HighPrecisionValue.FromDouble(x), wantSine: true, wantCosine: false).Sine;

    /// <summary>cos(x) for a finite double x.</summary>
    public static HighPrecisionValue Cos(double x) => SineCosineOf(HighPrecisionValue.FromDouble(x), wantSine: false, wantCosine: true).Cosine;

    /// <summary>tan(x) for a finite double x that is not an odd multiple of pi/2 (no double is).</summary>
    public static HighPrecisionValue Tan(double x)
    {
        var (sine, cosine) = SineCosineOf(HighPrecisionValue.FromDouble(x));
        return DivideValues(sine, cosine);
    }

    // atan of a fixed-point value in [0, 1] via 65-entry dyadic table atan(m/64) + atan((z - c_m) / (1 + c_m z)), |w| <= 2^-7.
    private static BigInteger ArctangentFixed(BigInteger z)
    {
        var zf = Fixed384.FromBigInteger(z);
        var m = Math.Clamp((int)Math.Round(zf.ToDouble() * 64.0, MidpointRounding.ToEven), 0, 64);
        ref readonly var cm = ref Constants.AtanGridPoints[m];
        Fixed384.Subtract(in zf, in cm, out var num);
        Fixed384.Multiply(in cm, in zf, out var cmz);
        var one = Fixed384.One;
        Fixed384.Add(in one, in cmz, out var den);
        Fixed384.DivideFixed(in num, in den, out var w);
        Fixed384.Multiply(in w, in w, out var square);
        var term = w;
        var sum = w;
        var k = 1;
        var sign = -1;
        while (true)
        {
            Fixed384.Multiply(in term, in square, out var nextTerm);
            term = nextTerm;
            if (term.IsZero)
                break;
            k += 2;
            Fixed384.Divide(in term, sign * k, out var step);
            Fixed384.AddInPlace(ref sum, in step);
            sign = -sign;
        }

        Fixed384.AddInPlace(ref sum, in Constants.AtanTable[m]);
        return sum.ToBigInteger();
    }

    private static HighPrecisionValue ArctangentOf(HighPrecisionValue v)
    {
        if (v.Mantissa.IsZero)
            return v;
        var a = Magnitude(v);
        HighPrecisionValue result;
        if (IsTiny(a))
        {
            var f = Fixed384.FromBigInteger(ToFixedValue(a));
            var square = Fixed384.Multiply(in f, in f);
            var series = Fixed384.One;
            var t = Fixed384.One;
            var k = 0;
            while (true)
            {
                t = Fixed384.Multiply(in t, in square).Negate();
                if (t.IsZero)
                    break;
                k++;
                var step = Fixed384.Divide(in t, (2 * k) + 1);
                series = Fixed384.Add(in series, in step);
            }

            result = new HighPrecisionValue(a.Mantissa * series.ToBigInteger(), a.Exponent - Bits);
        }
        else if (a.LeadingExponent > 0 || (a.LeadingExponent == 0 && ToFixedValue(a) > FixedOne))
        {
            var inverse = DivideValues(HighPrecisionValue.One, a);
            result = HalfPiValue.Subtract(FromFixed(ArctangentFixed(ToFixedValue(inverse))));
        }
        else
        {
            result = FromFixed(ArctangentFixed(ToFixedValue(a)));
        }

        return v.Mantissa.Sign < 0 ? Negate(result) : result;
    }

    /// <summary>atan(x) for a finite double x.</summary>
    public static HighPrecisionValue Atan(double x) => ArctangentOf(HighPrecisionValue.FromDouble(x));

    /// <summary>asin(x) for a finite double x in [-1, 1].</summary>
    public static HighPrecisionValue Asin(double x)
    {
        var v = HighPrecisionValue.FromDouble(x);
        if (v.Mantissa.IsZero)
            return v;
        var a = Magnitude(v);
        HighPrecisionValue result;
        if (IsTiny(a))
        {
            var f = Fixed384.FromBigInteger(ToFixedValue(a));
            Fixed384.Multiply(in f, in f, out var square);
            var series = Fixed384.One;
            var t = Fixed384.One;
            var k = 0;
            while (true)
            {
                k++;
                var odd = (2 * k) - 1;
                Fixed384.Multiply(in t, in square, out var prod);
                Fixed384.MultiplyInt(in prod, odd * odd, out var scaled);
                Fixed384.Divide(in scaled, (2 * k) * ((2 * k) + 1), out t);
                if (t.IsZero)
                    break;
                Fixed384.AddInPlace(ref series, in t);
            }

            result = new HighPrecisionValue(a.Mantissa * series.ToBigInteger(), a.Exponent - Bits);
        }
        else
        {
            var f = ToFixedValue(a);
            if (f == FixedOne)
            {
                result = HalfPiValue;
            }
            else
            {
                var ff = Fixed384.FromBigInteger(f);
                Fixed384.Multiply(in ff, in ff, out var f2);
                var one = Fixed384.One;
                Fixed384.Subtract(in one, in f2, out var oneMinusF2);
                if (oneMinusF2.Top >= Fixed384.FractionLimbs - 1)
                {
                    Fixed384.Sqrt(in oneMinusF2, out var rootFast);
                    result = ArctangentOf(DivideValues(FromFixed(f), FromFixed(rootFast.ToBigInteger())));
                }
                else
                {
                    result = ArctangentOf(DivideValues(FromFixed(f), FromFixed(SquareRootFixed(FixedOne - Multiply(f, f)))));
                }
            }
        }

        return v.Mantissa.Sign < 0 ? Negate(result) : result;
    }

    /// <summary>acos(x) for a finite double x in [-1, 1].</summary>
    public static HighPrecisionValue Acos(double x) => HalfPiValue.Subtract(Asin(x));

    /// <summary>atan2(y, x) for finite nonzero y and finite x (x = 0 gives plus or minus pi/2).</summary>
    public static HighPrecisionValue Atan2(double y, double x)
    {
        var vy = HighPrecisionValue.FromDouble(y);
        var vx = HighPrecisionValue.FromDouble(x);
        if (vx.Mantissa.IsZero)
            return y > 0d ? HalfPiValue : Negate(HalfPiValue);
        var result = ArctangentOf(DivideValues(Magnitude(vy), Magnitude(vx)));
        if (x < 0d)
            result = PiValue.Subtract(result);
        return y < 0d ? Negate(result) : result;
    }

    /// <summary>sinh(x) for a finite double x, with relative accuracy for tiny x; beyond +-800 a sentinel far past the double range.</summary>
    public static HighPrecisionValue Sinh(double x)
    {
        var v = HighPrecisionValue.FromDouble(x);
        if (v.Mantissa.IsZero)
            return v;
        if (IsTiny(v))
        {
            var f = Fixed384.FromBigInteger(ToFixedValue(v));
            var square = Fixed384.Multiply(in f, in f);
            var series = Fixed384.One;
            var t = Fixed384.One;
            var k = 0;
            while (true)
            {
                var prod = Fixed384.Multiply(in t, in square);
                t = Fixed384.Divide(in prod, (2 * k + 2) * (2 * k + 3));
                k++;
                if (t.IsZero)
                    break;
                series = Fixed384.Add(in series, in t);
            }

            return new HighPrecisionValue(v.Mantissa * series.ToBigInteger(), v.Exponent - Bits);
        }

        var difference = Exp(x).Subtract(Exp(-x));
        return new HighPrecisionValue(difference.Mantissa, difference.Exponent - 1);
    }

    /// <summary>cosh(x) for a finite double x; beyond +-800 a sentinel far past the double range.</summary>
    public static HighPrecisionValue Cosh(double x)
    {
        var sum = Exp(x).Add(Exp(-x));
        return new HighPrecisionValue(sum.Mantissa, sum.Exponent - 1);
    }

    /// <summary>tanh(x) for a finite double x.</summary>
    public static HighPrecisionValue Tanh(double x)
    {
        if (Math.Abs(x) >= 40d)
        {
            var twice = Exp(-2d * Math.Abs(x));
            var near = HighPrecisionValue.One.Subtract(new HighPrecisionValue(twice.Mantissa, twice.Exponent + 1));
            return x > 0d ? near : Negate(near);
        }

        var v = HighPrecisionValue.FromDouble(x);
        if (v.Mantissa.IsZero || IsTiny(v))
            return DivideValues(Sinh(x), Cosh(x));
        var expPos = Exp(x);
        var expNeg = Exp(-x);
        var diff = expPos.Subtract(expNeg);
        var sum = expPos.Add(expNeg);
        return DivideValues(
            new HighPrecisionValue(diff.Mantissa, diff.Exponent - 1),
            new HighPrecisionValue(sum.Mantissa, sum.Exponent - 1));
    }

    /// <summary>The real cube root of a finite double.</summary>
    public static HighPrecisionValue Cbrt(double x)
    {
        var v = HighPrecisionValue.FromDouble(x);
        if (v.Mantissa.IsZero)
            return v;
        var mantissa = BigInteger.Abs(v.Mantissa);
        var exponent = v.Exponent;
        var remainder = ((exponent % 3) + 3) % 3;
        mantissa <<= remainder;
        exponent -= remainder;
        var root = new HighPrecisionValue(IntegerCubeRoot(mantissa << (3 * CubeRootGuardBits)), (exponent - (3 * CubeRootGuardBits)) / 3);
        return v.Mantissa.Sign < 0 ? Negate(root) : root;
    }

    /// <summary>x^y for finite x and y where the result is real: x &gt; 0, or x &lt; 0 and y an integer; beyond the double range the sentinels 2^2000 and 2^-2000.</summary>
    public static HighPrecisionValue Pow(double x, double y)
    {
        var negative = x < 0d && y == Math.Floor(y) && Math.Abs(y) < 9007199254740992d && (((long)y) & 1L) == 1L;
        var exponent = Product(Ln(Math.Abs(x)), HighPrecisionValue.FromDouble(y));
        HighPrecisionValue result;
        if (exponent.Mantissa.IsZero)
        {
            result = HighPrecisionValue.One;
        }
        else if (exponent.LeadingExponent >= 11)
        {
            result = exponent.Mantissa.Sign > 0 ? Overflow : Underflow;
        }
        else
        {
            var approximate = exponent.Approximate();
            result = approximate > 800d ? Overflow : approximate < -800d ? Underflow : ExpFixed(ToFixedValue(exponent));
        }

        return negative ? Negate(result) : result;
    }
}
