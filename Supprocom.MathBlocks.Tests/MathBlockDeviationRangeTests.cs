using static Supprocom.MathBlocks.Tests.MathBlockNormRangeTests;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the standard deviations, their window forms, <c>sequence.rolling-standard-deviation</c> and <c>vector.standardize</c> where the
/// squared deviations leave the float range and the result does not.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockDeviationRangeTests
{
    private const string Population = "statistics.population-standard-deviation@1";
    private const string Sample = "statistics.sample-standard-deviation@1";
    private const string Rolling = "sequence.rolling-standard-deviation@1";

    private static readonly int[] Powers = [-100, -60, -40, -25, 40, 60, 100];
    private static readonly float[] Ordinary = [3f, -1.25f, 0.3f, 7f, -5.5f, 0.7f, 2f, -0.25f];
    private static readonly int[] Widths = [2, 3, 6];

    private static float PopulationStandardDeviation(float[] values) =>
        MathBlockCatalog.Standard.Get("statistics.population-standard-deviation").Evaluate([MathBlockValue.Vector(values)]).AsScalar();

    private static float SampleStandardDeviation(float[] values) =>
        MathBlockCatalog.Standard.Get("statistics.sample-standard-deviation").Evaluate([MathBlockValue.Vector(values)]).AsScalar();

    private static MathBlockVector Standardize(float[] values) =>
        MathBlockCatalog.Standard.Get("vector.standardize").Evaluate([MathBlockValue.Vector(values)]).AsVector();

    private static MathBlockVector RollingStandardDeviation(float[] values, int width) =>
        MathBlockCatalog.Standard.Get("sequence.rolling-standard-deviation").Evaluate([MathBlockValue.Vector(values), MathBlockValue.Scalar(width)]).AsVector();

    /// <summary>Verifies the deviations of values whose squares underflow or overflow.</summary>
    [Fact]
    public void ValuesWhoseSquaresLeaveTheRangeGiveTheirDeviation()
    {
        foreach (var k in new[] { -80, 70 })
        {
            var one = MathF.ScaleB(1f, k);
            float[] values = [one, -one];
            AssertBits(one, PopulationStandardDeviation(values));
            AssertBits(one, Evaluate(Population, MathBlockValue.Vector(values)).AsScalar());
            AssertBits(MathF.ScaleB(MathF.Sqrt(2f), k), SampleStandardDeviation(values));
            AssertBits(MathF.ScaleB(MathF.Sqrt(2f), k), Evaluate(Sample, MathBlockValue.Vector(values)).AsScalar());
            float[] standardized = [1f, -1f];
            float[] rolling = [one];
            AssertBits(standardized, Standardize(values));
            AssertBits(standardized, Evaluate("vector.standardize@1", MathBlockValue.Vector(values)).AsVector());
            AssertBits(rolling, RollingStandardDeviation(values, 2));
            AssertBits(rolling, Evaluate(Rolling, MathBlockValue.Vector(values), MathBlockValue.Scalar(2f)).AsVector());
        }
    }

    /// <summary>Verifies a constant series has the deviation +0 and a sample of one value stays invalid.</summary>
    [Fact]
    public void ZerosAndOneValueKeepTheirResults()
    {
        AssertBits(0f, PopulationStandardDeviation([-0f, -0f]));
        AssertBits(0f, PopulationStandardDeviation([MathF.ScaleB(1f, 100)]));
        Assert.False(Evaluate(Sample, MathBlockValue.Vector([MathF.ScaleB(1f, 100)])).IsValid);
    }

    /// <summary>Verifies ordinary values keep the bits of the plain formula.</summary>
    [Fact]
    public void OrdinaryValuesKeepThePlainBits()
    {
        var random = new Random(20_261_222);
        for (var trial = 0; trial < 200; trial++)
        {
            var values = new float[2 + random.Next(40)];
            for (var index = 0; index < values.Length; index++)
                values[index] = (random.NextSingle() - 0.5f) * 2000f;
            var mean = CompensatedSum(values) / values.Length;
            var sum = 0f;
            var rollingSum = 0f;
            foreach (var value in values)
                sum += (value - mean) * (value - mean);
            var rollingMean = 0f;
            foreach (var value in values)
                rollingMean += value;
            rollingMean /= values.Length;
            foreach (var value in values)
                rollingSum += (value - rollingMean) * (value - rollingMean);
            var variance = sum / values.Length;
            AssertBits(MathF.Sqrt(variance), PopulationStandardDeviation(values));
            AssertBits(MathF.Sqrt(variance * values.Length / (values.Length - 1f)), SampleStandardDeviation(values));
            AssertBits((values[0] - mean) / MathF.Sqrt(variance), Standardize(values)[0]);
            AssertBits(MathF.Sqrt(rollingSum / values.Length), RollingStandardDeviation(values, values.Length)[0]);
        }
    }

    /// <summary>Verifies f(x * 2^k) is f(x) * 2^k bit for bit, and a standardized value does not move.</summary>
    [Fact]
    public void ScalingTheValuesByAPowerOfTwoScalesTheDeviation()
    {
        foreach (var k in Powers)
        {
            var scaled = Scale(Ordinary, k);
            AssertBits(
                MathF.ScaleB(PopulationStandardDeviation(Ordinary), k), PopulationStandardDeviation(scaled));
            AssertBits(MathF.ScaleB(SampleStandardDeviation(Ordinary), k), SampleStandardDeviation(scaled));
            AssertBits(Standardize(Ordinary), Standardize(scaled));
            AssertBits(Scale(RollingStandardDeviation(Ordinary, 3).ToArray(), k), RollingStandardDeviation(scaled, 3));
        }
    }

    /// <summary>Verifies each window of a series whose magnitude jumps takes its own scale.</summary>
    [Theory]
    [InlineData("statistics.population-standard-deviation")]
    [InlineData("statistics.sample-standard-deviation")]
    [InlineData("vector.standardize")]
    public void WindowsOfASeriesWithAJumpGiveTheBlocksBits(string source)
    {
        var series = Jump();
        foreach (var width in Widths)
        {
            var result = Evaluate($"window.{source}@1", WindowInputs(series, width));
            Assert.True(result.IsValid);
            for (var end = width - 1; end < series.Length; end++)
            {
                var window = Evaluate($"{source}@1", MathBlockValue.Vector(series[(end - width + 1)..(end + 1)]));
                Assert.True(window.IsValid);
                var expected = window.Type.Kind == MathBlockValueKind.Scalar ? window.AsScalar() : window.AsVector()[width - 1];
                AssertBits(expected, result.AsVector()[end]);
            }
        }
    }

    /// <summary>Verifies each rolling window of a series whose magnitude jumps takes its own scale.</summary>
    [Fact]
    public void RollingWindowsOfASeriesWithAJumpTakeTheirOwnScale()
    {
        var series = Jump();
        foreach (var width in Widths)
        {
            var result = Evaluate(Rolling, MathBlockValue.Vector(series), MathBlockValue.Scalar(width)).AsVector();
            var block = RollingStandardDeviation(series, width);
            for (var start = 0; start < block.Count; start++)
            {
                var window = RollingStandardDeviation(series[start..(start + width)], width)[0];
                AssertBits(window, block[start]);
                AssertBits(window, result[start]);
                Assert.True(window > 0f);
            }
        }
    }

    /// <summary>Verifies the device gives the CoreCLR bits.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLRAcrossTheRange()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        float[][] inputs =
        [
            [MathF.ScaleB(1f, -80), MathF.ScaleB(-1f, -80)], [MathF.ScaleB(1f, 70), MathF.ScaleB(-1f, 70)], [-0f, -0f], Ordinary, Jump(),
            .. Powers.Select(k => Scale(Ordinary, k))
        ];
        foreach (var values in inputs)
        {
            AssertDevice(Population, MathBlockValue.Vector(values));
            AssertDevice(Sample, MathBlockValue.Vector(values));
            AssertDevice("vector.standardize@1", MathBlockValue.Vector(values));
            AssertDevice(Rolling, MathBlockValue.Vector(values), MathBlockValue.Scalar(2f));
        }

        foreach (var width in Widths)
        {
            AssertDevice("window.statistics.population-standard-deviation@1", WindowInputs(Jump(), width));
            AssertDevice("window.statistics.sample-standard-deviation@1", WindowInputs(Jump(), width));
            AssertDevice("window.vector.standardize@1", WindowInputs(Jump(), width));
            AssertDevice(Rolling, MathBlockValue.Vector(Jump()), MathBlockValue.Scalar(width));
        }
    }
}
