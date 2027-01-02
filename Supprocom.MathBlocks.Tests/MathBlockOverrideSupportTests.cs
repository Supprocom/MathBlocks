using System.Collections;
using System.Globalization;
using System.Numerics;
using System.Reflection;
using System.Text.RegularExpressions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Pins the numbers that carry a guard override: parameter defaults, numbers of the float formats and numbers CPU and card share.</summary>
public sealed class MathBlockOverrideSupportTests
{
    private const BindingFlags All = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static | BindingFlags.DeclaredOnly;

    private static Type Internal(string name) => typeof(MathBlockOperation).Assembly.GetType("Supprocom.MathBlocks." + name, throwOnError: true)!;

    private static object Number(string type, string field) => Internal(type).GetField(field, All)!.GetRawConstantValue()!;

    /// <summary>Verifies each default that a caller gets by leaving an argument out.</summary>
    [Fact]
    public void ParameterDefaultsStayAsPublished()
    {
        AssertDefault(typeof(MathBlockPerformanceCase), "iterations", 64);
        AssertDefault(typeof(MathBlockPerformanceCase), "maximumWarmLatencyMicroseconds", 1000f);

        Assert.Equal(new MathRational(3, 1), new MathRational(3));
        Assert.Same(MathBlockCatalog.Standard.Get("scalar.add", 1), MathBlockCatalog.Standard.Get("scalar.add"));

        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var program = builder.Output("sum", builder.Apply("scalar.add", inputs: [left, right])).Build();
        Assert.Equal("scalar.add@1", program.PlanNodes[^1].OperationIdentity);

        Assert.True(MathBlockValue.Scalar(1f).ApproximatelyEquals(MathBlockValue.Scalar(1f + 1e-6f)));
        Assert.False(MathBlockValue.Scalar(1f).ApproximatelyEquals(MathBlockValue.Scalar(1f + 3e-6f)));
        Assert.Equal(
            1e-5f,
            new MathBlockRegressionCase("default-tolerance", [MathBlockValue.Scalar(1f)], MathBlockValue.Scalar(1f)).Tolerance);
    }

    private static void AssertDefault(Type type, string parameter, object expected)
    {
        var defaulted = type.GetConstructors(All)
            .SelectMany(static constructor => constructor.GetParameters())
            .Where(item => string.Equals(item.Name, parameter, StringComparison.Ordinal) && item.HasDefaultValue)
            .ToArray();
        Assert.NotEmpty(defaulted);
        foreach (var item in defaulted)
            Assert.Equal(expected, item.DefaultValue);
    }

    /// <summary>Verifies the constants that are properties of IEEE single and double.</summary>
    [Fact]
    public void FormatConstantsMatchTheFormats()
    {
        Assert.Equal(BitConverter.SingleToInt32Bits(1f) >> 23, (int)Number("MathBlockBits32", "Bias"));
        Assert.Equal((int)(BitConverter.DoubleToInt64Bits(1d) >> 52), (int)Number("MathBlockBits64", "Bias"));
        Assert.Equal(BitConverter.SingleToUInt32Bits(0.5f), (uint)Number("MathBlockBits32", "HalfBits"));
        Assert.Equal(BitConverter.SingleToUInt32Bits(1f), (uint)Number("MathBlockBits32", "OneBits"));
        Assert.Equal(BitConverter.DoubleToUInt64Bits(double.PositiveInfinity) >> 52, (ulong)Number("MathBlockBits64", "ExponentFieldBits"));
        Assert.Equal(1, BitConverter.SingleToInt32Bits(float.Epsilon));
        Assert.Equal(BitConverter.DoubleToUInt64Bits(0.5d), (ulong)Number("MathBlockBits64", "HalfBits"));
        Assert.Equal(BitConverter.DoubleToUInt64Bits(1d), (ulong)Number("MathBlockBits64", "OneBits"));
        Assert.Equal(float.Epsilon, MathF.Pow(2f, (int)Number("MathBlockBits32", "SmallestSubnormalExponent")));
        Assert.Equal(
            BitOperations.TrailingZeroCount(BitConverter.DoubleToInt64Bits(double.PositiveInfinity)),
            (int)typeof(MathBlockOperation).Assembly.GetType("MathBlockSoftDouble", throwOnError: true)!.GetField("FractionBits", All)!.GetRawConstantValue()!);
        Assert.Equal(BitConverter.SingleToInt32Bits(float.PositiveInfinity), (int)Number("MathBlockFormulaInterchange", "SingleInfinityBits"));
        Assert.Equal(MathF.PI, (float)Number("MathBlockPrimitives", "PI"));

        var factorial = 1f;
        var largest = 0;
        while (float.IsFinite(factorial * (largest + 1)))
            factorial *= ++largest;
        var family = Internal("ProbabilityMathBlocks");
        Assert.Equal(largest, (int)family.GetField("LargestSingleFactorial", All)!.GetRawConstantValue()!);
    }

    /// <summary>Verifies the numbers the device type rules mirror from the host enums.</summary>
    [Fact]
    public void DeviceTypeRuleNumbersMatchTheHostEnums()
    {
        var source = File.ReadAllText(Path.Combine(RepositoryRoot.Find(), "MathBlocks.CudaSourceGenerator", "TranslationUnits", "TypeRuleUnit.cs"));
        int Device(string name)
        {
            var match = Regex.Match(source, @"\b" + name + @" = (-?\d+)", RegexOptions.CultureInvariant, TimeSpan.FromSeconds(1));
            Assert.True(match.Success, name);
            return int.Parse(match.Groups[1].Value, CultureInfo.InvariantCulture);
        }

        var status = Internal("MathBlockTypeRuleStatus");
        foreach (var name in Enum.GetNames(status))
            Assert.Equal(Convert.ToInt32(Enum.Parse(status, name), CultureInfo.InvariantCulture), Device("Status" + name));
        Assert.Equal((int)MathBlockValueKind.Scalar, Device("KindScalar"));
        Assert.Equal((int)MathBlockValueKind.Vector, Device("KindVector"));
        Assert.Equal((int)MathBlockValueKind.BooleanVector, Device("KindBooleanVector"));
        Assert.Equal((int)MathBlockTypeRuleKind.Composed, Device("RuleComposed"));
        Assert.Equal(MathBlockTypeOperand.DimensionlessUnit, Device("ConstraintDimensionless"));
    }

    /// <summary>Verifies the window source numbers that the scratch and width rules name against the generated feature table.</summary>
    [Fact]
    public void WindowSourceNumbersNameTheSourcesOfTheFeatureTable()
    {
        var catalog = Internal("Cuda.WindowCudaBlockCatalog");
        var identities = ((IEnumerable)catalog.GetField("Features", All)!.GetValue(null)!)
            .Cast<object>()
            .Select(static feature => (string)feature.GetType().GetProperty("Identity")!.GetValue(feature)!)
            .ToArray();
        int Constant(string name) => (int)catalog.GetField(name, All)!.GetRawConstantValue()!;
        var sources = Internal("MathBlockWindowSource");
        void Source(string name, string operation, int version = 1) =>
            Assert.Equal($"window{operation}@{version}", identities[(int)sources.GetField(name, All)!.GetRawConstantValue()! * 2]);

        Source("DistanceCorrelation", ".statistics.distance-correlation", 2);
        Source("InterquartileRange", ".statistics.interquartile-range");
        Source("KendallTauB", ".statistics.kendall-tau-b");
        Source("LinearIntercept", ".statistics.linear-intercept");
        Source("LinearRSquared", ".statistics.linear-r-squared");
        Source("LinearSlope", ".statistics.linear-slope");
        Source("MedianAbsoluteDeviation", ".statistics.median-absolute-deviation");
        Source("PearsonCorrelation", ".statistics.pearson-correlation");
        Source("PopulationCovariance", ".statistics.population-covariance");
        Source("Pseudomedian", ".statistics.pseudomedian", 2);
        Source("SampleCovariance", ".statistics.sample-covariance");
        Source("SpearmanCorrelation", ".statistics.spearman-correlation");
        Source("TheilSenSlope", ".statistics.theil-sen-slope", 2);
        Source("WeightedMean", ".statistics.weighted-mean");
        Source("WeightedPopulationVariance", ".statistics.weighted-population-variance");
        Source("GeometricMean", ".vector.geometric-mean");
        Source("Median", ".vector.median");
        Source("Quantile", ".vector.quantile");
        Source("AccurateSum", "-accurate.sum");
        Source("AccurateMean", "-accurate.mean");
        Source("AccuratePopulationVariance", "-accurate.population-variance");
        Source("AccurateSampleVariance", "-accurate.sample-variance");
        Source("AccuratePopulationStandardDeviation", "-accurate.population-standard-deviation");
        Source("AccurateSampleStandardDeviation", "-accurate.sample-standard-deviation");
        Assert.Equal(Constant("FirstMaskedSource") * 2, Constant("MaskedFirstOpcode"));
        Assert.StartsWith("window-masked", identities[Constant("MaskedFirstOpcode")], StringComparison.Ordinal);
    }
}
