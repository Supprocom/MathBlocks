using System.Globalization;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The accuracy proof of the double exp and log family (exp, exp2, expm1, log, log2, log10, log1p) of MathBlockDoubleTranscendental: exact special values
/// and the class matrix in the normal category, about 20,000 fixed-seed points per function against the high-precision reference, and in the Exhaustive
/// category 2,000,000 points per function with a table row (function, cited bound, measured maximum ulp, worst input in hex).
/// The cited bound is 1 ulp for all seven: the CUDA Math API double functions (CUDA C++ Programming Guide, Mathematical Functions, double-precision table).
/// </summary>
public sealed class MathBlockDoubleExpLogAccuracyTests(ITestOutputHelper output)
{
    private const double CitedBoundUlps = 1d;
    private const int NormalPoints = 20_000;
    private const int ExhaustivePoints = 2_000_000;
    private const int ChunkSize = 25_000;
    private const int Threads = 4;
    private const ulong CanonicalNaNBits = 0x7ff8_0000_0000_0000ul;

    private static class Api
    {
        public static readonly Func<double, double> Exponential = Bind("Exponential");
        public static readonly Func<double, double> Exponential2 = Bind("Exponential2");
        public static readonly Func<double, double> ExponentialMinusOne = Bind("ExponentialMinusOne");
        public static readonly Func<double, double> NaturalLogarithm = Bind("NaturalLogarithm");
        public static readonly Func<double, double> BinaryLogarithm = Bind("BinaryLogarithm");
        public static readonly Func<double, double> CommonLogarithm = Bind("CommonLogarithm");
        public static readonly Func<double, double> LogOnePlus = Bind("LogOnePlus");

        private static Func<double, double> Bind(string name)
        {
            var type = typeof(MathBlockValue).Assembly.GetType("Supprocom.MathBlocks.MathBlockDoubleTranscendental", throwOnError: true)!;
            var method = type.GetMethod(name, System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Static, [typeof(double)])!;
            return method.CreateDelegate<Func<double, double>>();
        }
    }

    private static double Pow2(int exponent) => Math.ScaleB(1d, exponent);

    private static double Bits(ulong bits) => BitConverter.UInt64BitsToDouble(bits);

    private static ulong ToBits(double value) => BitConverter.DoubleToUInt64Bits(value);

    private static void Exactly(double expected, double actual, string label) =>
        Assert.True(ToBits(expected) == ToBits(actual), $"{label}: expected 0x{ToBits(expected):x16}, got 0x{ToBits(actual):x16}");

    private static void CanonicalNaN(double actual, string label) => Exactly(Bits(CanonicalNaNBits), actual, label);

    private static void WithinBound(string label, double result, HighPrecisionValue reference)
    {
        var error = UlpMeasure.ErrorInUlps(result, reference);
        Assert.True(error <= CitedBoundUlps, string.Create(CultureInfo.InvariantCulture, $"{label}: {error:F4} ulp, result 0x{ToBits(result):x16}"));
    }

    private static readonly double[] NaNs =
    [
        double.NaN,
        Bits(0xfff8_0000_0000_0000ul),
        Bits(0x7ff0_0000_0000_0001ul),
        Bits(0xfff0_dead_beef_0001ul),
    ];

    private static double[] FiniteMatrix()
    {
        var list = new List<double>
        {
            0d, -0d, double.Epsilon, -double.Epsilon, Pow2(-1073), Pow2(-1022), -Pow2(-1022), Bits(0x000f_ffff_ffff_fffful),
            double.MaxValue, -double.MaxValue, 1d, -1d, 0.5d, 2d, 10d, 0.1d, Math.E, Math.PI, 1e-300d, -1e-300d, 1e-16d, -1e-16d, 1e-10d, 0.3d, -0.3d, 0.35d, 0.7d,
            1d + Pow2(-52), 1d - Pow2(-53), 1d + Pow2(-30), 1d - Pow2(-30), 0.7071067811865476d, 1.4142135623730951d,
        };
        for (var k = -1074; k <= 1023; k += 7)
            list.Add(Pow2(k));
        for (var k = 0; k <= 22; k++)
            list.Add(Math.Pow(10d, k));
        return [.. list];
    }

    // ---- exact special values ----

    /// <summary>exp: signed zeros, infinities, NaN, thresholds and the class matrix.</summary>
    [Fact]
    public void ExponentialClassMatrix()
    {
        Exactly(1d, Api.Exponential(0d), "exp(+0)");
        Exactly(1d, Api.Exponential(-0d), "exp(-0)");
        Exactly(double.PositiveInfinity, Api.Exponential(double.PositiveInfinity), "exp(+inf)");
        Exactly(0d, Api.Exponential(double.NegativeInfinity), "exp(-inf)");
        Exactly(double.PositiveInfinity, Api.Exponential(710d), "exp(710)");
        Exactly(double.PositiveInfinity, Api.Exponential(double.MaxValue), "exp(max)");
        Exactly(0d, Api.Exponential(-746d), "exp(-746)");
        Exactly(0d, Api.Exponential(-double.MaxValue), "exp(-max)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.Exponential(nan), "exp(NaN)");
        foreach (var x in FiniteMatrix().Concat([709.782712893384d, 709.78d, -745.1332191019411d, -744.4400719213812d, -745d, -708.3964185322641d, -708.4d, 700d, -700d, 1000d, -1000d, Math.PI, -621.3800000000001d, Bits(0xc083_6b13_83c7_d346ul)]))
            WithinBound(string.Create(CultureInfo.InvariantCulture, $"exp({x:R})"), Api.Exponential(x), HighPrecisionReference.Exp(x));
    }

    /// <summary>exp2: exact for every integer argument, thresholds, infinities, NaN.</summary>
    [Fact]
    public void Exponential2ClassMatrix()
    {
        for (var k = -1074; k <= 1023; k++)
            Exactly(Pow2(k), Api.Exponential2(k), $"exp2({k})");
        Exactly(1d, Api.Exponential2(-0d), "exp2(-0)");
        Exactly(double.PositiveInfinity, Api.Exponential2(1024d), "exp2(1024)");
        Exactly(double.PositiveInfinity, Api.Exponential2(double.PositiveInfinity), "exp2(+inf)");
        Exactly(0d, Api.Exponential2(-1075d), "exp2(-1075)");
        Exactly(0d, Api.Exponential2(-1080d), "exp2(-1080)");
        Exactly(0d, Api.Exponential2(double.NegativeInfinity), "exp2(-inf)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.Exponential2(nan), "exp2(NaN)");
        foreach (var x in FiniteMatrix().Concat([1023.9999999999999d, -1074.9999999999998d, -1075.0000000000002d, 0.5d, -0.5d, 1.5d, -1022.5d, 1e-20d, 0.3333333333333333d, Bits(0x3fe0_56eb_48a0_add8ul)]))
            WithinBound(string.Create(CultureInfo.InvariantCulture, $"exp2({x:R})"), Api.Exponential2(x), HighPrecisionReference.Exp2(x));
    }

    /// <summary>expm1: signed zeros, tiny arguments exact, -1 and infinity limits, NaN, near-zero and cancellation range.</summary>
    [Fact]
    public void ExponentialMinusOneClassMatrix()
    {
        Exactly(0d, Api.ExponentialMinusOne(0d), "expm1(+0)");
        Exactly(-0d, Api.ExponentialMinusOne(-0d), "expm1(-0)");
        Exactly(double.Epsilon, Api.ExponentialMinusOne(double.Epsilon), "expm1(min subnormal)");
        Exactly(-double.Epsilon, Api.ExponentialMinusOne(-double.Epsilon), "expm1(-min subnormal)");
        Exactly(1e-300d, Api.ExponentialMinusOne(1e-300d), "expm1(1e-300)");
        Exactly(double.PositiveInfinity, Api.ExponentialMinusOne(double.PositiveInfinity), "expm1(+inf)");
        Exactly(double.PositiveInfinity, Api.ExponentialMinusOne(710d), "expm1(710)");
        Exactly(-1d, Api.ExponentialMinusOne(double.NegativeInfinity), "expm1(-inf)");
        Exactly(-1d, Api.ExponentialMinusOne(-40d), "expm1(-40)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.ExponentialMinusOne(nan), "expm1(NaN)");
        foreach (var x in FiniteMatrix().Concat([709.782712893384d, -37.42994775023704d, -37.5d, -36d, -20d, -1d, -0.4d, -0.3466d, 0.3466d, 0.34657359027997264d, 0.35d, 0.69d, 1.0397d, 1.05d, 5d, 53d * 0.6931471805599453d, 54d * 0.6931471805599453d, Bits(0x3fd9_0272_cd32_04e8ul), 1d, Bits(0x3ffb_7e15_1628_aed4ul)]))
            WithinBound(string.Create(CultureInfo.InvariantCulture, $"expm1({x:R})"), Api.ExponentialMinusOne(x), HighPrecisionReference.ExpMinusOne(x));
    }

    private static void LogSpecials(Func<double, double> function, string name)
    {
        Exactly(double.NegativeInfinity, function(0d), name + "(+0)");
        Exactly(double.NegativeInfinity, function(-0d), name + "(-0)");
        Exactly(double.PositiveInfinity, function(double.PositiveInfinity), name + "(+inf)");
        Exactly(0d, function(1d), name + "(1)");
        CanonicalNaN(function(-1d), name + "(-1)");
        CanonicalNaN(function(-double.Epsilon), name + "(-min)");
        CanonicalNaN(function(double.NegativeInfinity), name + "(-inf)");
        foreach (var nan in NaNs)
            CanonicalNaN(function(nan), name + "(NaN)");
    }

    private static void LogMatrix(Func<double, double> function, Func<double, HighPrecisionValue> reference, string name)
    {
        foreach (var x in FiniteMatrix().Concat([9.999999999999998d, 10.000000000000002d, 0.9999999999999999d, 1.0000000000000002d, 1e22d, 1e-22d, 3d, 1e100d, 1e-100d]))
        {
            if (x > 0d)
                WithinBound(string.Create(CultureInfo.InvariantCulture, $"{name}({x:R})"), function(x), reference(x));
        }
    }

    /// <summary>ln: signed zeros, domain, infinities, NaN, class matrix.</summary>
    [Fact]
    public void NaturalLogarithmClassMatrix()
    {
        LogSpecials(Api.NaturalLogarithm, "ln");
        LogMatrix(Api.NaturalLogarithm, HighPrecisionReference.Ln, "ln");
    }

    /// <summary>log2: as ln, and exact for every power of two.</summary>
    [Fact]
    public void BinaryLogarithmClassMatrix()
    {
        LogSpecials(Api.BinaryLogarithm, "log2");
        for (var k = -1074; k <= 1023; k++)
            Exactly(k, Api.BinaryLogarithm(Pow2(k)), $"log2(2^{k})");
        LogMatrix(Api.BinaryLogarithm, HighPrecisionReference.Log2, "log2");
    }

    /// <summary>log10: as ln, and within the bound at every exactly representable power of ten.</summary>
    [Fact]
    public void CommonLogarithmClassMatrix()
    {
        LogSpecials(Api.CommonLogarithm, "log10");
        LogMatrix(Api.CommonLogarithm, HighPrecisionReference.Log10, "log10");
    }

    /// <summary>log1p: signed zeros kept, -1 and below, infinities, NaN, tiny and near -1 arguments.</summary>
    [Fact]
    public void LogOnePlusClassMatrix()
    {
        Exactly(0d, Api.LogOnePlus(0d), "log1p(+0)");
        Exactly(-0d, Api.LogOnePlus(-0d), "log1p(-0)");
        Exactly(double.Epsilon, Api.LogOnePlus(double.Epsilon), "log1p(min subnormal)");
        Exactly(-double.Epsilon, Api.LogOnePlus(-double.Epsilon), "log1p(-min subnormal)");
        Exactly(double.NegativeInfinity, Api.LogOnePlus(-1d), "log1p(-1)");
        Exactly(double.PositiveInfinity, Api.LogOnePlus(double.PositiveInfinity), "log1p(+inf)");
        CanonicalNaN(Api.LogOnePlus(-1.0000000000000002d), "log1p(<-1)");
        CanonicalNaN(Api.LogOnePlus(double.NegativeInfinity), "log1p(-inf)");
        CanonicalNaN(Api.LogOnePlus(-2d), "log1p(-2)");
        foreach (var nan in NaNs)
            CanonicalNaN(Api.LogOnePlus(nan), "log1p(NaN)");
        foreach (var x in FiniteMatrix().Concat([-0.9999999999999999d, -0.5d, -0.29289321881345254d, 0.41421356237309515d, 1e-17d, -1e-17d, 1.1102230246251565e-16d, 2.220446049250313e-16d, -1.1102230246251565e-16d, 1e22d, Bits(0xbca8_3984_faf0_730aul)]))
        {
            if (x > -1d)
                WithinBound(string.Create(CultureInfo.InvariantCulture, $"log1p({x:R})"), Api.LogOnePlus(x), HighPrecisionReference.Log1p(x));
        }
    }

    // ---- samplers: each draws one argument from a mix of classes ----

    private static double Uniform(Random random, double low, double high) => low + ((high - low) * random.NextDouble());

    private static double SignedTiny(Random random)
    {
        var magnitude = Math.ScaleB(1d + random.NextDouble(), -random.Next(0, 70));
        return random.Next(2) == 0 ? magnitude : -magnitude;
    }

    private static double RandomPositive(Random random)
    {
        var field = (ulong)random.Next(1, 2047);
        var fraction = ((ulong)random.NextInt64(0, 1L << 52));
        return Bits((field << 52) | fraction);
    }

    private static double NearOne(Random random) => 1d + ((random.NextDouble() - 0.5d) * Math.ScaleB(1d, -random.Next(1, 53)));

    private static double SampleExp(Random random) => random.Next(10) switch
    {
        < 4 => Uniform(random, -745.13d, 709.78d),
        < 7 => Uniform(random, -2d, 2d),
        < 9 => SignedTiny(random),
        _ => Uniform(random, -40d, 40d),
    };

    private static double SampleExp2(Random random) => random.Next(10) switch
    {
        < 4 => Uniform(random, -1074.9d, 1023.99d),
        < 6 => Uniform(random, -2d, 2d),
        < 8 => SignedTiny(random),
        _ => random.Next(-1074, 1024) + (SignedTiny(random) * 0.01d),
    };

    private static double SampleExpMinusOne(Random random) => random.Next(10) switch
    {
        < 3 => Uniform(random, -40d, 709.78d),
        < 6 => Uniform(random, -2d, 2d),
        < 8 => SignedTiny(random),
        _ => Uniform(random, -1.1d, 1.1d),
    };

    private static double SampleLog(Random random) => random.Next(10) switch
    {
        < 4 => RandomPositive(random),
        < 5 => Bits((ulong)random.NextInt64(1, 1L << 52)),
        < 8 => NearOne(random),
        _ => Uniform(random, 0.01d, 100d),
    };

    private static double SampleLog1p(Random random)
    {
        var x = random.Next(10) switch
        {
            < 3 => SignedTiny(random),
            < 5 => Uniform(random, -1d, 0d),
            < 6 => -1d + (Math.ScaleB(1d, -random.Next(1, 54)) * random.NextDouble()),
            < 8 => Uniform(random, -0.5d, 10d),
            _ => RandomPositive(random),
        };
        return x <= -1d ? Math.BitIncrement(-1d) : x;
    }

    // ---- the sweep ----

    private sealed record Sweep(string Name, Func<double, double> Function, Func<double, HighPrecisionValue> Reference, Func<Random, double> Sample, int Seed);

    private static readonly Sweep[] Sweeps =
    [
        new("exp", Api.Exponential, HighPrecisionReference.Exp, SampleExp, 11),
        new("exp2", Api.Exponential2, HighPrecisionReference.Exp2, SampleExp2, 12),
        new("expm1", Api.ExponentialMinusOne, HighPrecisionReference.ExpMinusOne, SampleExpMinusOne, 13),
        new("log", Api.NaturalLogarithm, HighPrecisionReference.Ln, SampleLog, 14),
        new("log2", Api.BinaryLogarithm, HighPrecisionReference.Log2, SampleLog, 15),
        new("log10", Api.CommonLogarithm, HighPrecisionReference.Log10, SampleLog, 16),
        new("log1p", Api.LogOnePlus, HighPrecisionReference.Log1p, SampleLog1p, 17),
    ];

    private static Sweep Find(string name) => Sweeps.Single(sweep => string.Equals(sweep.Name, name, StringComparison.Ordinal));

    private static (double Max, double Worst) Run(Sweep sweep, int points)
    {
        var chunks = (points + ChunkSize - 1) / ChunkSize;
        var maxima = new double[chunks];
        var worst = new double[chunks];
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = Threads }, chunk =>
        {
            var random = new Random(unchecked((sweep.Seed * 1_000_003) + chunk));
            var count = Math.Min(ChunkSize, points - (chunk * ChunkSize));
            var max = -1d;
            var at = 0d;
            for (var i = 0; i < count; i++)
            {
                var x = sweep.Sample(random);
                var actual = sweep.Function(x);
                if (DoubleDoubleReference.TryFastErrorInUlps(sweep.Name, x, 0.0, actual, out var fastError) &&
                    fastError < CitedBoundUlps - 1e-4 &&
                    fastError < max - 1e-4)
                {
                    continue;
                }

                var error = UlpMeasure.ErrorInUlps(actual, sweep.Reference(x));
                if (error > max)
                {
                    max = error;
                    at = x;
                }
            }

            maxima[chunk] = max;
            worst[chunk] = at;
        });

        var best = 0;
        for (var chunk = 1; chunk < chunks; chunk++)
        {
            if (maxima[chunk] > maxima[best])
                best = chunk;
        }

        return (maxima[best], worst[best]);
    }

    private void Prove(string name, int points)
    {
        var sweep = Find(name);
        var (max, worst) = Run(sweep, points);
        output.WriteLine(string.Create(CultureInfo.InvariantCulture,
            $"| {name,-6} | bound {CitedBoundUlps:F1} ulp (CUDA Math API, double) | max {max:F4} ulp | worst 0x{ToBits(worst):x16} ({worst:R}) | {points} points |"));
        Assert.True(max <= CitedBoundUlps, string.Create(CultureInfo.InvariantCulture, $"{name}: max {max:F4} ulp at 0x{ToBits(worst):x16} exceeds {CitedBoundUlps:F1}"));
    }

    /// <summary>exp within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void ExponentialWithinOneUlp() => Prove("exp", NormalPoints);

    /// <summary>exp2 within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void Exponential2WithinOneUlp() => Prove("exp2", NormalPoints);

    /// <summary>expm1 within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void ExponentialMinusOneWithinOneUlp() => Prove("expm1", NormalPoints);

    /// <summary>log within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void NaturalLogarithmWithinOneUlp() => Prove("log", NormalPoints);

    /// <summary>log2 within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void BinaryLogarithmWithinOneUlp() => Prove("log2", NormalPoints);

    /// <summary>log10 within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void CommonLogarithmWithinOneUlp() => Prove("log10", NormalPoints);

    /// <summary>log1p within 1 ulp over about 20,000 fixed-seed points.</summary>
    [Fact]
    public void LogOnePlusWithinOneUlp() => Prove("log1p", NormalPoints);

    /// <summary>The proof table row for each function over 2,000,000 points (the output lines are the table).</summary>
    [Theory]
    [Trait("Category", "Exhaustive")]
    [InlineData("exp")]
    [InlineData("exp2")]
    [InlineData("expm1")]
    [InlineData("log")]
    [InlineData("log2")]
    [InlineData("log10")]
    [InlineData("log1p")]
    public void WithinOneUlpOverTwoMillionPoints(string name) => Prove(name, ExhaustivePoints);
}
