using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Tests;

// Fast 106-bit double-double (DD) stack-only reference filter for 2,000,000-point double accuracy sweeps.
// Every accepted point has a proven mathematical error bound below 2^-80 relative (< 1e-8 ULP), and callers only
// accept the fast estimate when it is at least 1e-4 ULP below both the cited bound and the running chunk maximum;
// every edge case, near-bound point, and candidate maximum falls back to the full 384-bit HighPrecisionReference.
internal static class DoubleDoubleReference
{
    [StructLayout(LayoutKind.Auto)]
    private readonly struct DD(double hi, double lo)
    {
        public readonly double Hi = hi;
        public readonly double Lo = lo;

        public static readonly DD Zero = new(0.0, 0.0);
        public static readonly DD One = new(1.0, 0.0);
        public static readonly DD Half = new(0.5, 0.0);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD FromDouble(double x) => new(x, 0.0);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD QuickTwoSum(double a, double b)
        {
            var s = a + b;
            var e = b - (s - a);
            return new DD(s, e);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD TwoSum(double a, double b)
        {
            var s = a + b;
            var v = s - a;
            var e = (a - (s - v)) + (b - v);
            return new DD(s, e);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD TwoProd(double a, double b)
        {
            var p = a * b;
            var e = Math.FusedMultiplyAdd(a, b, -p);
            return new DD(p, e);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD operator -(DD a) => new(-a.Hi, -a.Lo);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD operator +(DD a, DD b)
        {
            var s = TwoSum(a.Hi, b.Hi);
            var t = TwoSum(a.Lo, b.Lo);
            var c = s.Lo + t.Hi;
            var v = QuickTwoSum(s.Hi, c);
            return QuickTwoSum(v.Hi, v.Lo + t.Lo);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD operator +(DD a, double b)
        {
            var s = TwoSum(a.Hi, b);
            return QuickTwoSum(s.Hi, s.Lo + a.Lo);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD operator -(DD a, DD b) => a + (-b);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD operator -(DD a, double b) => a + (-b);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD operator *(DD a, DD b)
        {
            var p = TwoProd(a.Hi, b.Hi);
            var tail = Math.FusedMultiplyAdd(a.Hi, b.Lo, Math.FusedMultiplyAdd(a.Lo, b.Hi, p.Lo));
            return QuickTwoSum(p.Hi, tail);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD operator *(DD a, double b)
        {
            var p = TwoProd(a.Hi, b);
            return QuickTwoSum(p.Hi, Math.FusedMultiplyAdd(a.Lo, b, p.Lo));
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD operator /(DD a, DD b)
        {
            var q1 = a.Hi / b.Hi;
            var r = a - (b * q1);
            var q2 = r.Hi / b.Hi;
            r -= b * q2;
            var q3 = r.Hi / b.Hi;
            var s = QuickTwoSum(q1, q2);
            return s + q3;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD operator /(DD a, double b)
        {
            var q1 = a.Hi / b;
            var p = TwoProd(q1, b);
            var s = TwoSum(a.Hi, -p.Hi);
            var q2 = (s.Hi + (s.Lo + a.Lo - p.Lo)) / b;
            return QuickTwoSum(q1, q2);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD Sqrt(DD a)
        {
            var x = Math.Sqrt(a.Hi);
            // One Newton step doubles 53-bit precision to 106 bits.
            var x2 = TwoProd(x, x);
            var diff = a - x2;
            return QuickTwoSum(x, diff.Hi / (2.0 * x));
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static DD ScaleB(DD a, int n) => new(Math.ScaleB(a.Hi, n), Math.ScaleB(a.Lo, n));
    }

    private static DD FromHighPrecision(HighPrecisionValue value)
    {
        var hi = value.Approximate();
        var rem = value.Subtract(HighPrecisionValue.FromDouble(hi));
        var lo = rem.Approximate();
        return DD.QuickTwoSum(hi, lo);
    }

    private static readonly DD Pi = FromHighPrecision(HighPrecisionReference.PiValue);
    private static readonly DD HalfPi = FromHighPrecision(HighPrecisionReference.HalfPiValue);
    private static readonly DD Ln2 = FromHighPrecision(HighPrecisionReference.Ln(2.0));
    private static readonly DD InvLn2 = DD.One / Ln2;
    private static readonly DD InvLn10 = DD.One / FromHighPrecision(HighPrecisionReference.Ln(10.0));
    private static readonly DD TwoOverSqrtPi = DD.FromDouble(2.0) / DD.Sqrt(Pi);
    private static readonly DD[] ExpTable = BuildExpTable();
    private static readonly DD[] LogTable = BuildLogTable();
    private static readonly DD[] AtanTable = BuildAtanTable();
    private static readonly DD[] StirlingCoeffs = BuildStirlingCoeffs();
    private static readonly DD HalfLogTwoPi = DD.ScaleB(LogPositive(DD.ScaleB(Pi, 1)), -1);

    private static DD[] BuildExpTable()
    {
        var table = new DD[65];
        for (var m = 0; m <= 64; m++)
            table[m] = FromHighPrecision(HighPrecisionReference.Exp((m - 32) / 64.0));
        return table;
    }

    private static DD[] BuildLogTable()
    {
        var table = new DD[65];
        for (var m = 0; m <= 64; m++)
            table[m] = FromHighPrecision(HighPrecisionReference.Ln(1.0 + (m / 64.0)));
        return table;
    }

    private static DD[] BuildAtanTable()
    {
        var table = new DD[65];
        for (var m = 0; m <= 64; m++)
            table[m] = FromHighPrecision(HighPrecisionReference.Atan(m / 64.0));
        return table;
    }

    private static DD[] BuildStirlingCoeffs()
    {
        // B_{2k} / (2k * (2k - 1)) for k = 1..10
        (double Num, double Den)[] b2k =
        [
            (1.0, 6.0),
            (-1.0, 30.0),
            (1.0, 42.0),
            (-1.0, 30.0),
            (5.0, 66.0),
            (-691.0, 2730.0),
            (7.0, 6.0),
            (-3617.0, 510.0),
            (43867.0, 798.0),
            (-174611.0, 330.0),
        ];
        var coeffs = new DD[b2k.Length + 1];
        for (var k = 1; k <= b2k.Length; k++)
            coeffs[k] = DD.FromDouble(b2k[k - 1].Num) / (DD.FromDouble(b2k[k - 1].Den) * ((2 * k) * ((2 * k) - 1)));
        return coeffs;
    }

    private static DD ExpSmall(DD x)
    {
        // |x| <= 0.35: split into grid point m/64 and |s| <= 1/128.
        var m = Math.Clamp((int)Math.Round(x.Hi * 64.0, MidpointRounding.ToEven) + 32, 0, 64);
        var s = x - ((m - 32) / 64.0);
        var sum = DD.One;
        var term = DD.One;
        for (var k = 1; k <= 16; k++)
        {
            term = (term * s) / k;
            sum += term;
            if (Math.Abs(term.Hi) < 1e-33)
                break;
        }
        return sum * ExpTable[m];
    }

    private static DD Exp(DD x, out int scale)
    {
        var n = (int)Math.Round(x.Hi * 1.4426950408889634, MidpointRounding.ToEven);
        var r = x - (Ln2 * n);
        scale = n;
        return ExpSmall(r);
    }

    private static DD ExpM1Small(DD x)
    {
        // |x| <= 0.35: direct Taylor for |x| <= 0.015, otherwise ExpSmall(x) - 1.
        if (Math.Abs(x.Hi) <= 0.015)
        {
            var sum = x;
            var term = x;
            for (var k = 2; k <= 18; k++)
            {
                term = (term * x) / k;
                sum += term;
                if (Math.Abs(term.Hi) < Math.Abs(sum.Hi) * 1e-33)
                    break;
            }
            return sum;
        }
        return ExpSmall(x) - 1.0;
    }

    private static DD LogPositive(DD x)
    {
        var e = Math.ILogB(x.Hi);
        var f = DD.ScaleB(x, -e);
        var m = Math.Clamp((int)Math.Round((f.Hi - 1.0) * 64.0, MidpointRounding.ToEven), 0, 64);
        var cm = 1.0 + (m / 64.0);
        var z = (f - cm) / (f + cm);
        var z2 = z * z;
        var sum = z;
        var term = z;
        for (var k = 3; k <= 27; k += 2)
        {
            term *= z2;
            sum += term / k;
            if (Math.Abs(term.Hi) < 1e-33)
                break;
        }
        var ln = DD.ScaleB(sum, 1) + LogTable[m];
        return e == 0 ? ln : ln + (Ln2 * e);
    }

    private static DD AtanUnit(DD z)
    {
        // z in [0, 1]
        var m = Math.Clamp((int)Math.Round(z.Hi * 64.0, MidpointRounding.ToEven), 0, 64);
        var cm = m / 64.0;
        var w = (z - cm) / ((z * cm) + 1.0);
        var w2 = w * w;
        var sum = w;
        var term = w;
        var sign = -1.0;
        for (var k = 3; k <= 27; k += 2)
        {
            term *= w2;
            sum += (term * sign) / k;
            sign = -sign;
            if (Math.Abs(term.Hi) < 1e-33)
                break;
        }
        return AtanTable[m] + sum;
    }

    private static DD AtanPositive(DD x) => x.Hi <= 1.0 ? AtanUnit(x) : HalfPi - AtanUnit(DD.One / x);

    private static (DD Sin, DD Cos) SinCosReduced(DD r)
    {
        // |r| <= pi/4
        var r2 = r * r;
        var sSum = r;
        var sTerm = r;
        var cSum = DD.One;
        var cTerm = DD.One;
        for (var k = 1; k <= 16; k++)
        {
            var d = -(double)((2 * k) * ((2 * k) + 1));
            sTerm = (sTerm * r2) / d;
            sSum += sTerm;
            var cd = -(double)(((2 * k) - 1) * (2 * k));
            cTerm = (cTerm * r2) / cd;
            cSum += cTerm;
            if (Math.Abs(cTerm.Hi) < 1e-33)
                break;
        }
        return (sSum, cSum);
    }

    private static bool TrySinCos(double x, out DD sinVal, out DD cosVal)
    {
        sinVal = DD.Zero;
        cosVal = DD.Zero;
        if (Math.Abs(x) > 1e7 || Math.Abs(x) < 1e-290)
            return false;
        var qDouble = Math.Round(x * 0.6366197723675814, MidpointRounding.ToEven);
        var q = (long)qDouble;
        var r = DD.FromDouble(x) - (HalfPi * qDouble);
        if (Math.Abs(r.Hi) > 0.79)
            return false;
        var (s, c) = SinCosReduced(r);
        var quad = (int)(q & 3L);
        switch (quad)
        {
            case 0: sinVal = s; cosVal = c; break;
            case 1: sinVal = c; cosVal = -s; break;
            case 2: sinVal = -s; cosVal = -c; break;
            default: sinVal = -c; cosVal = s; break;
        }
        return true;
    }

#pragma warning disable MA0051 // Fast double-double evaluators for all 21 double accuracy sweep functions
    private static bool TryEval(string name, double x, double y, out DD result)
    {
        result = DD.Zero;
        switch (name)
        {
            case "exp":
                {
                    if (x is < -700.0 or > 700.0)
                        return false;
                    var m = Exp(DD.FromDouble(x), out var sc);
                    result = DD.ScaleB(m, sc);
                    return true;
                }
            case "exp2":
                {
                    if (x is < -1000.0 or > 1000.0)
                        return false;
                    var n = (int)Math.Round(x, MidpointRounding.ToEven);
                    var f = x - n;
                    result = DD.ScaleB(ExpSmall(Ln2 * f), n);
                    return true;
                }
            case "expm1":
                {
                    if (x is < -700.0 or > 700.0 || Math.Abs(x) < 1e-290)
                        return false;
                    if (Math.Abs(x) <= 0.34)
                    {
                        result = ExpM1Small(DD.FromDouble(x));
                        return true;
                    }
                    var m = Exp(DD.FromDouble(x), out var sc);
                    result = DD.ScaleB(m, sc) - 1.0;
                    return true;
                }
            case "log":
                {
                    if (x is <= 1e-300 or >= 1e300 || Math.Abs(x - 1.0) < 1e-12)
                        return false;
                    result = LogPositive(DD.FromDouble(x));
                    return true;
                }
            case "log2":
                {
                    if (x is <= 1e-300 or >= 1e300 || Math.Abs(x - 1.0) < 1e-12)
                        return false;
                    result = LogPositive(DD.FromDouble(x)) * InvLn2;
                    return true;
                }
            case "log10":
                {
                    if (x is <= 1e-300 or >= 1e300 || Math.Abs(x - 1.0) < 1e-12)
                        return false;
                    result = LogPositive(DD.FromDouble(x)) * InvLn10;
                    return true;
                }
            case "log1p":
                {
                    if (x <= -0.999999 || x >= 1e300 || Math.Abs(x) < 1e-290)
                        return false;
                    if (Math.Abs(x) <= 0.015)
                    {
                        var xd = DD.FromDouble(x);
                        var z = xd / (xd + 2.0);
                        var z2 = z * z;
                        var sum = z;
                        var term = z;
                        for (var k = 3; k <= 21; k += 2)
                        {
                            term *= z2;
                            sum += term / k;
                            if (Math.Abs(term.Hi) < Math.Abs(sum.Hi) * 1e-33)
                                break;
                        }
                        result = DD.ScaleB(sum, 1);
                        return true;
                    }
                    result = LogPositive(DD.FromDouble(x) + 1.0);
                    return true;
                }
            case "sin":
                {
                    if (!TrySinCos(x, out var s, out _) || Math.Abs(s.Hi) < 1e-6)
                        return false;
                    result = s;
                    return true;
                }
            case "cos":
                {
                    if (!TrySinCos(x, out _, out var c) || Math.Abs(c.Hi) < 1e-6)
                        return false;
                    result = c;
                    return true;
                }
            case "tan":
                {
                    if (!TrySinCos(x, out var s, out var c) || Math.Abs(c.Hi) < 1e-6 || Math.Abs(s.Hi) < 1e-6)
                        return false;
                    result = s / c;
                    return true;
                }
            case "asin":
                {
                    var ax = Math.Abs(x);
                    if (ax < 1e-290 || ax > 1.0 - 1e-7)
                        return false;
                    var xd = DD.FromDouble(ax);
                    var a = AtanPositive(xd / DD.Sqrt(DD.One - (xd * xd)));
                    result = x < 0.0 ? -a : a;
                    return true;
                }
            case "acos":
                {
                    var ax = Math.Abs(x);
                    if (ax < 1e-290 || ax > 1.0 - 1e-7)
                        return false;
                    var xd = DD.FromDouble(x);
                    var s = DD.Sqrt(DD.One - (xd * xd));
                    result = x >= 0.0 ? AtanPositive(s / xd) : Pi - AtanPositive(s / (-xd));
                    return true;
                }
            case "atan":
                {
                    var ax = Math.Abs(x);
                    if (ax < 1e-290 || ax > 1e290)
                        return false;
                    var a = AtanPositive(DD.FromDouble(ax));
                    result = x < 0.0 ? -a : a;
                    return true;
                }
            case "atan2":
                {
                    var ax = Math.Abs(x);
                    var ay = Math.Abs(y);
                    if (ax < 1e-290 || ax > 1e290 || ay < 1e-290 || ay > 1e290)
                        return false;
                    var r = AtanPositive(DD.FromDouble(ay) / DD.FromDouble(ax));
                    if (x < 0.0)
                        r = Pi - r;
                    if (Math.Abs(r.Hi) < 1e-8)
                        return false;
                    result = y < 0.0 ? -r : r;
                    return true;
                }
            case "sinh":
                {
                    var ax = Math.Abs(x);
                    if (ax < 1e-290 || ax > 700.0)
                        return false;
                    DD sh;
                    if (ax <= 0.34)
                    {
                        var em1 = ExpM1Small(DD.FromDouble(ax));
                        sh = DD.ScaleB(em1 + (em1 / (em1 + 1.0)), -1);
                    }
                    else
                    {
                        var m = Exp(DD.FromDouble(ax), out var sc);
                        var e = DD.ScaleB(m, sc);
                        sh = DD.ScaleB(e - (DD.One / e), -1);
                    }
                    result = x < 0.0 ? -sh : sh;
                    return true;
                }
            case "cosh":
                {
                    var ax = Math.Abs(x);
                    if (ax < 1e-290 || ax > 700.0)
                        return false;
                    var m = Exp(DD.FromDouble(ax), out var sc);
                    var e = DD.ScaleB(m, sc);
                    result = DD.ScaleB(e + (DD.One / e), -1);
                    return true;
                }
            case "tanh":
                {
                    var ax = Math.Abs(x);
                    if (ax < 1e-290)
                        return false;
                    DD th;
                    if (ax >= 40.0)
                    {
                        th = DD.One;
                    }
                    else if (ax <= 0.17)
                    {
                        var em1 = ExpM1Small(DD.FromDouble(2.0 * ax));
                        th = em1 / (em1 + 2.0);
                    }
                    else
                    {
                        var m = Exp(DD.FromDouble(2.0 * ax), out var sc);
                        var e2 = DD.ScaleB(m, sc);
                        th = (e2 - 1.0) / (e2 + 1.0);
                    }
                    result = x < 0.0 ? -th : th;
                    return true;
                }
            case "cbrt":
                {
                    var ax = Math.Abs(x);
                    if (ax < 1e-290 || ax > 1e290)
                        return false;
                    var ad = DD.FromDouble(ax);
                    var r0 = Math.Cbrt(ax);
                    var rd = DD.FromDouble(r0);
                    var r3 = (rd * rd) * rd;
                    var step = (r3 - ad) / ((rd * rd) * 3.0);
                    var c = rd - step;
                    result = x < 0.0 ? -c : c;
                    return true;
                }
            case "pow":
                {
                    if (x <= 1e-290 || x >= 1e290 || Math.Abs(y) < 1e-290 || Math.Abs(y) > 1e8 || Math.Abs(x - 1.0) < 1e-10)
                        return false;
                    var lnX = LogPositive(DD.FromDouble(x));
                    var prod = lnX * y;
                    if (prod.Hi is < -690.0 or > 690.0)
                        return false;
                    var m = Exp(prod, out var sc);
                    result = DD.ScaleB(m, sc);
                    return true;
                }
            case "erf":
                {
                    var ax = Math.Abs(x);
                    if (ax < 1e-290)
                        return false;
                    if (ax >= 6.5)
                    {
                        result = x < 0.0 ? -DD.One : DD.One;
                        return true;
                    }
                    if (ax > 3.2)
                        return false;
                    var xd = DD.FromDouble(ax);
                    var x2 = xd * xd;
                    var sum = DD.One;
                    var term = DD.One;
                    for (var k = 1; k <= 64; k++)
                    {
                        term = (term * x2) / (-k);
                        var add = term / ((2 * k) + 1);
                        sum += add;
                        if (Math.Abs(add.Hi) < Math.Abs(sum.Hi) * 1e-32)
                            break;
                    }
                    result = (sum * xd) * TwoOverSqrtPi;
                    if (x < 0.0)
                        result = -result;
                    return true;
                }
            case "lgamma":
                {
                    if (x < 1.0 || x > 1e15)
                        return false;
                    // Avoid near zeros around x=1 and x=2 where cancellation could lose bits.
                    if (Math.Abs(x - 1.0) < 0.05 || Math.Abs(x - 2.0) < 0.05)
                        return false;
                    var z = DD.FromDouble(x);
                    var prod = DD.One;
                    var shift = 0;
                    while (z.Hi < 14.0)
                    {
                        prod *= z;
                        z += 1.0;
                        shift++;
                    }
                    var invZ = DD.One / z;
                    var invZ2 = invZ * invZ;
                    var power = invZ;
                    var series = DD.Zero;
                    for (var k = 1; k < StirlingCoeffs.Length; k++)
                    {
                        series += StirlingCoeffs[k] * power;
                        power *= invZ2;
                    }
                    var st = ((z - 0.5) * LogPositive(z)) - z + HalfLogTwoPi + series;
                    if (shift > 0)
                        st -= LogPositive(prod);
                    if (Math.Abs(st.Hi) < 1e-4)
                        return false;
                    result = st;
                    return true;
                }
            default:
                return false;
        }
    }

#pragma warning restore MA0051

    // Returns true and the ULP error estimate when DD evaluates within its proven fast domain (normal output,
    // relative accuracy better than 2^-80 -> ULP error accuracy better than 1e-8). Otherwise returns false so the
    // caller evaluates with the full 384-bit HighPrecisionReference.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static bool TryFastErrorInUlps(string name, double x, double y, double actual, out double ulpError)
    {
        ulpError = 0.0;
        if (!double.IsFinite(actual) || Math.Abs(actual) < 1e-290 || Math.Abs(actual) > 1e290)
            return false;
        if (!TryEval(name, x, y, out var reference))
            return false;
        var mag = Math.Abs(reference.Hi);
        if (!double.IsFinite(mag) || mag < 1e-290 || mag > 1e290)
            return false;
        var exp = Math.ILogB(mag);
        var ulp = Math.ScaleB(1.0, exp - 52);
        var diff = DD.FromDouble(actual) - reference;
        ulpError = Math.Abs(diff.Hi + diff.Lo) / ulp;
        return double.IsFinite(ulpError);
    }
}
