using System.Numerics;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the tests of the largest window widths, of the scratch-limited forms and of the forms whose arithmetic ends first.</summary>
public sealed class MathBlockWindowMaximumWidthTests
{
    /// <summary>Verifies the window median, whose scratch grows with the width, has the width limit its scratch formula gives and the catalog record agrees.</summary>
    [Fact]
    public void AMedianWidthLimitComesFromItsScratchFormula()
    {
        var catalog = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.Cuda.WindowCudaBlockCatalog", throwOnError: true)!;
        var maximumWidth = catalog.GetMethod("MaximumWidth", BindingFlags.Static | BindingFlags.NonPublic, [typeof(int), typeof(int)])!;
        var scratch = catalog.GetMethod("ScratchDoubles", BindingFlags.Static | BindingFlags.NonPublic)!;

        var width = (long)maximumWidth.Invoke(null, [47, 128])!;

        var limit = int.MaxValue / (4L * 128L);
        Assert.True((long)scratch.Invoke(null, [47, width])! <= limit);
        Assert.True((long)scratch.Invoke(null, [47, width + 1])! > limit);
        var record = MathBlockLimits.Resolve().Single(candidate =>
            string.Equals(candidate.Name, "cuda.window.maximum-width", StringComparison.Ordinal) &&
            string.Equals(candidate.Operation, "window.vector.median@1", StringComparison.Ordinal));
        Assert.Equal(width, record.Value);
        Assert.Equal(MathBlockLimitKind.Derived, record.Kind);
        Assert.Equal((long)int.MaxValue, (long)maximumWidth.Invoke(null, [0, 128])!);
    }

    /// <summary>
    /// Verifies the widths at which the arithmetic ends: the sum of Spearman's squared centred doubled ranks and the count
    /// of the Theil-Sen slopes fit at the limit and not one width above it, the products one flush of Spearman's CoreCLR
    /// pass adds are exact in double at the limit, and distance correlation still has 15 bits at its limit.
    /// </summary>
    [Fact]
    public void TheArithmeticWidthLimitsAreWhereTheSumsStopFitting()
    {
        var assembly = typeof(MathBlockCudaDeviceModule).Assembly;
        var widths = assembly.GetType("Supprocom.MathBlocks.MathBlockWindowWidth", throwOnError: true)!;
        int Limit(string name) => (int)widths.GetField(name, BindingFlags.Static | BindingFlags.NonPublic)!.GetRawConstantValue()!;

        var spearman = Limit("SpearmanCorrelation");
        static BigInteger Ranks(BigInteger width) => width * ((width * width) - 1) / 3;
        Assert.True(Ranks(spearman) <= long.MaxValue);
        Assert.True(Ranks(spearman + 1) > long.MaxValue);
        var flush = (int)assembly.GetType("Supprocom.MathBlocks.MathBlockWindowSpearmanCorrelationKernel", throwOnError: true)!
            .GetField("ExactSlots", BindingFlags.Static | BindingFlags.NonPublic)!.GetRawConstantValue()!;
        Assert.True(flush * BigInteger.Pow(spearman, 2) <= BigInteger.Pow(2, 53));

        var nextLag = assembly.GetType("Supprocom.MathBlocks.MathBlockTheilSen", throwOnError: true)!
            .GetMethod("NextLag", BindingFlags.Static | BindingFlags.NonPublic)!;
        BigInteger Slopes(int width)
        {
            BigInteger sum = 0;
            var lag = 0;
            for (var index = 0; index < 8; index++)
            {
                lag = (int)nextLag.Invoke(null, [width, index, lag])!;
                sum += width - lag;
            }
            return sum;
        }

        var theilSen = Limit("TheilSenSlope");
        Assert.True(Slopes(theilSen) <= int.MaxValue);
        Assert.True(Slopes(theilSen + 1) > int.MaxValue);

        var bits = assembly.GetType("Supprocom.MathBlocks.MathBlockDistanceWindow", throwOnError: true)!
            .GetMethod("Bits", BindingFlags.Static | BindingFlags.Public)!;
        Assert.Equal(15, (int)bits.Invoke(null, [Limit("DistanceCorrelation")])!);
    }

    /// <summary>Verifies every row of a window one wider than the arithmetic allows holds the fill and is not computed.</summary>
    [Theory]
    [InlineData("statistics.distance-correlation", 65_537)]
    [InlineData("statistics.spearman-correlation", 3_024_617)]
    public void EveryRowOfAWindowPastTheArithmeticIsInvalid(string source, int width)
    {
        var x = new float[width + 2];
        for (var row = 0; row < x.Length; row++)
            x[row] = row % 7;
        MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(x)];

        var rows = Form(source).Evaluate(FormInputs(series, width, MathBlockValue.Scalar(-7f))).AsVector();
        var valid = Validity(source).Evaluate(ValidityInputs(series, width)).AsBooleanVector();

        Assert.Equal(-1, Array.FindIndex(rows.ToArray(), value => value != -7f));
        Assert.DoesNotContain(true, valid.ToArray());
    }
}
