using static Supprocom.MathBlocks.Tests.MathBlockFusedTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the tests of the fused expression under domain options: CoreCLR without a device, and the CUDA kernel against it on the device.</summary>
public sealed class MathBlockFusedDomainTests
{
    private const int Rows = 5;

    internal static (ReflectedFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs) BetaExpression()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector(length: Rows));
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var fill = builder.Input("fill", MathBlockType.Scalar());
        var program = builder
            .Output("values", builder.Apply("elementwise.special.regularized-incomplete-beta", 1, x, left, right, fill))
            .Output("valid", builder.Apply("elementwise-valid.special.regularized-incomplete-beta", 1, x, left, right))
            .Build();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Vector(Enumerable.Repeat(0.5f, Rows)),
            ["left"] = MathBlockValue.Scalar(1e6f),
            ["right"] = MathBlockValue.Scalar(1e6f),
            ["fill"] = MathBlockValue.Scalar(-1f)
        };
        return (ReflectedFusedExpression.Create(program), inputs);
    }

    /// <summary>Gets the option sets: the defaults, a policy, and an iteration count that converges.</summary>
    public static TheoryData<string> OptionSets => ["defaults", "invalid", "converging", "tolerance"];

    internal static MathBlockDomainOptions Options(string name) => name switch
    {
        "invalid" => new() { IncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Invalid },
        "converging" => new() { IncompleteBetaMaximumIterations = 513 },
        "tolerance" => new() { IncompleteBetaTolerance = 1f },
        _ => MathBlockDomainOptions.Default
    };

    /// <summary>Verifies the CoreCLR fused evaluation gives the same rows under every incomplete-beta option, counts none, and still checks the options.</summary>
    [Fact]
    public void TheFusedCoreCLREvaluationDoesNotReadTheConvergenceOptions()
    {
        var (expression, inputs) = BetaExpression();

        var defaults = expression.EvaluateCoreCLR(inputs);
        var invalid = expression.EvaluateCoreCLR(inputs, null, Options("invalid"));

        Assert.Empty(defaults.NonConvergedEvaluations);
        Assert.Empty(invalid.NonConvergedEvaluations);
        Assert.All(invalid.Outputs["valid"].AsBooleanVector().ToArray(), flag => Assert.True(flag));
        Assert.Equal(defaults.Outputs["values"].AsVector().ToArray(), invalid.Outputs["values"].AsVector().ToArray());
        Assert.Throws<ArgumentOutOfRangeException>(() => expression.EvaluateCoreCLR(inputs, null, new MathBlockDomainOptions { IncompleteBetaMaximumIterations = 0 }));
    }

    /// <summary>Verifies the fused CUDA kernel, built with the domain options, gives the CoreCLR outputs and counts under each option set.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(OptionSets))]
    public void CUDAFusedKernelEqualsCoreCLRUnderTheDomainOptions(string optionSet)
    {
        ArgumentException.ThrowIfNullOrEmpty(optionSet);
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var (expression, inputs) = BetaExpression();
        var domain = Options(optionSet);

        var reference = expression.EvaluateCoreCLR(inputs, null, domain);
        var results = MathBlockCudaFusedHarness.Run(expression.CudaSource, false, [expression], [inputs], [null], domain);

        Assert.Single(results);
        Assert.Equal(reference.InvalidMask, results[0].InvalidMask);
        Assert.Equal(reference.NonConvergedEvaluations, results[0].NonConvergedEvaluations);
        foreach (var (name, value) in reference.Outputs)
            Assert.True(MathBlockDomainWiringTests.Same(value, results[0].Outputs[name]), $"{name} under {optionSet}");
    }
}
