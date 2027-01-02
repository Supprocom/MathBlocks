using System.Globalization;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The accuracy proof of the double circular, hyperbolic, power and special functions of MathBlockDoubleTrigonometric, MathBlockDoubleHyperbolic,
/// MathBlockDoublePower and MathBlockDoubleSpecial: exact special values and the class matrix in the normal category, about 20,000 fixed-seed points per
/// function against the 384-bit reference, and in the Exhaustive category 2,000,000 points per function with a table row (function, cited bound, measured
/// maximum ulp, worst input in hex). The cited bounds are those of the CUDA Math API double functions (CUDA Programming Guide, Mathematical Functions,
/// double-precision table): 2 ulp for sin, cos, tan, asin, acos, atan, atan2, sinh, pow and erf; 1 ulp for cosh, tanh and cbrt; 4 ulp for lgamma outside
/// [-23.0001, -2.2637] (the interval the table names, where the error is larger because lgamma has its zeros there).
/// </summary>
public sealed class MathBlockDoubleTrigPowAccuracyTests(ITestOutputHelper output)
{
    private const int NormalPoints = 20_000;
    private const int ExhaustivePoints = 2_000_000;
    private const int ChunkSize = 25_000;
    private const ulong CanonicalNaNBits = 0x7ff8_0000_0000_0000ul;
    private const double LogGammaExceptionLow = -23.0001;
    private const double LogGammaExceptionHigh = -2.2637;

    private static class Api
    {
        public static readonly Func<double, double> Sine = Unary("MathBlockDoubleTrigonometric", "Sine");
        public static readonly Func<double, double> Cosine = Unary("MathBlockDoubleTrigonometric", "Cosine");
        public static readonly Func<double, double> Tangent = Unary("MathBlockDoubleTrigonometric", "Tangent");
        public static readonly Func<double, double> ArcSine = Unary("MathBlockDoubleTrigonometric", "ArcSine");
        public static readonly Func<double, double> ArcCosine = Unary("MathBlockDoubleTrigonometric", "ArcCosine");
        public static readonly Func<double, double> ArcTangent = Unary("MathBlockDoubleTrigonometric", "ArcTangent");
        public static readonly Func<double, double, double> ArcTangent2 = Binary("MathBlockDoubleTrigonometric", "ArcTangent2");
        public static readonly Func<double, double> HyperbolicSine = Unary("MathBlockDoubleHyperbolic", "HyperbolicSine");
        public static readonly Func<double, double> HyperbolicCosine = Unary("MathBlockDoubleHyperbolic", "HyperbolicCosine");
        public static readonly Func<double, double> HyperbolicTangent = Unary("MathBlockDoubleHyperbolic", "HyperbolicTangent");
        public static readonly Func<double, double> CubeRoot = Unary("MathBlockDoublePower", "CubeRoot");
        public static readonly Func<double, double, double> Power = Binary("MathBlockDoublePower", "Power");
        public static readonly Func<double, double> ErrorFunction = Unary("MathBlockDoubleSpecial", "ErrorFunction");
        public static readonly Func<double, double> LogGamma = Unary("MathBlockDoubleSpecial", "LogGamma");

        // The trigonometric domain: |x| up to this value is computed, beyond it the result is the canonical NaN.
        public static readonly double TrigonometricLimit = (double)ApiType("MathBlockDoubleTrigonometric")
            .GetField("DoubleTrigDomainLimit", BindingFlags.Public | BindingFlags.Static)!.GetRawConstantValue()!;

        private static Type ApiType(string name) => typeof(MathBlockValue).Assembly.GetType("Supprocom.MathBlocks." + name, throwOnError: true)!;

        private static Func<double, double> Unary(string type, string name) =>
            ApiType(type).GetMethod(name, BindingFlags.Public | BindingFlags.Static, [typeof(double)])!.CreateDelegate<Func<double, double>>();

        private static Func<double, double, double> Binary(string type, string name) =>
            ApiType(type).GetMethod(name, BindingFlags.Public | BindingFlags.Static, [typeof(double), typeof(double)])!.CreateDelegate<Func<double, double, double>>();
    }

    private static double Pow2(int exponent) => Math.ScaleB(1d, exponent);

    private static double Bits(ulong bits) => BitConverter.UInt64BitsToDouble(bits);

    private static ulong ToBits(double value) => BitConverter.DoubleToUInt64Bits(value);

    private static void Exactly(double expected, double actual, string label) =>
        Assert.True(ToBits(expected) == ToBits(actual), $"{label}: expected 0x{ToBits(expected):x16}, got 0x{ToBits(actual):x16}");

    private static void CanonicalNaN(double actual, string label) => Exactly(Bits(CanonicalNaNBits), actual, label);

    private static void WithinBound(string label, double result, HighPrecisionValue reference, double bound)
    {
        var error = UlpMeasure.ErrorInUlps(result, reference);
        Assert.True(error <= bound, string.Create(CultureInfo.InvariantCulture, $"{label}: {error:F4} ulp, result 0x{ToBits(result):x16}"));
    }

    private static readonly double[] NaNs =
    [
        double.NaN,
        Bits(0xfff8_0000_0000_0000ul),
        Bits(0x7ff0_0000_0000_0001ul),
        Bits(0xfff0_dead_beef_0001ul),
    ];

    private static HighPrecisionValue Negated(HighPrecisionValue value) => new(-value.Mantissa, value.Exponent);

    private static HighPrecisionValue Scaled(HighPrecisionValue value, int exponentShift) => new(value.Mantissa, value.Exponent + exponentShift);

    private static string Name(string function, double x) => string.Create(CultureInfo.InvariantCulture, $"{function}({x:R})");

    private static string Name(string function, double x, double y) => string.Create(CultureInfo.InvariantCulture, $"{function}({x:R}, {y:R})");

    // ---- class matrices: argument lists ----

    private static List<double> PowersOfTwo(int low, int high, int step)
    {
        var list = new List<double>();
        for (var k = low; k <= high; k += step)
            list.Add(Pow2(k));
        return list;
    }

    private static double[] WithNegatives(IEnumerable<double> values) => [.. values.SelectMany(v => new[] { v, -v })];

    // ---- exact special values and class matrices ----

    /// <summary>sin: signed zeros and tiny values exact, the domain edges, NaN, the class matrix.</summary>
    [Fact]
    public void SineClassMatrix()
    {
        Exactly(0d, Api.Sine(0d), "sin(+0)");
        Exactly(-0d, Api.Sine(-0d), "sin(-0)");
        Exactly(double.Epsilon, Api.Sine(double.Epsilon), "sin(min subnormal)");
        Exactly(-1e-300, Api.Sine(-1e-300), "sin(-1e-300)");
        Exactly(Pow2(-30), Api.Sine(Pow2(-30)), "sin(2^-30)");
        foreach (var x in InfinitiesAndNaNs())
            CanonicalNaN(Api.Sine(x), Name("sin", x));
        foreach (var x in TrigonometricMatrix())
            WithinBound(Name("sin", x), Api.Sine(x), HighPrecisionReference.Sin(x), 2d);
    }

    /// <summary>cos: cos(+-0) = 1, NaN, the class matrix.</summary>
    [Fact]
    public void CosineClassMatrix()
    {
        Exactly(1d, Api.Cosine(0d), "cos(+0)");
        Exactly(1d, Api.Cosine(-0d), "cos(-0)");
        Exactly(1d, Api.Cosine(double.Epsilon), "cos(min subnormal)");
        Exactly(1d, Api.Cosine(1e-10), "cos(1e-10)");
        foreach (var x in InfinitiesAndNaNs())
            CanonicalNaN(Api.Cosine(x), Name("cos", x));
        foreach (var x in TrigonometricMatrix())
            WithinBound(Name("cos", x), Api.Cosine(x), HighPrecisionReference.Cos(x), 2d);
    }

    /// <summary>tan: signed zeros and tiny values exact, NaN, the class matrix (near the poles too).</summary>
    [Fact]
    public void TangentClassMatrix()
    {
        Exactly(0d, Api.Tangent(0d), "tan(+0)");
        Exactly(-0d, Api.Tangent(-0d), "tan(-0)");
        Exactly(double.Epsilon, Api.Tangent(double.Epsilon), "tan(min subnormal)");
        Exactly(-1e-300, Api.Tangent(-1e-300), "tan(-1e-300)");
        foreach (var x in InfinitiesAndNaNs())
            CanonicalNaN(Api.Tangent(x), Name("tan", x));
        foreach (var x in TrigonometricMatrix())
            WithinBound(Name("tan", x), Api.Tangent(x), HighPrecisionReference.Tan(x), 2d);
    }

    /// <summary>The domain rule: |x| up to the limit is computed (the limit itself against the reference), the next double above it, its negative, the infinities and NaN are the canonical NaN.</summary>
    [Fact]
    public void TrigonometricDomainEdges()
    {
        var limit = Api.TrigonometricLimit;
        foreach (var x in InfinitiesAndNaNs())
        {
            CanonicalNaN(Api.Sine(x), Name("sin", x));
            CanonicalNaN(Api.Cosine(x), Name("cos", x));
            CanonicalNaN(Api.Tangent(x), Name("tan", x));
        }

        if (double.IsInfinity(limit))
            return;
        Assert.True(limit >= 1d, "the limit is at least 1");
        foreach (var x in new[] { limit, -limit, Math.BitDecrement(limit), -Math.BitDecrement(limit) })
        {
            if (Math.Abs(x) > Pow2(100))
                continue;
            WithinBound(Name("sin", x), Api.Sine(x), HighPrecisionReference.Sin(x), 2d);
            WithinBound(Name("cos", x), Api.Cosine(x), HighPrecisionReference.Cos(x), 2d);
            WithinBound(Name("tan", x), Api.Tangent(x), HighPrecisionReference.Tan(x), 2d);
        }

        var above = Math.BitIncrement(limit);
        foreach (var x in new[] { above, -above, double.MaxValue, -double.MaxValue })
        {
            CanonicalNaN(Api.Sine(x), Name("sin", x));
            CanonicalNaN(Api.Cosine(x), Name("cos", x));
            CanonicalNaN(Api.Tangent(x), Name("tan", x));
        }
    }

    private static double[] InfinitiesAndNaNs() => [double.PositiveInfinity, double.NegativeInfinity, .. NaNs];

    private static double[] TrigonometricMatrix()
    {
        var limit = Math.Min(Api.TrigonometricLimit, Pow2(100));
        var list = new List<double>
        {
            0.1, 0.5, 0.7853981633974483, 0.7853981633974484, 1d, 1.5707963267948966, 1.5707963267948968, 2d, 3d, 3.141592653589793, 4d, 4.71238898038469, 6d,
            6.283185307179586, 10d, 12.566370614359172, 100d, 1000d, 1e5, 823549.66, 823549.67, 823550d, 1e6, 1e7, 1e10, 1e15, 4.503599627370496e15, 9007199254740991d,
            Math.E, 1e-5, 1e-10, 0.3, 2.356194490192345, 2.356194490192345 + 4.4e-16, 355d, 103993d, 104348d, 833719d, 1.3043817825332783e8,
            Bits(0x4005_bf0a_8b14_5769ul), Bits(0x3fe9_21fb_5444_2d18ul), Bits(0x41d0_0000_0000_0000ul), Bits(0x4320_0000_0000_0001ul),
        };
        list.AddRange(PowersOfTwo(-1074, 52, 7));
        for (var k = 1; k <= 22; k++)
            list.Add(Math.Pow(10d, k));
        var withNegatives = WithNegatives(list.Where(v => v <= limit));
        return [.. withNegatives, limit, -limit];
    }

    /// <summary>asin: signed zeros exact, +-1 the double pi/2, |x| &gt; 1 and NaN canonical, the class matrix.</summary>
    [Fact]
    public void ArcSineClassMatrix()
    {
        Exactly(0d, Api.ArcSine(0d), "asin(+0)");
        Exactly(-0d, Api.ArcSine(-0d), "asin(-0)");
        Exactly(double.Epsilon, Api.ArcSine(double.Epsilon), "asin(min subnormal)");
        Exactly(-1e-300, Api.ArcSine(-1e-300), "asin(-1e-300)");
        WithinBound("asin(1)", Api.ArcSine(1d), HighPrecisionReference.HalfPiValue, 2d);
        WithinBound("asin(-1)", Api.ArcSine(-1d), Negated(HighPrecisionReference.HalfPiValue), 2d);
        foreach (var x in OutsideUnitInterval())
            CanonicalNaN(Api.ArcSine(x), Name("asin", x));
        foreach (var x in UnitIntervalMatrix())
            WithinBound(Name("asin", x), Api.ArcSine(x), HighPrecisionReference.Asin(x), 2d);
    }

    /// <summary>acos: acos(1) = +0, acos(-1) the double pi, |x| &gt; 1 and NaN canonical, the class matrix.</summary>
    [Fact]
    public void ArcCosineClassMatrix()
    {
        Exactly(0d, Api.ArcCosine(1d), "acos(1)");
        WithinBound("acos(-1)", Api.ArcCosine(-1d), HighPrecisionReference.PiValue, 2d);
        WithinBound("acos(+0)", Api.ArcCosine(0d), HighPrecisionReference.HalfPiValue, 2d);
        WithinBound("acos(-0)", Api.ArcCosine(-0d), HighPrecisionReference.HalfPiValue, 2d);
        foreach (var x in OutsideUnitInterval())
            CanonicalNaN(Api.ArcCosine(x), Name("acos", x));
        foreach (var x in UnitIntervalMatrix())
            WithinBound(Name("acos", x), Api.ArcCosine(x), HighPrecisionReference.Acos(x), 2d);
    }

    private static double[] OutsideUnitInterval() =>
        [1.0000000000000002, -1.0000000000000002, 2d, -2d, 1e300, -1e300, double.MaxValue, double.PositiveInfinity, double.NegativeInfinity, .. NaNs];

    private static double[] UnitIntervalMatrix()
    {
        var list = new List<double>
        {
            0.1, 0.3, 0.5, 0.5000000000000001, 0.49999999999999994, 0.7071067811865476, 0.8, 0.9, 0.975, 0.9750000000000001, 0.99, 0.9999999999999999,
            0.9999999999999998, 1e-5, 1e-10, 1e-20, 1e-300, 7.450580596923828e-9, 3.725290298461914e-9, 0.2, 0.4375, 0.6875, 0.84375, 0.9375,
            Bits(0x3fe0_21b6_a88c_0d17ul), Bits(0x3c60_0000_0000_0000ul), Bits(0x3c60_0000_0000_0001ul),
        };
        list.AddRange(PowersOfTwo(-1074, -1, 9));
        return WithNegatives(list);
    }

    /// <summary>atan: signed zeros and tiny values exact, +-infinity the double pi/2, NaN canonical, the class matrix.</summary>
    [Fact]
    public void ArcTangentClassMatrix()
    {
        Exactly(0d, Api.ArcTangent(0d), "atan(+0)");
        Exactly(-0d, Api.ArcTangent(-0d), "atan(-0)");
        Exactly(double.Epsilon, Api.ArcTangent(double.Epsilon), "atan(min subnormal)");
        Exactly(-1e-300, Api.ArcTangent(-1e-300), "atan(-1e-300)");
        WithinBound("atan(+inf)", Api.ArcTangent(double.PositiveInfinity), HighPrecisionReference.HalfPiValue, 2d);
        WithinBound("atan(-inf)", Api.ArcTangent(double.NegativeInfinity), Negated(HighPrecisionReference.HalfPiValue), 2d);
        foreach (var nan in NaNs)
            CanonicalNaN(Api.ArcTangent(nan), "atan(NaN)");
        var list = new List<double>
        {
            0.1, 0.4375, 0.4374999999999999, 0.5, 0.6875, 0.6875000000000001, 1d, 1.1875, 1.1875000000000002, 1.5, 2d, 2.4375, 2.4375000000000004, 3d, 10d, 1e5, 1e10,
            7.378697629483821e19, 7.378697629483822e19, 1e300, double.MaxValue, 1e-5, 1e-9, 1.862645149230957e-9, 0.3, 0.7, 1.0000000000000002, 0.9999999999999999,
        };
        list.AddRange(PowersOfTwo(-1074, 1023, 11));
        foreach (var x in WithNegatives(list))
            WithinBound(Name("atan", x), Api.ArcTangent(x), HighPrecisionReference.Atan(x), 2d);
    }

    /// <summary>atan2: the IEEE special cases for zeros: signed zero results exact, the angles 0, pi/2 and pi in the bound.</summary>
    [Fact]
    public void ArcTangent2ZeroCases()
    {
        var pi = HighPrecisionReference.PiValue;
        var half = HighPrecisionReference.HalfPiValue;
        Exactly(0d, Api.ArcTangent2(0d, 1d), "atan2(+0, 1)");
        Exactly(-0d, Api.ArcTangent2(-0d, 1d), "atan2(-0, 1)");
        Exactly(0d, Api.ArcTangent2(0d, 5d), "atan2(+0, 5)");
        Exactly(-0d, Api.ArcTangent2(-0d, 5d), "atan2(-0, 5)");
        Exactly(0d, Api.ArcTangent2(0d, 0d), "atan2(+0, +0)");
        Exactly(-0d, Api.ArcTangent2(-0d, 0d), "atan2(-0, +0)");
        WithinBound("atan2(+0, -5)", Api.ArcTangent2(0d, -5d), pi, 2d);
        WithinBound("atan2(-0, -5)", Api.ArcTangent2(-0d, -5d), Negated(pi), 2d);
        WithinBound("atan2(+0, -0)", Api.ArcTangent2(0d, -0d), pi, 2d);
        WithinBound("atan2(-0, -0)", Api.ArcTangent2(-0d, -0d), Negated(pi), 2d);
        WithinBound("atan2(3, +0)", Api.ArcTangent2(3d, 0d), half, 2d);
        WithinBound("atan2(3, -0)", Api.ArcTangent2(3d, -0d), half, 2d);
        WithinBound("atan2(-3, +0)", Api.ArcTangent2(-3d, 0d), Negated(half), 2d);
    }

    /// <summary>atan2: the infinities and NaN.</summary>
    [Fact]
    public void ArcTangent2InfinityAndNaNCases()
    {
        var pi = HighPrecisionReference.PiValue;
        var half = HighPrecisionReference.HalfPiValue;
        var threeQuarters = new HighPrecisionValue(pi.Mantissa * 3, pi.Exponent - 2);
        WithinBound("atan2(+inf, +inf)", Api.ArcTangent2(double.PositiveInfinity, double.PositiveInfinity), Scaled(pi, -2), 2d);
        WithinBound("atan2(+inf, -inf)", Api.ArcTangent2(double.PositiveInfinity, double.NegativeInfinity), threeQuarters, 2d);
        WithinBound("atan2(-inf, -inf)", Api.ArcTangent2(double.NegativeInfinity, double.NegativeInfinity), Negated(threeQuarters), 2d);
        Exactly(0d, Api.ArcTangent2(7d, double.PositiveInfinity), "atan2(7, +inf)");
        Exactly(-0d, Api.ArcTangent2(-7d, double.PositiveInfinity), "atan2(-7, +inf)");
        WithinBound("atan2(7, -inf)", Api.ArcTangent2(7d, double.NegativeInfinity), pi, 2d);
        WithinBound("atan2(-7, -inf)", Api.ArcTangent2(-7d, double.NegativeInfinity), Negated(pi), 2d);
        WithinBound("atan2(+inf, 7)", Api.ArcTangent2(double.PositiveInfinity, 7d), half, 2d);
        WithinBound("atan2(-inf, -7)", Api.ArcTangent2(double.NegativeInfinity, -7d), Negated(half), 2d);
        foreach (var nan in NaNs)
        {
            CanonicalNaN(Api.ArcTangent2(nan, 1d), "atan2(NaN, 1)");
            CanonicalNaN(Api.ArcTangent2(1d, nan), "atan2(1, NaN)");
            CanonicalNaN(Api.ArcTangent2(nan, nan), "atan2(NaN, NaN)");
            CanonicalNaN(Api.ArcTangent2(nan, 0d), "atan2(NaN, 0)");
            CanonicalNaN(Api.ArcTangent2(double.PositiveInfinity, nan), "atan2(inf, NaN)");
        }
    }

    /// <summary>atan2: the class matrix over four quadrants and all magnitude ratios.</summary>
    [Fact]
    public void ArcTangent2ClassMatrix()
    {
        double[] values = [1d, 2d, 3d, 0.5d, 1e-5, 1e5, 1e-300, 1e300, 0.3333333333333333, 1.0000000000000002, 7.450580596923828e-9, 1e30, 1e-30, 3.5];
        foreach (var y in WithNegatives(values))
        {
            foreach (var x in WithNegatives(values))
                WithinBound(Name("atan2", y, x), Api.ArcTangent2(y, x), HighPrecisionReference.Atan2(y, x), 2d);
        }
    }

    /// <summary>sinh: signed zeros, tiny values and infinities exact, NaN, the overflow threshold, the class matrix.</summary>
    [Fact]
    public void HyperbolicSineClassMatrix()
    {
        Exactly(0d, Api.HyperbolicSine(0d), "sinh(+0)");
        Exactly(-0d, Api.HyperbolicSine(-0d), "sinh(-0)");
        Exactly(double.Epsilon, Api.HyperbolicSine(double.Epsilon), "sinh(min subnormal)");
        Exactly(-1e-300, Api.HyperbolicSine(-1e-300), "sinh(-1e-300)");
        Exactly(double.PositiveInfinity, Api.HyperbolicSine(double.PositiveInfinity), "sinh(+inf)");
        Exactly(double.NegativeInfinity, Api.HyperbolicSine(double.NegativeInfinity), "sinh(-inf)");
        Exactly(double.PositiveInfinity, Api.HyperbolicSine(710.4758600739441), "sinh above the threshold");
        Exactly(double.NegativeInfinity, Api.HyperbolicSine(-711d), "sinh(-711)");
        Exactly(double.PositiveInfinity, Api.HyperbolicSine(double.MaxValue), "sinh(max)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.HyperbolicSine(nan), "sinh(NaN)");
        foreach (var x in HyperbolicMatrix(710.4758600739439))
            WithinBound(Name("sinh", x), Api.HyperbolicSine(x), HighPrecisionReference.Sinh(x), 2d);
    }

    /// <summary>cosh: cosh(+-0) = 1, infinities, NaN, the overflow threshold, the class matrix.</summary>
    [Fact]
    public void HyperbolicCosineClassMatrix()
    {
        Exactly(1d, Api.HyperbolicCosine(0d), "cosh(+0)");
        Exactly(1d, Api.HyperbolicCosine(-0d), "cosh(-0)");
        Exactly(1d, Api.HyperbolicCosine(1e-10), "cosh(1e-10)");
        Exactly(double.PositiveInfinity, Api.HyperbolicCosine(double.PositiveInfinity), "cosh(+inf)");
        Exactly(double.PositiveInfinity, Api.HyperbolicCosine(double.NegativeInfinity), "cosh(-inf)");
        Exactly(double.PositiveInfinity, Api.HyperbolicCosine(710.4758600739441), "cosh above the threshold");
        Exactly(double.PositiveInfinity, Api.HyperbolicCosine(-1000d), "cosh(-1000)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.HyperbolicCosine(nan), "cosh(NaN)");
        foreach (var x in HyperbolicMatrix(710.4758600739439))
            WithinBound(Name("cosh", x), Api.HyperbolicCosine(x), HighPrecisionReference.Cosh(x), 1d);
    }

    /// <summary>tanh: signed zeros and tiny values exact, plus or minus one from 22 and at the infinities, NaN, the class matrix.</summary>
    [Fact]
    public void HyperbolicTangentClassMatrix()
    {
        Exactly(0d, Api.HyperbolicTangent(0d), "tanh(+0)");
        Exactly(-0d, Api.HyperbolicTangent(-0d), "tanh(-0)");
        Exactly(double.Epsilon, Api.HyperbolicTangent(double.Epsilon), "tanh(min subnormal)");
        Exactly(-1e-300, Api.HyperbolicTangent(-1e-300), "tanh(-1e-300)");
        Exactly(1d, Api.HyperbolicTangent(double.PositiveInfinity), "tanh(+inf)");
        Exactly(-1d, Api.HyperbolicTangent(double.NegativeInfinity), "tanh(-inf)");
        Exactly(1d, Api.HyperbolicTangent(22d), "tanh(22)");
        Exactly(-1d, Api.HyperbolicTangent(-100d), "tanh(-100)");
        Exactly(1d, Api.HyperbolicTangent(double.MaxValue), "tanh(max)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.HyperbolicTangent(nan), "tanh(NaN)");
        foreach (var x in HyperbolicMatrix(100d))
            WithinBound(Name("tanh", x), Api.HyperbolicTangent(x), HighPrecisionReference.Tanh(x), 1d);
    }

    private static double[] HyperbolicMatrix(double upper)
    {
        var list = new List<double>
        {
            1e-5, 1e-9, 2.7755575615628914e-17, 1e-17, 0.1, 0.3, 0.34657359027997264, 0.3466, 0.5, 0.5493, 0.6931471805599453, 1d, 1.0000000000000002, 2d, 3d, 5d, 10d,
            21.999999999999996, 22d, 22.000000000000004, 30d, 40d, 50d, 100d, 354.8913, 709.7827128933839, 709.78, 709.7827128933841, 710d, 710.13, 710.1295, 710.14,
            710.4, 710.47, 710.4758600739439, 710.4758600739438, 1.862645149230957e-9, 3.725290298461914e-9, 2.9802322387695312e-8, 5.551115123125783e-17,
        };
        return [.. WithNegatives(list.Where(v => v <= upper))];
    }

    /// <summary>cbrt: signed zeros, infinities, NaN, exact for cubes, the class matrix (subnormals included).</summary>
    [Fact]
    public void CubeRootClassMatrix()
    {
        Exactly(0d, Api.CubeRoot(0d), "cbrt(+0)");
        Exactly(-0d, Api.CubeRoot(-0d), "cbrt(-0)");
        Exactly(double.PositiveInfinity, Api.CubeRoot(double.PositiveInfinity), "cbrt(+inf)");
        Exactly(double.NegativeInfinity, Api.CubeRoot(double.NegativeInfinity), "cbrt(-inf)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.CubeRoot(nan), "cbrt(NaN)");
        for (var k = -340; k <= 340; k++)
        {
            var cube = Pow2(3 * k);
            if (cube is > 0d and < double.PositiveInfinity)
                Exactly(Pow2(k), Api.CubeRoot(cube), $"cbrt(2^{3 * k})");
        }

        foreach (var (root, cube) in new[] { (2d, 8d), (3d, 27d), (10d, 1000d), (0.5, 0.125), (7d, 343d), (1000d, 1e9) })
        {
            Exactly(root, Api.CubeRoot(cube), Name("cbrt", cube));
            Exactly(-root, Api.CubeRoot(-cube), Name("cbrt", -cube));
        }

        var list = new List<double>
        {
            0.1, 0.5, 2d, 3d, 10d, 100d, 1e5, 1e10, 1e100, 1e300, double.MaxValue, 1e-5, 1e-100, 1e-300, 2.2250738585072014e-308, 2.225073858507201e-308,
            Bits(0x000f_ffff_ffff_fffful), double.Epsilon, 1.0000000000000002, 0.9999999999999999, 1.5, 7.999999999999999, 8.000000000000002,
        };
        list.AddRange(PowersOfTwo(-1074, 1023, 5));
        foreach (var x in WithNegatives(list))
            WithinBound(Name("cbrt", x), Api.CubeRoot(x), HighPrecisionReference.Cbrt(x), 1d);
    }

    /// <summary>pow: exponent zero gives 1 for every base, base one for every finite exponent, the small integer exponents exact.</summary>
    [Fact]
    public void PowerOneAndZeroCases()
    {
        foreach (var x in new[] { 0d, -0d, 1d, -1d, 2d, -3.5, double.PositiveInfinity, double.NegativeInfinity, double.NaN, double.MaxValue })
        {
            Exactly(1d, Api.Power(x, 0d), Name("pow", x, 0d));
            Exactly(1d, Api.Power(x, -0d), Name("pow", x, -0d));
        }

        foreach (var y in new[] { 0d, -0d, 1d, -1d, 2d, 0.5, 5.5, 1e300, -1e300 })
            Exactly(1d, Api.Power(1d, y), Name("pow", 1d, y));
        Exactly(2.5, Api.Power(2.5, 1d), "pow(2.5, 1)");
        Exactly(0.4, Api.Power(2.5, -1d), "pow(2.5, -1)");
        Exactly(6.25, Api.Power(2.5, 2d), "pow(2.5, 2)");
        Exactly(Math.Sqrt(2d), Api.Power(2d, 0.5), "pow(2, 0.5)");
    }

    /// <summary>pow: the signs of the zero and infinite results.</summary>
    [Fact]
    public void PowerSignedZeroAndInfinityCases()
    {
        const double Inf = double.PositiveInfinity;
        Exactly(Inf, Api.Power(0d, -3d), "pow(+0, -3)");
        Exactly(Inf, Api.Power(-0d, -2d), "pow(-0, -2)");
        Exactly(double.NegativeInfinity, Api.Power(-0d, -3d), "pow(-0, -3)");
        Exactly(Inf, Api.Power(0d, -0.5), "pow(+0, -0.5)");
        Exactly(Inf, Api.Power(-0d, -0.5), "pow(-0, -0.5)");
        Exactly(0d, Api.Power(0d, 3d), "pow(+0, 3)");
        Exactly(-0d, Api.Power(-0d, 3d), "pow(-0, 3)");
        Exactly(0d, Api.Power(-0d, 2d), "pow(-0, 2)");
        Exactly(0d, Api.Power(0d, 0.5), "pow(+0, 0.5)");
        Exactly(0d, Api.Power(-0d, 0.5), "pow(-0, 0.5)");
        Exactly(Inf, Api.Power(Inf, 2d), "pow(+inf, 2)");
        Exactly(0d, Api.Power(Inf, -2d), "pow(+inf, -2)");
        Exactly(double.NegativeInfinity, Api.Power(-Inf, 3d), "pow(-inf, 3)");
        Exactly(Inf, Api.Power(-Inf, 2d), "pow(-inf, 2)");
        Exactly(-0d, Api.Power(-Inf, -3d), "pow(-inf, -3)");
        Exactly(0d, Api.Power(-Inf, -2d), "pow(-inf, -2)");
        Exactly(Inf, Api.Power(Inf, 0.5), "pow(+inf, 0.5)");
        Exactly(0d, Api.Power(Inf, -0.5), "pow(+inf, -0.5)");
    }

    /// <summary>pow: infinite exponents, overflow and underflow with their signs.</summary>
    [Fact]
    public void PowerInfiniteExponentAndRangeCases()
    {
        const double Inf = double.PositiveInfinity;
        Exactly(0d, Api.Power(0.5, Inf), "pow(0.5, +inf)");
        Exactly(Inf, Api.Power(0.5, -Inf), "pow(0.5, -inf)");
        Exactly(Inf, Api.Power(2d, Inf), "pow(2, +inf)");
        Exactly(0d, Api.Power(2d, -Inf), "pow(2, -inf)");
        Exactly(0d, Api.Power(-0.5, Inf), "pow(-0.5, +inf)");
        Exactly(Inf, Api.Power(-2d, Inf), "pow(-2, +inf)");
        Exactly(Inf, Api.Power(10d, 400d), "pow(10, 400)");
        Exactly(0d, Api.Power(10d, -400d), "pow(10, -400)");
        Exactly(double.NegativeInfinity, Api.Power(-10d, 401d), "pow(-10, 401)");
        Exactly(-0d, Api.Power(-10d, -401d), "pow(-10, -401)");
        Exactly(Inf, Api.Power(1.0000001, 1e300), "pow(1.0000001, 1e300)");
        Exactly(0d, Api.Power(0.9999999, 1e300), "pow(0.9999999, 1e300)");
    }

    /// <summary>pow: NaN results are canonical (a negative base with a non-integer exponent, NaN operands, one to an infinite or NaN power), then the class matrix.</summary>
    [Fact]
    public void PowerNaNCasesAndClassMatrix()
    {
        CanonicalNaN(Api.Power(-8d, 1d / 3d), "pow(-8, 1/3)");
        CanonicalNaN(Api.Power(-2d, 0.5), "pow(-2, 0.5)");
        CanonicalNaN(Api.Power(-1d, double.PositiveInfinity), "pow(-1, +inf)");
        CanonicalNaN(Api.Power(1d, double.PositiveInfinity), "pow(1, +inf)");
        CanonicalNaN(Api.Power(1d, double.NaN), "pow(1, NaN)");
        CanonicalNaN(Api.Power(double.NaN, 1d), "pow(NaN, 1)");
        CanonicalNaN(Api.Power(2d, double.NaN), "pow(2, NaN)");
        foreach (var nan in NaNs)
        {
            CanonicalNaN(Api.Power(nan, 3d), "pow(NaN, 3)");
            CanonicalNaN(Api.Power(3d, nan), "pow(3, NaN)");
        }

        foreach (var (x, y) in PowerMatrix())
            WithinBound(Name("pow", x, y), Api.Power(x, y), HighPrecisionReference.Pow(x, y), 2d);
    }

    private static (double X, double Y)[] PowerMatrix()
    {
        var list = new List<(double, double)>();
        double[] bases = [0.5, 0.9999999999999999, 1.0000000000000002, 1.5, 2d, 3d, 10d, 0.1, 1e-300, 1e300, 5e-324, 2.2250738585072014e-308, 1.7976931348623157e308, 0.99999990930802907, 1.00000009];
        double[] exponents = [0.5, -0.5, 1.5, 2.5, 3d, -3d, 7d, 10.25, 100d, -100.5, 300d, -300d, 1024d, 1e3, 4294967296.5, 2147483648.5, -2147483649d, 1e10, -1e10, 0.3333333333333333];
        foreach (var x in bases)
        {
            foreach (var y in exponents)
                list.Add((x, y));
        }

        for (var k = -1074; k <= 1023; k += 37)
        {
            list.Add((Pow2(k), 0.7));
            list.Add((Pow2(k), -1.3));
        }

        for (var k = 1; k <= 22; k++)
        {
            list.Add((10d, k));
            list.Add((10d, -k));
            list.Add((2d, k * 3));
            list.Add((-2d, k));
            list.Add((-10d, k));
            list.Add((-0.5, k));
        }

        list.Add((-3d, 7d));
        list.Add((-3d, -7d));
        list.Add((-1.5, 4d));
        list.Add((-1e-5, 11d));
        list.Add((-1d, 2147483649d));
        list.Add((-1d, 9007199254740991d));
        list.Add((-1d, 1e300));
        return [.. list];
    }

    /// <summary>erf: signed zeros, tiny and subnormal arguments, plus or minus one from 6 and at the infinities, NaN, the class matrix.</summary>
    [Fact]
    public void ErrorFunctionClassMatrix()
    {
        Exactly(0d, Api.ErrorFunction(0d), "erf(+0)");
        Exactly(-0d, Api.ErrorFunction(-0d), "erf(-0)");
        Exactly(1d, Api.ErrorFunction(double.PositiveInfinity), "erf(+inf)");
        Exactly(-1d, Api.ErrorFunction(double.NegativeInfinity), "erf(-inf)");
        Exactly(1d, Api.ErrorFunction(6d), "erf(6)");
        Exactly(-1d, Api.ErrorFunction(-30d), "erf(-30)");
        Exactly(1d, Api.ErrorFunction(double.MaxValue), "erf(max)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.ErrorFunction(nan), "erf(NaN)");
        var list = new List<double>
        {
            double.Epsilon, 1e-300, 1e-100, 1e-20, 1e-9, 3.725290298461914e-9, 0.1, 0.3, 0.5, 0.84375, 0.8437500000000001, 0.8437499999999999, 1d, 1.0000000000000002,
            1.25, 1.2500000000000002, 1.2499999999999998, 1.5, 2d, 2.857142857142857, 2.8571428571428577, 3d, 4d, 5d, 5.999999999999999, 2.2250738585072014e-308,
            2.225073858507201e-308, 1.1125369292536007e-308, 0.1234, 0.7, 0.9, 1.1, 1.9,
        };
        foreach (var x in WithNegatives(list))
            WithinBound(Name("erf", x), Api.ErrorFunction(x), HighPrecisionReference.Erf(x), 2d);
    }

    /// <summary>lgamma: +infinity at the zeros, the negative integers and the infinities, exact zeros at 1 and 2, NaN, the class matrix outside the exception interval.</summary>
    [Fact]
    public void LogGammaClassMatrix()
    {
        Exactly(double.PositiveInfinity, Api.LogGamma(0d), "lgamma(+0)");
        Exactly(double.PositiveInfinity, Api.LogGamma(-0d), "lgamma(-0)");
        foreach (var n in new[] { -1d, -2d, -3d, -100d, -1e15, -4503599627370496d, -9007199254740992d, -1e300, double.MinValue })
            Exactly(double.PositiveInfinity, Api.LogGamma(n), Name("lgamma", n));
        Exactly(double.PositiveInfinity, Api.LogGamma(double.PositiveInfinity), "lgamma(+inf)");
        Exactly(double.PositiveInfinity, Api.LogGamma(double.NegativeInfinity), "lgamma(-inf)");
        Exactly(0d, Api.LogGamma(1d), "lgamma(1)");
        Exactly(0d, Api.LogGamma(2d), "lgamma(2)");
        Exactly(double.PositiveInfinity, Api.LogGamma(double.MaxValue), "lgamma(max)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.LogGamma(nan), "lgamma(NaN)");
        var list = new List<double>
        {
            double.Epsilon, 1e-300, 1e-100, 1e-20, 5.551115123125783e-17, 8.470329472543003e-22, 1e-5, 0.1, 0.5, 0.7, 0.8, 0.9, 0.9000000000000001, 0.95, 0.9999999999999999,
            1.0000000000000002, 1.1, 1.2, 1.2316, 1.4616321449683622, 1.4616321449683623, 1.4616321449683625, 1.5, 1.7, 1.7316, 1.9, 1.9999999999999998, 2.0000000000000004,
            2.5, 3d, 3.5, 5.5, 7d, 7.999999999999999, 8d, 8.000000000000002, 10d, 20d, 100d, 171.5, 1e5, 1e10, 1e15, 2.8823037615171174e17, 2.8823037615171176e17, 1e20, 1e100, 1e300,
            -0.1, -0.25, -0.5, -0.75, -1.5, -1.0000000000000002, -0.9999999999999999, -1.9999999999999998, -2.0000000000000004, -2.1, -2.2636, -23.00011, -23.5, -24.1, -25.5, -30.5, -50.25,
            -100.5, -1000.5, -1e5 - 0.5, -4503599627370495.5, -23.0001000000000001, -1e-5, -1e-20, -5e-324,
        };
        foreach (ref readonly var x in CollectionsMarshal.AsSpan(list))
        {
            if (x is >= LogGammaExceptionLow and <= LogGammaExceptionHigh)
                continue;
            WithinBound(Name("lgamma", x), Api.LogGamma(x), HighPrecisionReference.LogGamma(x), 4d);
        }
    }

    // ---- samplers: each draws one argument (or two) from a mix of classes ----

    private static double Uniform(Random random, double low, double high) => low + ((high - low) * random.NextDouble());

    private static double LogUniform(Random random, double low, double high) => Math.Exp(Uniform(random, Math.Log(low), Math.Log(high)));

    private static double Signed(Random random, double value) => random.Next(2) == 0 ? value : -value;

    private static double NearMultiple(Random random, double step, double limit)
    {
        var k = Math.Floor(LogUniform(random, 1d, 1e15));
        var x = k * step;
        for (var i = random.Next(5); i > 0; i--)
            x = random.Next(2) == 0 ? Math.BitIncrement(x) : Math.BitDecrement(x);
        return x > limit ? limit : x;
    }

    private static (double X, double Y) SampleTrigonometric(Random random)
    {
        var limit = Math.Min(Api.TrigonometricLimit, Pow2(100));
        var x = random.Next(8) switch
        {
            0 => Uniform(random, -10d, 10d),
            1 => Uniform(random, -1e6, 1e6),
            2 => Signed(random, LogUniform(random, 1e-30, 1e-1)),
            3 => Signed(random, LogUniform(random, 1d, Math.Min(limit, 9007199254740992d))),
            4 => Signed(random, NearMultiple(random, Math.PI / 2d, limit)),
            5 => Signed(random, LogUniform(random, 1e-300, 1e-30)),
            6 => Uniform(random, -1d, 1d),
            _ => Signed(random, Uniform(random, 8e5, 8.4e5)),
        };
        return (Math.Clamp(x, -limit, limit), 0d);
    }

    private static (double X, double Y) SampleArc(Random random) => (random.Next(3) switch
    {
        0 => Signed(random, LogUniform(random, 1e-300, 1d)),
        1 => Uniform(random, -1d, 1d),
        _ => Signed(random, 1d - LogUniform(random, 1e-16, 0.5)),
    }, 0d);

    private static (double X, double Y) SampleAtan(Random random) => (random.Next(2) == 0 ? Signed(random, LogUniform(random, 1e-300, 1e300)) : Uniform(random, -3d, 3d), 0d);

    private static (double X, double Y) SampleHyperbolic(Random random) =>
        (random.Next(3) == 0 ? Signed(random, LogUniform(random, 1e-300, 1d)) : Uniform(random, -710.4758, 710.4758), 0d);

    private static (double X, double Y) SampleTanh(Random random) =>
        (random.Next(3) == 0 ? Signed(random, LogUniform(random, 1e-300, 1d)) : Uniform(random, -25d, 25d), 0d);

    private static (double X, double Y) SampleCubeRoot(Random random) =>
        (random.Next(2) == 0 ? Signed(random, LogUniform(random, 1e-320, 1e300)) : Signed(random, Uniform(random, 0d, 100d)), 0d);

    private static (double X, double Y) SampleErf(Random random) =>
        (random.Next(3) == 0 ? Signed(random, LogUniform(random, 1e-300, 1d)) : Uniform(random, -6.5, 6.5), 0d);

    private static (double X, double Y) SampleLogGamma(Random random)
    {
        while (true)
        {
            var x = random.Next(6) switch
            {
                0 => Uniform(random, -2.2637, 0d),
                1 => Uniform(random, -300d, LogGammaExceptionLow),
                2 => -LogUniform(random, 1e-300, 2.2),
                3 => Uniform(random, 0d, 50d),
                4 => LogUniform(random, 1e-300, 1e300),
                _ => Uniform(random, 0d, 10d),
            };
            if (x != 0d && !(x is >= LogGammaExceptionLow and <= LogGammaExceptionHigh) && !(x < 0d && x == Math.Floor(x)))
                return (x, 0d);
        }
    }

    private static (double X, double Y) SampleArcTangent2(Random random) => random.Next(2) == 0
        ? (Signed(random, LogUniform(random, 1e-300, 1e300)), Signed(random, LogUniform(random, 1e-300, 1e300)))
        : (Uniform(random, -5d, 5d), Uniform(random, -5d, 5d));

    private static (double X, double Y) SamplePower(Random random) => random.Next(5) switch
    {
        0 => (LogUniform(random, 1e-3, 1e3), Uniform(random, -50d, 50d)),
        1 => (1d + Signed(random, LogUniform(random, 1e-16, 1e-3)), Signed(random, LogUniform(random, 1d, 1e15))),
        2 => (-LogUniform(random, 1e-2, 1e2), Math.Floor(Uniform(random, -60d, 60d))),
        3 => (LogUniform(random, 1e-300, 1e300), Uniform(random, -2d, 2d)),
        _ => (LogUniform(random, 1e-5, 1e5), Uniform(random, -300d, 300d)),
    };

    // ---- the sweep ----

    private sealed record Sweep(
        string Name, double Bound, Func<double, double, double> Function, Func<double, double, HighPrecisionValue> Reference, Func<Random, (double X, double Y)> Sample, int Seed);

    private static readonly Sweep[] Sweeps =
    [
        new("sin", 2d, (x, _) => Api.Sine(x), (x, _) => HighPrecisionReference.Sin(x), SampleTrigonometric, 21),
        new("cos", 2d, (x, _) => Api.Cosine(x), (x, _) => HighPrecisionReference.Cos(x), SampleTrigonometric, 22),
        new("tan", 2d, (x, _) => Api.Tangent(x), (x, _) => HighPrecisionReference.Tan(x), SampleTrigonometric, 23),
        new("asin", 2d, (x, _) => Api.ArcSine(x), (x, _) => HighPrecisionReference.Asin(x), SampleArc, 24),
        new("acos", 2d, (x, _) => Api.ArcCosine(x), (x, _) => HighPrecisionReference.Acos(x), SampleArc, 25),
        new("atan", 2d, (x, _) => Api.ArcTangent(x), (x, _) => HighPrecisionReference.Atan(x), SampleAtan, 26),
        new("atan2", 2d, Api.ArcTangent2, HighPrecisionReference.Atan2, SampleArcTangent2, 27),
        new("sinh", 2d, (x, _) => Api.HyperbolicSine(x), (x, _) => HighPrecisionReference.Sinh(x), SampleHyperbolic, 28),
        new("cosh", 1d, (x, _) => Api.HyperbolicCosine(x), (x, _) => HighPrecisionReference.Cosh(x), SampleHyperbolic, 29),
        new("tanh", 1d, (x, _) => Api.HyperbolicTangent(x), (x, _) => HighPrecisionReference.Tanh(x), SampleTanh, 30),
        new("cbrt", 1d, (x, _) => Api.CubeRoot(x), (x, _) => HighPrecisionReference.Cbrt(x), SampleCubeRoot, 31),
        new("pow", 2d, Api.Power, HighPrecisionReference.Pow, SamplePower, 32),
        new("erf", 2d, (x, _) => Api.ErrorFunction(x), (x, _) => HighPrecisionReference.Erf(x), SampleErf, 33),
        new("lgamma", 4d, (x, _) => Api.LogGamma(x), (x, _) => HighPrecisionReference.LogGamma(x), SampleLogGamma, 34),
    ];

    private static Sweep Find(string name) => Sweeps.Single(sweep => string.Equals(sweep.Name, name, StringComparison.Ordinal));

    private static void UpdateGlobalMax(ref long globalMaxBits, double candidate)
    {
        var candidateBits = BitConverter.DoubleToInt64Bits(candidate);
        while (true)
        {
            var observedBits = Volatile.Read(ref globalMaxBits);
            if (candidate <= BitConverter.Int64BitsToDouble(observedBits))
                return;
            if (Interlocked.CompareExchange(ref globalMaxBits, candidateBits, observedBits) == observedBits)
                return;
        }
    }

    private static (double Max, double WorstX, double WorstY) Run(Sweep sweep, int points)
    {
        var chunks = (points + ChunkSize - 1) / ChunkSize;
        var maxima = new double[chunks];
        var worstX = new double[chunks];
        var worstY = new double[chunks];
        var globalMaxBits = BitConverter.DoubleToInt64Bits(-1d);
        var degree = Math.Max(1, Environment.ProcessorCount);
        _ = Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = degree }, chunk =>
        {
            var random = new Random(unchecked((sweep.Seed * 1_000_003) + chunk));
            var count = Math.Min(ChunkSize, points - (chunk * ChunkSize));
            var max = -1d;
            var atX = 0d;
            var atY = 0d;
            for (var i = 0; i < count; i++)
            {
                var (x, y) = sweep.Sample(random);
                var actual = sweep.Function(x, y);
                var threshold = Math.Max(max, BitConverter.Int64BitsToDouble(Volatile.Read(ref globalMaxBits)));
                if (ExtraDoubleDoubleFilter.TryFastErrorInUlps(sweep.Name, x, y, actual, out var fastError) &&
                    fastError < sweep.Bound - 1e-4 &&
                    fastError < threshold - 1e-4)
                {
                    continue;
                }

                var error = UlpMeasure.ErrorInUlps(actual, sweep.Reference(x, y));
                if (error > max)
                {
                    max = error;
                    atX = x;
                    atY = y;
                    UpdateGlobalMax(ref globalMaxBits, error);
                }
            }

            maxima[chunk] = max;
            worstX[chunk] = atX;
            worstY[chunk] = atY;
        });

        var best = 0;
        for (var chunk = 1; chunk < chunks; chunk++)
        {
            if (maxima[chunk] > maxima[best])
                best = chunk;
        }

        return (maxima[best], worstX[best], worstY[best]);
    }

    private void Prove(string name, int points)
    {
        var sweep = Find(name);
        var (max, worstX, worstY) = Run(sweep, points);
        output.WriteLine(string.Create(CultureInfo.InvariantCulture,
            $"| {name,-6} | bound {sweep.Bound:F1} ulp (CUDA Math API, double) | max {max:F4} ulp | worst 0x{ToBits(worstX):x16} ({worstX:R}) y 0x{ToBits(worstY):x16} | {points} points |"));
        Assert.True(max <= sweep.Bound, string.Create(CultureInfo.InvariantCulture, $"{name}: max {max:F4} ulp at 0x{ToBits(worstX):x16}, 0x{ToBits(worstY):x16} exceeds {sweep.Bound:F1}"));
    }

    /// <summary>sin within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void SineWithinTwoUlp() => Prove("sin", NormalPoints);

    /// <summary>cos within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void CosineWithinTwoUlp() => Prove("cos", NormalPoints);

    /// <summary>tan within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void TangentWithinTwoUlp() => Prove("tan", NormalPoints);

    /// <summary>asin within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void ArcSineWithinTwoUlp() => Prove("asin", NormalPoints);

    /// <summary>acos within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void ArcCosineWithinTwoUlp() => Prove("acos", NormalPoints);

    /// <summary>atan within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void ArcTangentWithinTwoUlp() => Prove("atan", NormalPoints);

    /// <summary>atan2 within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void ArcTangent2WithinTwoUlp() => Prove("atan2", NormalPoints);

    /// <summary>sinh within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void HyperbolicSineWithinTwoUlp() => Prove("sinh", NormalPoints);

    /// <summary>cosh within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void HyperbolicCosineWithinOneUlp() => Prove("cosh", NormalPoints);

    /// <summary>tanh within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void HyperbolicTangentWithinOneUlp() => Prove("tanh", NormalPoints);

    /// <summary>cbrt within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void CubeRootWithinOneUlp() => Prove("cbrt", NormalPoints);

    /// <summary>pow within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void PowerWithinTwoUlp() => Prove("pow", NormalPoints);

    /// <summary>erf within 2 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void ErrorFunctionWithinTwoUlp() => Prove("erf", NormalPoints);

    /// <summary>lgamma within 4 ulp outside [-23.0001, -2.2637] over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void LogGammaWithinFourUlp() => Prove("lgamma", NormalPoints);

    /// <summary>The proof table row for each function over 2,000,000 points (the output lines are the table).</summary>
    [Theory]
    [Trait("Category", "Exhaustive")]
    [InlineData("sin")]
    [InlineData("cos")]
    [InlineData("tan")]
    [InlineData("asin")]
    [InlineData("acos")]
    [InlineData("atan")]
    [InlineData("atan2")]
    [InlineData("sinh")]
    [InlineData("cosh")]
    [InlineData("tanh")]
    [InlineData("cbrt")]
    [InlineData("pow")]
    [InlineData("erf")]
    [InlineData("lgamma")]
    public void WithinTheCitedBoundOverTwoMillionPoints(string name) => Prove(name, ExhaustivePoints);

    // Supplemental 106-bit double-double filter covering all fast domains of erf (tiny scaling, 10-term Maclaurin,
    // and division-free 18-term Taylor grid on [1/32, 6.5]) and lgamma (tiny series, Stirling, and reduced-angle Euler
    // reflection), plus pow overflow/underflow verification. Any point near a pole, zero, cancellation, or bound falls
    // through to the 384-bit HighPrecisionReference.
    private static class ExtraDoubleDoubleFilter
    {
        private const int ErfGridSteps = 16;
        private const int ErfGridMax = 104;
        private const int ErfTaylorTerms = 18;

        [StructLayout(LayoutKind.Auto)]
        private readonly struct DD(double hi, double lo)
        {
            public readonly double Hi = hi;
            public readonly double Lo = lo;

            public static readonly DD Zero = new(0.0, 0.0);
            public static readonly DD One = new(1.0, 0.0);

            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            public static DD FromDouble(double x) => new(x, 0.0);

            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            public static DD QuickTwoSum(double a, double b)
            {
                var s = a + b;
                return new DD(s, b - (s - a));
            }

            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            public static DD TwoSum(double a, double b)
            {
                var s = a + b;
                var v = s - a;
                return new DD(s, (a - (s - v)) + (b - v));
            }

            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            public static DD TwoProd(double a, double b)
            {
                var p = a * b;
                return new DD(p, Math.FusedMultiplyAdd(a, b, -p));
            }

            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            public static DD operator -(DD a) => new(-a.Hi, -a.Lo);

            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            public static DD operator +(DD a, DD b)
            {
                var s = TwoSum(a.Hi, b.Hi);
                var t = TwoSum(a.Lo, b.Lo);
                var v = QuickTwoSum(s.Hi, s.Lo + t.Hi);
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
                return QuickTwoSum(p.Hi, Math.FusedMultiplyAdd(a.Hi, b.Lo, Math.FusedMultiplyAdd(a.Lo, b.Hi, p.Lo)));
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
                return QuickTwoSum(q1, q2) + q3;
            }

            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            public static DD operator /(DD a, double b)
            {
                var q1 = a.Hi / b;
                var p = TwoProd(q1, b);
                var s = TwoSum(a.Hi, -p.Hi);
                return QuickTwoSum(q1, (s.Hi + (s.Lo + a.Lo - p.Lo)) / b);
            }

            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            public static DD Sqrt(DD a)
            {
                var x = Math.Sqrt(a.Hi);
                var diff = a - TwoProd(x, x);
                return QuickTwoSum(x, diff.Hi / (2.0 * x));
            }

            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            public static DD ScaleB(DD a, int n) => new(Math.ScaleB(a.Hi, n), Math.ScaleB(a.Lo, n));
        }

        private static DD FromHighPrecision(HighPrecisionValue value)
        {
            var hi = value.Approximate();
            var lo = value.Subtract(HighPrecisionValue.FromDouble(hi)).Approximate();
            return DD.QuickTwoSum(hi, lo);
        }

        private static (double H0, double H1, double H2, double H3) BuildHalfPiQuad()
        {
            var rem = HighPrecisionReference.HalfPiValue;
            var h0 = rem.Approximate();
            rem = rem.Subtract(HighPrecisionValue.FromDouble(h0));
            var h1 = rem.Approximate();
            rem = rem.Subtract(HighPrecisionValue.FromDouble(h1));
            var h2 = rem.Approximate();
            rem = rem.Subtract(HighPrecisionValue.FromDouble(h2));
            var h3 = rem.Approximate();
            return (h0, h1, h2, h3);
        }

        private static readonly DD Pi = FromHighPrecision(HighPrecisionReference.PiValue);
        private static readonly DD HalfPi = FromHighPrecision(HighPrecisionReference.HalfPiValue);
        private static readonly DD PiOver32 = DD.ScaleB(Pi, -5);
        private static readonly (double H0, double H1, double H2, double H3) HalfPiQuad = BuildHalfPiQuad();
        private static readonly DD Ln2 = FromHighPrecision(HighPrecisionReference.Ln(2.0));
        private static readonly DD TwoOverSqrtPi = DD.FromDouble(2.0) / DD.Sqrt(Pi);
        private static readonly DD EulerGamma = new(0.5772156649015329, -4.942915152430645e-18);
        private static readonly DD[] ExpTable = BuildExpTable();
        private static readonly DD[] LogTable = BuildLogTable();
        private static readonly DD[] AtanTable = BuildAtanTable();
        private static readonly DD[] InvFact = BuildInvFactTable();
        private static readonly DD[] InvOdd = BuildInvOdd();
        private static readonly DD[] InvCosFact = BuildInvFact(sine: false);
        private static readonly DD[] InvSinFact = BuildInvFact(sine: true);
        private static readonly (DD Sin, DD Cos)[] SinCosPi32 = BuildSinCosPi32();
        private static readonly DD[] StirlingCoeffs = BuildStirlingCoeffs();
        private static readonly DD[] ErfMaclaurinCoeffs = BuildErfMaclaurinCoeffs();
        private static readonly DD[] ErfGridValues = BuildErfGridValues();
        private static readonly DD[] ErfTaylorCoeffs = BuildErfTaylorCoeffs();
        private static readonly DD LogPi = LogPositive(Pi);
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
            var table = new DD[129];
            for (var m = 0; m <= 128; m++)
                table[m] = FromHighPrecision(HighPrecisionReference.Ln(1.0 + (m / 128.0)));
            return table;
        }

        private static DD[] BuildAtanTable()
        {
            var table = new DD[65];
            for (var m = 0; m <= 64; m++)
                table[m] = FromHighPrecision(HighPrecisionReference.Atan(m / 64.0));
            return table;
        }

        private static DD[] BuildInvFactTable()
        {
            var table = new DD[15];
            table[0] = DD.One;
            for (var k = 1; k < table.Length; k++)
                table[k] = table[k - 1] / k;
            return table;
        }

        private static DD[] BuildInvOdd()
        {
            var table = new DD[8];
            for (var k = 0; k < table.Length; k++)
                table[k] = DD.One / ((2 * k) + 1);
            return table;
        }

        private static DD[] BuildInvFact(bool sine)
        {
            var table = new DD[7];
            var fact = DD.One;
            for (var k = 0; k < table.Length; k++)
            {
                fact *= (2 * k) + 1;
                fact *= (2 * k) + 2;
                table[k] = sine ? DD.One / (fact * ((2 * k) + 3)) : DD.One / fact;
            }

            return table;
        }

        private static (DD Sin, DD Cos)[] BuildSinCosPi32()
        {
            var table = new (DD Sin, DD Cos)[17];
            table[0] = (DD.Zero, DD.One);
            table[16] = (DD.One, DD.Zero);
            var s = DD.One;
            var c = DD.Zero;
            for (var step = 0; step < 4; step++)
            {
                c = DD.Sqrt(DD.ScaleB(DD.One + c, -1));
                s /= DD.ScaleB(c, 1);
            }

            table[1] = (s, c);
            for (var k = 2; k < 16; k++)
            {
                var prev = table[k - 1];
                table[k] = ((prev.Sin * c) + (prev.Cos * s), (prev.Cos * c) - (prev.Sin * s));
            }

            return table;
        }

        private static DD[] BuildStirlingCoeffs()
        {
            (double Num, double Den)[] b2k =
            [
                (1.0, 6.0), (-1.0, 30.0), (1.0, 42.0), (-1.0, 30.0), (5.0, 66.0),
                (-691.0, 2730.0), (7.0, 6.0), (-3617.0, 510.0), (43867.0, 798.0), (-174611.0, 330.0),
                (854513.0, 138.0), (-236364091.0, 2730.0), (8553103.0, 6.0),
            ];
            var coeffs = new DD[b2k.Length + 1];
            for (var k = 1; k <= b2k.Length; k++)
                coeffs[k] = DD.FromDouble(b2k[k - 1].Num) / (DD.FromDouble(b2k[k - 1].Den) * ((2 * k) * ((2 * k) - 1)));
            return coeffs;
        }

        private static DD[] BuildErfMaclaurinCoeffs()
        {
            var coeffs = new DD[10];
            var t = DD.One;
            coeffs[0] = DD.One;
            for (var k = 1; k < coeffs.Length; k++)
            {
                t /= -k;
                coeffs[k] = t / ((2 * k) + 1);
            }

            return coeffs;
        }

        private static DD[] BuildErfGridValues()
        {
            var values = new DD[ErfGridMax + 1];
            for (var m = 1; m <= ErfGridMax; m++)
                values[m] = FromHighPrecision(HighPrecisionReference.Erf(m / (double)ErfGridSteps));
            return values;
        }

        private static DD[] BuildErfTaylorCoeffs()
        {
            var coeffs = new DD[(ErfGridMax + 1) * ErfTaylorTerms];
            var a = new DD[ErfTaylorTerms];
            for (var m = 1; m <= ErfGridMax; m++)
            {
                var x0 = m / (double)ErfGridSteps;
                var g0 = TwoOverSqrtPi * FromHighPrecision(HighPrecisionReference.Exp(-x0 * x0));
                var negTwoX0 = -2.0 * x0;
                a[0] = DD.One;
                a[1] = DD.FromDouble(negTwoX0);
                for (var k = 2; k < ErfTaylorTerms; k++)
                    a[k] = ((a[k - 1] * negTwoX0) - DD.ScaleB(a[k - 2], 1)) / k;
                var row = m * ErfTaylorTerms;
                for (var k = 0; k < ErfTaylorTerms; k++)
                    coeffs[row + k] = (g0 * a[k]) / (k + 1);
            }

            return coeffs;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD LogPositive(DD x)
        {
            var e = Math.ILogB(x.Hi);
            var f = DD.ScaleB(x, -e);
            var m = Math.Clamp((int)Math.Round((f.Hi - 1.0) * 128.0, MidpointRounding.ToEven), 0, 128);
            var cm = 1.0 + (m / 128.0);
            var z = (f - cm) / (f + cm);
            var z2 = z * z;
            var acc = InvOdd[^1];
            for (var k = InvOdd.Length - 2; k >= 0; k--)
                acc = (acc * z2) + InvOdd[k];
            var ln = DD.ScaleB(z * acc, 1) + LogTable[m];
            return e == 0 ? ln : ln + (Ln2 * e);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD SinReduced(DD r)
        {
            var r2 = r * r;
            var acc = InvSinFact[^1];
            for (var k = InvSinFact.Length - 2; k >= 0; k--)
                acc = InvSinFact[k] - (acc * r2);
            return r * (DD.One - (r2 * acc));
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD CosReduced(DD r)
        {
            var r2 = r * r;
            var acc = InvCosFact[^1];
            for (var k = InvCosFact.Length - 2; k >= 0; k--)
                acc = InvCosFact[k] - (acc * r2);
            return DD.One - (r2 * acc);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD SinPiHalf(double af)
        {
            if (af <= 0.015625)
                return SinReduced(Pi * af);
            var k = Math.Clamp((int)Math.Round(af * 32.0, MidpointRounding.ToEven), 1, 16);
            var r = Pi * (af - (k / 32.0));
            var s = SinReduced(r);
            var c = CosReduced(r);
            var entry = SinCosPi32[k];
            return (entry.Sin * c) + (entry.Cos * s);
        }

        private static DD LogGammaPositive(DD z, out double cancelScale)
        {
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
            var series = StirlingCoeffs[^1];
            for (var k = StirlingCoeffs.Length - 2; k >= 1; k--)
                series = (series * invZ2) + StirlingCoeffs[k];
            series *= invZ;

            var main = ((z - 0.5) * LogPositive(z)) - z + HalfLogTwoPi + series;
            var shiftLn = shift > 0 ? LogPositive(prod) : DD.Zero;
            cancelScale = Math.Abs(main.Hi) + Math.Abs(shiftLn.Hi) + 1.0;
            return main - shiftLn;
        }

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        private static DD EvalErfFast(double x)
        {
            var ax = Math.Abs(x);
            if (ax >= 6.5)
                return x < 0.0 ? -DD.One : DD.One;

            if (ax < 0.03125)
            {
                var t = DD.FromDouble(ax);
                var t2 = t * t;
                var mac = ErfMaclaurinCoeffs[^1];
                for (var k = ErfMaclaurinCoeffs.Length - 2; k >= 0; k--)
                    mac = (mac * t2) + ErfMaclaurinCoeffs[k];
                var smallErf = (t * TwoOverSqrtPi) * mac;
                return x < 0.0 ? -smallErf : smallErf;
            }

            var m = Math.Clamp((int)Math.Round(ax * ErfGridSteps, MidpointRounding.ToEven), 1, ErfGridMax);
            var h = ax - (m / (double)ErfGridSteps);
            var row = m * ErfTaylorTerms;
            var acc = ErfTaylorCoeffs[row + ErfTaylorTerms - 1];
            for (var k = ErfTaylorTerms - 2; k >= 0; k--)
                acc = (acc * h) + ErfTaylorCoeffs[row + k];
            var erf = ErfGridValues[m] + (acc * h);
            return x < 0.0 ? -erf : erf;
        }

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        private static bool TryEvalLogGammaExtra(double x, out DD result)
        {
            result = DD.Zero;
            if (x is > 0.0 and <= 1e-16)
            {
                result = -LogPositive(DD.FromDouble(x)) - (EulerGamma * x);
                return true;
            }

            if (x is > 1e-16 and <= 1e15)
            {
                if (Math.Abs(x - 1.0) < 1e-4 || Math.Abs(x - 2.0) < 1e-4)
                    return false;
                var st = LogGammaPositive(DD.FromDouble(x), out var scale);
                if (Math.Abs(st.Hi) < 1e-6 || Math.Abs(st.Hi) < 1e-6 * scale)
                    return false;
                result = st;
                return true;
            }

            if (x is > 1e15 and <= 1e300)
            {
                var z = DD.FromDouble(x);
                var st = ((z - 0.5) * LogPositive(z)) - z + HalfLogTwoPi;
                if (x <= 1e20)
                    st += StirlingCoeffs[1] / z;
                if (Math.Abs(st.Hi) < 1e-4)
                    return false;
                result = st;
                return true;
            }

            if (x is < 0.0 and >= -1e-16)
            {
                result = -LogPositive(DD.FromDouble(-x)) - (EulerGamma * x);
                return true;
            }

            if (x is < -1e-16 and >= -300.0 && !(x is >= LogGammaExceptionLow and <= LogGammaExceptionHigh))
            {
                var nearest = Math.Round(x, MidpointRounding.ToEven);
                var af = Math.Abs(x - nearest);
                if (af < 1e-8)
                    return false;
                var reflected = LogPi - LogPositive(SinPiHalf(af));
                var pos = LogGammaPositive(DD.One - DD.FromDouble(x), out _);
                var st = reflected - pos;
                if (Math.Abs(st.Hi) < 1e-4 || Math.Abs(st.Hi) < 1e-4 * (Math.Abs(reflected.Hi) + Math.Abs(pos.Hi) + 1.0))
                    return false;
                result = st;
                return true;
            }

            return false;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD ExpSmall(DD x)
        {
            var m = Math.Clamp((int)Math.Round(x.Hi * 64.0, MidpointRounding.ToEven) + 32, 0, 64);
            var s = x - ((m - 32) / 64.0);
            var acc = InvFact[14];
            for (var k = 13; k >= 0; k--)
                acc = (acc * s) + InvFact[k];
            return acc * ExpTable[m];
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD ExpScaled(DD x, out int scale)
        {
            var n = (int)Math.Round(x.Hi * 1.4426950408889634, MidpointRounding.ToEven);
            scale = n;
            return ExpSmall(x - (Ln2 * n));
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD ExpM1Small(double x)
        {
            var xd = DD.FromDouble(x);
            if (Math.Abs(x) <= 0.0009765625)
            {
                var acc = InvFact[11];
                for (var k = 10; k >= 1; k--)
                    acc = (acc * xd) + InvFact[k];
                return xd * acc;
            }

            return ExpSmall(xd) - 1.0;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD Log1pSmall(double u)
        {
            var ud = DD.FromDouble(u);
            var z = ud / (ud + 2.0);
            var z2 = z * z;
            var acc = InvOdd[7];
            for (var k = 6; k >= 0; k--)
                acc = (acc * z2) + InvOdd[k];
            return DD.ScaleB(z * acc, 1);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD LogPositiveDouble(double x)
        {
            if (x is >= 0.99 and <= 1.01)
                return Log1pSmall(x - 1.0);
            var e = Math.ILogB(x);
            var f = Math.ScaleB(x, -e);
            var m = Math.Clamp((int)Math.Round((f - 1.0) * 128.0, MidpointRounding.ToEven), 0, 128);
            var cm = 1.0 + (m / 128.0);
            var fd = DD.FromDouble(f);
            var z = (fd - cm) / (fd + cm);
            var z2 = z * z;
            var acc = InvOdd[6];
            for (var k = 5; k >= 0; k--)
                acc = (acc * z2) + InvOdd[k];
            var ln = DD.ScaleB(z * acc, 1) + LogTable[m];
            return e == 0 ? ln : ln + (Ln2 * e);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD AtanUnit(DD z)
        {
            var m = Math.Clamp((int)Math.Round(z.Hi * 64.0, MidpointRounding.ToEven), 0, 64);
            var cm = m / 64.0;
            var w = (z - cm) / ((z * cm) + 1.0);
            var w2 = w * w;
            var acc = InvOdd[7];
            for (var k = 6; k >= 0; k--)
                acc = InvOdd[k] - (acc * w2);
            return AtanTable[m] + (w * acc);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static DD AtanPositive(DD x) => x.Hi <= 1.0 ? AtanUnit(x) : HalfPi - AtanUnit(DD.One / x);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static (DD Sin, DD Cos) SinCosQuarterPi(DD r)
        {
            var k = Math.Clamp((int)Math.Round(r.Hi * (32.0 / Math.PI), MidpointRounding.ToEven), -8, 8);
            if (k == 0)
                return (SinReduced(r), CosReduced(r));
            var t = r - (PiOver32 * k);
            var st = SinReduced(t);
            var ct = CosReduced(t);
            var entry = SinCosPi32[Math.Abs(k)];
            var s0 = k < 0 ? -entry.Sin : entry.Sin;
            var c0 = entry.Cos;
            return ((s0 * ct) + (c0 * st), (c0 * ct) - (s0 * st));
        }

        private static bool TryEvalTrig(string name, double x, double actual, out double ulpError)
        {
            ulpError = 0.0;
            if (!double.IsFinite(x) || !double.IsFinite(actual))
                return false;
            var ax = Math.Abs(x);
            if (ax <= 2.842170943040401e-14)
            {
                var expected = string.Equals(name, "cos", StringComparison.Ordinal) ? 1.0 : x;
                return ToBits(actual) == ToBits(expected);
            }

            if (ax > 9007199254740992.0)
                return false;
            long q;
            DD r;
            if (ax <= 0.785)
            {
                q = 0L;
                r = DD.FromDouble(x);
            }
            else
            {
                var qDouble = Math.Round(x * 0.6366197723675814, MidpointRounding.ToEven);
                q = (long)qDouble;
                var p0 = DD.TwoProd(qDouble, HalfPiQuad.H0);
                var p1 = DD.TwoProd(qDouble, HalfPiQuad.H1);
                var p2 = DD.TwoProd(qDouble, HalfPiQuad.H2);
                var p3 = qDouble * HalfPiQuad.H3;
                var s0 = DD.TwoSum(x, -p0.Hi);
                var t0 = DD.TwoSum(s0.Hi, -p0.Lo);
                var t1 = DD.TwoSum(t0.Hi, -p1.Hi);
                var band1 = DD.TwoSum(t0.Lo, t1.Lo) + DD.TwoSum(s0.Lo, -p1.Lo) - p2.Hi;
                r = (DD.FromDouble(t1.Hi) + band1) + (-p2.Lo - p3);
            }

            if (Math.Abs(r.Hi) > 0.79 || Math.Abs(r.Hi) < 1e-15)
                return false;
            var (s, c) = SinCosQuarterPi(r);
            var (sinVal, cosVal) = (int)(q & 3L) switch
            {
                0 => (s, c),
                1 => (c, -s),
                2 => (-s, -c),
                _ => (-c, s),
            };

            var target = name switch
            {
                "sin" => sinVal,
                "cos" => cosVal,
                _ => sinVal / cosVal,
            };
            return TryFinishScaledUlp(actual, target, 0, out ulpError);
        }

        private static bool TryEvalArc(bool isAsin, double x, double actual, out double ulpError)
        {
            ulpError = 0.0;
            if (!double.IsFinite(x) || !double.IsFinite(actual))
                return false;
            var ax = Math.Abs(x);
            if (ax >= 1.0)
                return false;
            if (ax <= 2.842170943040401e-14)
            {
                if (isAsin)
                    return ToBits(actual) == ToBits(x);
                return TryFinishScaledUlp(actual, HalfPi - DD.FromDouble(x), 0, out ulpError);
            }

            DD result;
            if (ax <= 0.5)
            {
                var xd = DD.FromDouble(ax);
                var a = AtanPositive(xd / DD.Sqrt(DD.One - (xd * xd)));
                result = isAsin ? (x < 0.0 ? -a : a) : (x >= 0.0 ? HalfPi - a : HalfPi + a);
            }
            else
            {
                var s = DD.Sqrt(DD.FromDouble(1.0 - ax) * (DD.FromDouble(ax) + 1.0));
                var a = AtanPositive(s / ax);
                result = isAsin ? (x < 0.0 ? -(HalfPi - a) : HalfPi - a) : (x >= 0.0 ? a : Pi - a);
            }

            return TryFinishScaledUlp(actual, result, 0, out ulpError);
        }

        private static bool TryEvalAtan(double x, double actual, out double ulpError)
        {
            ulpError = 0.0;
            if (!double.IsFinite(x) || !double.IsFinite(actual))
                return false;
            var ax = Math.Abs(x);
            if (ax <= 2.842170943040401e-14)
                return ToBits(actual) == ToBits(x);
            if (ax >= 1.2379400392853803e27)
                return TryFinishScaledUlp(actual, x < 0.0 ? -HalfPi : HalfPi, 0, out ulpError);
            var a = AtanPositive(DD.FromDouble(ax));
            return TryFinishScaledUlp(actual, x < 0.0 ? -a : a, 0, out ulpError);
        }

        private static bool TryEvalAtan2(double y, double x, double actual, out double ulpError)
        {
            ulpError = 0.0;
            if (!double.IsFinite(x) || !double.IsFinite(y) || !double.IsFinite(actual) || x == 0.0 || y == 0.0)
                return false;
            var ax = Math.Abs(x);
            var ay = Math.Abs(y);
            var ex = Math.ILogB(ax);
            var ey = Math.ILogB(ay);
            var ediff = ey - ex;
            if (ediff > 90)
                return TryFinishScaledUlp(actual, y < 0.0 ? -HalfPi : HalfPi, 0, out ulpError);
            if (ediff < -90)
            {
                if (x < 0.0)
                    return TryFinishScaledUlp(actual, y < 0.0 ? -Pi : Pi, 0, out ulpError);
                if (ediff < -1095)
                    return ToBits(actual) == (y < 0.0 ? 0x8000_0000_0000_0000ul : 0ul);
                var q = DD.FromDouble(Math.ScaleB(ay, -ey)) / DD.FromDouble(Math.ScaleB(ax, -ex));
                return TryFinishScaledUlp(actual, y < 0.0 ? -q : q, ediff, out ulpError);
            }

            var shift = -Math.Max(ex, ey);
            var r = AtanPositive(DD.FromDouble(Math.ScaleB(ay, shift)) / DD.FromDouble(Math.ScaleB(ax, shift)));
            if (x < 0.0)
                r = Pi - r;
            return TryFinishScaledUlp(actual, y < 0.0 ? -r : r, 0, out ulpError);
        }

        private static bool TryEvalHyperbolic(string name, double x, double actual, out double ulpError)
        {
            ulpError = 0.0;
            if (!double.IsFinite(x) || !double.IsFinite(actual))
                return false;
            var ax = Math.Abs(x);
            if (ax <= 2.842170943040401e-14)
            {
                var expected = string.Equals(name, "cosh", StringComparison.Ordinal) ? 1.0 : x;
                return ToBits(actual) == ToBits(expected);
            }

            if (string.Equals(name, "tanh", StringComparison.Ordinal))
            {
                DD th;
                if (ax >= 40.0)
                {
                    th = DD.One;
                }
                else if (ax <= 0.17)
                {
                    var em1 = ExpM1Small(2.0 * ax);
                    th = em1 / (em1 + 2.0);
                }
                else
                {
                    var m = ExpScaled(DD.FromDouble(2.0 * ax), out var sc);
                    var e2 = DD.ScaleB(m, sc);
                    th = (e2 - 1.0) / (e2 + 1.0);
                }

                return TryFinishScaledUlp(actual, x < 0.0 ? -th : th, 0, out ulpError);
            }

            if (ax > 710.4758600739439)
                return false;
            var isSinh = string.Equals(name, "sinh", StringComparison.Ordinal);
            if (ax >= 40.0)
            {
                if (isSinh ? (actual < 0.0) != (x < 0.0) : actual <= 0.0)
                    return false;
                var m = ExpScaled(DD.FromDouble(ax), out var sc);
                return TryFinishScaledUlp(Math.Abs(actual), m, sc - 1, out ulpError);
            }

            if (isSinh && ax <= 0.34)
            {
                var em1 = ExpM1Small(ax);
                var sh = DD.ScaleB(em1 + (em1 / (em1 + 1.0)), -1);
                return TryFinishScaledUlp(actual, x < 0.0 ? -sh : sh, 0, out ulpError);
            }

            var mh = ExpScaled(DD.FromDouble(ax), out var sch);
            var eh = DD.ScaleB(mh, sch);
            var hyp = isSinh ? DD.ScaleB(eh - (DD.One / eh), -1) : DD.ScaleB(eh + (DD.One / eh), -1);
            return TryFinishScaledUlp(actual, isSinh && x < 0.0 ? -hyp : hyp, 0, out ulpError);
        }

        private static bool TryEvalCbrt(double x, double actual, out double ulpError)
        {
            ulpError = 0.0;
            if (!double.IsFinite(x) || !double.IsFinite(actual) || x == 0.0 || (actual < 0.0) != (x < 0.0))
                return false;
            var ax = Math.Abs(x);
            var q = (int)Math.Floor(Math.ILogB(ax) / 3.0);
            var scaledAx = Math.ScaleB(ax, -3 * q);
            var rd = DD.FromDouble(Math.Cbrt(scaledAx));
            var r2 = rd * rd;
            var c = rd - (((r2 * rd) - DD.FromDouble(scaledAx)) / (r2 * 3.0));
            return TryFinishScaledUlp(Math.Abs(actual), c, q, out ulpError);
        }

        private static bool TryEvalPow(double x, double y, double actual, out double ulpError)
        {
            ulpError = 0.0;
            if (!double.IsFinite(x) || !double.IsFinite(y) || x == 0.0 || y == 0.0 || x == 1.0)
                return false;
            var negResult = false;
            var ax = x;
            if (x < 0.0)
            {
                if (y != Math.Truncate(y) || Math.Abs(y) > 9007199254740992.0)
                    return false;
                ax = -x;
                negResult = ((long)y & 1L) != 0L;
            }

            var prod = LogPositiveDouble(ax) * y;
            if (!double.IsFinite(prod.Hi))
                return false;
            if (prod.Hi > 712.0)
                return negResult ? double.IsNegativeInfinity(actual) : double.IsPositiveInfinity(actual);
            if (prod.Hi < -760.0)
                return ToBits(actual) == (negResult ? 0x8000_0000_0000_0000ul : 0ul);
            if (prod.Hi is > 709.78 or < -745.13)
                return false;
            if (!double.IsFinite(actual) || actual == 0.0 || (actual < 0.0) != negResult)
                return false;
            var m = ExpScaled(prod, out var sc);
            return TryFinishScaledUlp(Math.Abs(actual), m, sc, out ulpError);
        }

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        public static bool TryFastErrorInUlps(string name, double x, double y, double actual, out double ulpError)
        {
            ulpError = 0.0;
            switch (name)
            {
                case "sin":
                case "cos":
                case "tan":
                    return TryEvalTrig(name, x, actual, out ulpError);
                case "asin":
                    return TryEvalArc(isAsin: true, x, actual, out ulpError);
                case "acos":
                    return TryEvalArc(isAsin: false, x, actual, out ulpError);
                case "atan":
                    return TryEvalAtan(x, actual, out ulpError);
                case "atan2":
                    return TryEvalAtan2(x, y, actual, out ulpError);
                case "sinh":
                case "cosh":
                case "tanh":
                    return TryEvalHyperbolic(name, x, actual, out ulpError);
                case "cbrt":
                    return TryEvalCbrt(x, actual, out ulpError);
                case "pow":
                    return TryEvalPow(x, y, actual, out ulpError);
                case "erf":
                    if (!double.IsFinite(actual))
                        return false;
                    var ax = Math.Abs(x);
                    if (ax <= 1e-17)
                    {
                        if (ax < 1e-307 || Math.Abs(actual) < 1e-307 || Math.Abs(actual) > 1e-16 || (x < 0.0) != (actual < 0.0))
                            return false;
                        return TryFinishScaledUlp(Math.ScaleB(Math.Abs(actual), 64), TwoOverSqrtPi * Math.ScaleB(ax, 64), 0, out ulpError);
                    }

                    return Math.Abs(actual) >= 1e-290 && Math.Abs(actual) <= 1e290 &&
                           TryFinishScaledUlp(actual, EvalErfFast(x), 0, out ulpError);
                case "lgamma":
                    return double.IsFinite(actual) &&
                           Math.Abs(actual) >= 1e-290 && Math.Abs(actual) <= 1e305 &&
                           TryEvalLogGammaExtra(x, out var lgRef) && TryFinishScaledUlp(actual, lgRef, 0, out ulpError);
                default:
                    return false;
            }
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static bool TryFinishScaledUlp(double actual, DD mantissa, int scale, out double ulpError)
        {
            ulpError = 0.0;
            if (!double.IsFinite(actual) || actual == 0.0)
                return false;
            var mag = Math.Abs(mantissa.Hi);
            if (!double.IsFinite(mag) || mag == 0.0)
                return false;
            var expM = Math.ILogB(mag);
            if (mag == Math.ScaleB(1.0, expM) && ((mantissa.Hi > 0.0 && mantissa.Lo < 0.0) || (mantissa.Hi < 0.0 && mantissa.Lo > 0.0)))
                expM--;
            var leading = scale + expM;
            if (leading is >= 1024 or < -1075)
                return false;
            if (Math.Abs(Math.ILogB(actual) - leading) > 4)
                return false;
            var spacing = Math.Max(leading - 52, -1074);
            var scaledActual = Math.ScaleB(actual, -scale);
            var scaledUlp = Math.ScaleB(1.0, spacing - scale);
            var diff = DD.FromDouble(scaledActual) - mantissa;
            ulpError = Math.Abs(diff.Hi + diff.Lo) / scaledUlp;
            return double.IsFinite(ulpError);
        }
    }
}
