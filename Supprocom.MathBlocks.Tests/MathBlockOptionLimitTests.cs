using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the tests of the option defaults and of the largest values the options accept.</summary>
public sealed class MathBlockOptionLimitTests
{
    private const string MathMlSum = "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/><cn>1</cn><cn>1</cn></apply></math>";

    /// <summary>Gets each option that has a value above its default.</summary>
    public static TheoryData<string> RaisedOptions => new()
    {
        "Domain.MaximumExplicitSubsetSize",
        "Domain.MaximumStateCount",
        "Domain.MaximumGeneratedVectorLength",
        "Domain.MaximumSubmodularSetFunctionValues",
        "Domain.MaximumShapleyCoalitionValues",
        "Domain.MaximumMaximalMinorColumns",
        "Domain.MaximumTotallyNonnegativeSize",
        "Domain.MaximumMatrixSize",
        "Domain.MaximumIterationCount",
        "Domain.IncompleteBetaMaximumIterations",
        "Domain.IncompleteBetaTolerance",
        "Domain.MatrixExponentialTaylorTerms",
        "Domain.CubeRootNewtonSteps",
        "Domain.JacobiRotationMultiplier",
        "Interchange.MaximumDocumentCharacters",
        "Interchange.MaximumExpressionElements",
        "Interchange.MaximumExpressionDepth"
    };

    // No value above the default is accepted: the default is the largest one.
    private static readonly string[] DefaultIsTheMaximum =
    [
        "Domain.MaximumChoquetPlayerCount",
        "Interchange.MaximumNodes",
        "Interchange.MaximumOutputs",
        "Interchange.MaximumValueElements"
    ];

    /// <summary>Verifies every numeric option is in the table of raised options or has its largest value as the default.</summary>
    [Fact]
    public void EveryNumericOptionIsCovered()
    {
        var numeric = new[]
            {
                ("Domain", typeof(MathBlockDomainOptions)),
                ("Interchange", typeof(MathBlockFormulaInterchangeOptions))
            }
            .SelectMany(owner => owner.Item2.GetProperties()
                .Where(property => property.PropertyType == typeof(int) || property.PropertyType == typeof(long) || property.PropertyType == typeof(float))
                .Select(property => $"{owner.Item1}.{property.Name}"))
            .Order(StringComparer.Ordinal);
        var covered = ((IEnumerable<string>)RaisedOptions).Concat(DefaultIsTheMaximum).Order(StringComparer.Ordinal);

        Assert.Equal(numeric, covered);
        Assert.Equal(int.MaxValue, MathBlockFormulaInterchangeOptions.Default.MaximumNodes);
        Assert.Equal(int.MaxValue, MathBlockFormulaInterchangeOptions.Default.MaximumOutputs);
        Assert.Equal(int.MaxValue, MathBlockFormulaInterchangeOptions.Default.MaximumValueElements);
        Assert.Throws<ArgumentOutOfRangeException>(() => Evaluate(new MathBlockDomainOptions
        {
            MaximumChoquetPlayerCount = MathBlockDomainOptions.Default.MaximumChoquetPlayerCount + 1
        }));
    }

    /// <summary>Verifies a value above the default is accepted and has its effect; the largest document ceiling is tried at small values.</summary>
    [Theory]
    [MemberData(nameof(RaisedOptions))]
    public void AValueAboveTheDefaultIsAcceptedAndHasItsEffect(string option)
    {
        ArgumentException.ThrowIfNullOrEmpty(option);
        var name = option[(option.IndexOf('.', StringComparison.Ordinal) + 1)..];
        switch (option)
        {
            case "Domain.MaximumExplicitSubsetSize":
                Raised("combinatorics.nonempty-subset-sums@1", name);
                break;
            case "Domain.MaximumStateCount":
                Raised("state.transition-counts@1", name);
                break;
            case "Domain.MaximumGeneratedVectorLength":
                Raised("vector.repeat@1", name);
                break;
            case "Domain.MaximumSubmodularSetFunctionValues":
                Raised("capacity.is-submodular@1", name);
                break;
            case "Domain.MaximumShapleyCoalitionValues":
                Raised("cooperative.shapley-values@1", name);
                break;
            case "Domain.MaximumMaximalMinorColumns":
                Raised("matrix.maximal-minors@1", name);
                break;
            case "Domain.MaximumTotallyNonnegativeSize":
                Raised("matrix.is-totally-nonnegative@1", name);
                break;
            case "Domain.MaximumMatrixSize":
                Raised("matrix.identity@1", name);
                break;
            case "Domain.MaximumIterationCount":
                Raised("matrix.perron-value@1", name);
                break;
            case "Domain.IncompleteBetaMaximumIterations":
                InDeviceSource(new() { IncompleteBetaMaximumIterations = 100_000 }, "mathblocks_limit_incomplete_beta_maximum_iterations() { return 100000; }");
                break;
            case "Domain.IncompleteBetaTolerance":
                InDeviceSource(new() { IncompleteBetaTolerance = 1f }, "mathblocks_limit_incomplete_beta_tolerance() { return 1.0f; }");
                break;
            // A Single series whose norm is scaled to at most 1 has no term left after the default, so the effect is in the device source.
            case "Domain.MatrixExponentialTaylorTerms":
                InDeviceSource(new() { MatrixExponentialTaylorTerms = 96 }, "mathblocks_limit_matrix_exponential_taylor_terms() { return 96; }");
                break;
            case "Domain.CubeRootNewtonSteps":
                InDeviceSource(new() { CubeRootNewtonSteps = 4 }, "mathblocks_limit_cube_root_newton_steps() { return 4; }");
                break;
            case "Domain.JacobiRotationMultiplier":
                InDeviceSource(new() { JacobiRotationMultiplier = 128 }, "128");
                Assert.NotEqual(MathBlockCudaDeviceModule.GetSourceFingerprint(MathBlockDomainOptions.Default),
                    MathBlockCudaDeviceModule.GetSourceFingerprint(new MathBlockDomainOptions { JacobiRotationMultiplier = 128 }),
                    StringComparer.Ordinal);
                break;
            case "Interchange.MaximumDocumentCharacters":
                InterchangeCharacters();
                break;
            case "Interchange.MaximumExpressionElements":
                Elements();
                break;
            case "Interchange.MaximumExpressionDepth":
                Depth();
                break;
            default:
                Assert.Fail(option);
                break;
        }
    }

    /// <summary>Verifies each limit that no caller can raise accepts its largest value and refuses the next one.</summary>
    [Theory]
    [InlineData(nameof(MathBlockDomainOptions.MaximumStateCount), 16_383)]
    [InlineData(nameof(MathBlockDomainOptions.MaximumMatrixSize), 16_383)]
    [InlineData(nameof(MathBlockDomainOptions.MaximumSubmodularSetFunctionValues), 1_073_741_824)]
    [InlineData(nameof(MathBlockDomainOptions.MaximumShapleyCoalitionValues), 1_073_741_824)]
    [InlineData(nameof(MathBlockDomainOptions.MaximumChoquetPlayerCount), 30)]
    [InlineData(nameof(MathBlockDomainOptions.MaximumMaximalMinorColumns), 30)]
    [InlineData(nameof(MathBlockDomainOptions.MaximumTotallyNonnegativeSize), 30)]
    [InlineData(nameof(MathBlockDomainOptions.MaximumExplicitSubsetSize), 26)]
    public void TheLargestValueIsAcceptedAndTheNextRefused(string option, int largest)
    {
        ArgumentException.ThrowIfNullOrEmpty(option);
        var property = typeof(MathBlockDomainOptions).GetProperty(option)!;
        var atTheLimit = new MathBlockDomainOptions();
        property.SetValue(atTheLimit, largest);
        var above = new MathBlockDomainOptions();
        property.SetValue(above, largest + 1);

        Assert.True(Evaluate(atTheLimit).IsValid);
        Assert.Equal(option, Assert.Throws<ArgumentOutOfRangeException>(() => Evaluate(above)).ParamName);
    }

    private static MathBlockValue Evaluate(MathBlockDomainOptions options) =>
        MathBlockDomainWiringTests.Operation("vector.repeat@1").Evaluate([MathBlockValue.Scalar(1f), MathBlockValue.Scalar(3f)], options);

    private static void Raised(string identity, string option)
    {
        var item = MathBlockDomainWiringTests.RaisedCases().First(candidate => string.Equals(candidate.Identity, identity, StringComparison.Ordinal));
        var property = typeof(MathBlockDomainOptions).GetProperty(option)!;
        Assert.True((int)property.GetValue(item.Other)! > (int)property.GetValue(MathBlockDomainOptions.Default)!);
        var operation = MathBlockDomainWiringTests.Operation(identity);

        Assert.False(operation.Evaluate(item.Inputs).IsValid);
        Assert.True(operation.Evaluate(item.Inputs, item.Other).IsValid);
    }

    private static void InDeviceSource(MathBlockDomainOptions raised, string text)
    {
        Assert.Contains(text, MathBlockCudaDeviceModule.GetSource(raised), StringComparison.Ordinal);
        Assert.True(Evaluate(raised).IsValid);
    }

    private static Dictionary<string, MathBlockType> NoInputs() => new(StringComparer.Ordinal);

    // A document at the default would take hundreds of megabytes: the default is compared as a number, and the option is
    // tried at the length of a small document.
    private static void InterchangeCharacters()
    {
        Assert.Equal(100_663_296, MathBlockFormulaInterchangeOptions.Default.MaximumDocumentCharacters);
        var fits = new MathBlockFormulaInterchangeOptions
        {
            InputTypes = NoInputs(),
            OutputName = "result",
            MaximumDocumentCharacters = MathMlSum.Length
        };
        var short1 = new MathBlockFormulaInterchangeOptions
        {
            InputTypes = NoInputs(),
            OutputName = "result",
            MaximumDocumentCharacters = MathMlSum.Length - 1
        };

        Assert.NotNull(MathBlockFormulaInterchange.Import(MathMlSum, fits));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(MathMlSum, short1));
    }

    private static string Sum(int terms) =>
        "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/>" + string.Concat(Enumerable.Repeat("<cn>1</cn>", terms)) + "</apply></math>";

    private static void Elements()
    {
        var defaultElements = MathBlockFormulaInterchangeOptions.Default.MaximumExpressionElements;
        var wide = Sum(defaultElements);

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            wide,
            new MathBlockFormulaInterchangeOptions { InputTypes = NoInputs(), OutputName = "result" }));
        Assert.NotNull(MathBlockFormulaInterchange.Import(
            wide,
            new MathBlockFormulaInterchangeOptions
            {
                InputTypes = NoInputs(),
                OutputName = "result",
                MaximumExpressionElements = 2 * defaultElements
            }));
    }

    private static void Depth()
    {
        var levels = MathBlockFormulaInterchangeOptions.Default.MaximumExpressionDepth + 1;
        var deep = "<math xmlns=\"http://www.w3.org/1998/Math/MathML\">" + string.Concat(Enumerable.Repeat("<apply><plus/>", levels)) +
            "<cn>1</cn>" + string.Concat(Enumerable.Repeat("<cn>1</cn></apply>", levels)) + "</math>";

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            deep,
            new MathBlockFormulaInterchangeOptions { InputTypes = NoInputs(), OutputName = "result" }));
        Assert.NotNull(MathBlockFormulaInterchange.Import(
            deep,
            new MathBlockFormulaInterchangeOptions
            {
                InputTypes = NoInputs(),
                OutputName = "result",
                MaximumExpressionDepth = 2 * levels
            }));
    }
}
