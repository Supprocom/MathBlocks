using System.Text;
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
        "Cuda.BlockSize",
        "Cuda.MaximumGridX",
        "Cuda.WindowScratchBudgetBytes",
        "Cuda.FusedMaximumBlocks",
        "Cuda.FusedBlockSize",
        "Cuda.FusedRowBlock",
        "Cuda.DeviceOrdinal",
        "Interchange.MaximumDocumentCharacters",
        "Interchange.MaximumDocumentUtf8Bytes",
        "Interchange.MaximumExpressionElements",
        "Interchange.MaximumExpressionDepth",
        "OpenMath.MaximumDocumentCharacters",
        "OpenMath.MaximumDocumentBytes"
    };

    // No value above the default is accepted: the default is the largest one.
    private static readonly string[] DefaultIsTheMaximum =
    [
        "Domain.MaximumChoquetPlayerCount",
        "OpenMath.MaximumNodes",
        "OpenMath.MaximumOutputs",
        "OpenMath.MaximumValueElements"
    ];

    /// <summary>Verifies every numeric option is in the table of raised options or has its largest value as the default.</summary>
    [Fact]
    public void EveryNumericOptionIsCovered()
    {
        var numeric = new[]
            {
                ("Domain", typeof(MathBlockDomainOptions)),
                ("Cuda", typeof(MathBlocksCudaOptions)),
                ("Interchange", typeof(MathBlockFormulaInterchangeOptions)),
                ("OpenMath", typeof(MathBlockOpenMathImportOptions))
            }
            .SelectMany(owner => owner.Item2.GetProperties()
                .Where(property => property.PropertyType == typeof(int) || property.PropertyType == typeof(long) || property.PropertyType == typeof(float))
                .Select(property => $"{owner.Item1}.{property.Name}"))
            .Order(StringComparer.Ordinal);
        var covered = ((IEnumerable<string>)RaisedOptions).Concat(DefaultIsTheMaximum).Order(StringComparer.Ordinal);

        Assert.Equal(numeric, covered);
        Assert.Equal(int.MaxValue, MathBlockOpenMathImportOptions.Default.MaximumNodes);
        Assert.Equal(int.MaxValue, MathBlockOpenMathImportOptions.Default.MaximumOutputs);
        Assert.Equal(int.MaxValue, MathBlockOpenMathImportOptions.Default.MaximumValueElements);
        Assert.Throws<ArgumentOutOfRangeException>(() => Evaluate(new MathBlockDomainOptions
        {
            MaximumChoquetPlayerCount = MathBlockDomainOptions.Default.MaximumChoquetPlayerCount + 1
        }));
    }

    /// <summary>Verifies a value above the default is accepted and has its effect; the two largest document ceilings are tried at small values.</summary>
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
                IncompleteBeta(new() { IncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Invalid, IncompleteBetaMaximumIterations = 100_000 });
                break;
            case "Domain.IncompleteBetaTolerance":
                IncompleteBeta(new() { IncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Invalid, IncompleteBetaTolerance = 1f });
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
            case "Cuda.BlockSize":
                BlockSize();
                break;
            case "Cuda.MaximumGridX":
                GridX();
                break;
            case "Cuda.WindowScratchBudgetBytes":
                ScratchBudget();
                break;
            // The next options act at a launch, which needs a device: here they pass the range checks and reach the limit catalog.
            case "Cuda.FusedMaximumBlocks":
                InLimits(new() { FusedMaximumBlocks = 8_192 }, "cuda.fused.maximum-blocks", 8_192);
                break;
            case "Cuda.FusedBlockSize":
                InLimits(new() { FusedBlockSize = 512 }, "cuda.fused.block-size", 512);
                break;
            case "Cuda.FusedRowBlock":
                InLimits(new() { FusedRowBlock = 16_384 }, "fused.row-block", 16_384);
                break;
            case "Cuda.DeviceOrdinal":
                InLimits(new() { DeviceOrdinal = 1 }, "cuda.device-ordinal", 1);
                break;
            case "Interchange.MaximumDocumentCharacters":
                InterchangeCharacters();
                break;
            case "Interchange.MaximumDocumentUtf8Bytes":
                InterchangeBytes();
                break;
            case "Interchange.MaximumExpressionElements":
                Elements();
                break;
            case "Interchange.MaximumExpressionDepth":
                Depth();
                break;
            case "OpenMath.MaximumDocumentCharacters":
                OpenMathCharacters();
                break;
            case "OpenMath.MaximumDocumentBytes":
                OpenMathBytes();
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

    // Shapes this large need more continued-fraction terms than the default allows.
    private static void IncompleteBeta(MathBlockDomainOptions raised)
    {
        var operation = MathBlockDomainWiringTests.Operation("special.regularized-incomplete-beta@1");
        MathBlockValue[] inputs = [MathBlockValue.Scalar(0.5f), MathBlockValue.Scalar(1_000_000f), MathBlockValue.Scalar(1_000_000f)];

        Assert.False(operation.Evaluate(inputs, new MathBlockDomainOptions { IncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Invalid }).IsValid);
        Assert.True(operation.Evaluate(inputs, raised).IsValid);
    }

    private static void InDeviceSource(MathBlockDomainOptions raised, string text)
    {
        Assert.Contains(text, MathBlockCudaDeviceModule.GetSource(raised), StringComparison.Ordinal);
        Assert.True(Evaluate(raised).IsValid);
    }

    private static void InLimits(MathBlocksCudaOptions raised, string limit, long value)
    {
        MathBlockCudaOptionsTests.Validate(raised);

        Assert.Equal(value, MathBlockLimits.Resolve(raised).Single(item => string.Equals(item.Name, limit, StringComparison.Ordinal)).Value);
    }

    private static void BlockSize()
    {
        var (program, inputs) = MathBlockCudaOptionsTests.WindowProgram(MathBlockCudaOptionsTests.SlidingSource, 1_000, 96);

        var launch = Assert.Single(MathBlockCudaOptionsTests.Plan(program, inputs, new MathBlocksCudaOptions { BlockSize = 256 }, enforce: true).Launches);

        Assert.Equal(256, launch.ThreadsPerBlock);
    }

    // One thread a block, so the rows ask for more blocks than the default grid has.
    private static void GridX()
    {
        var rows = MathBlocksCudaOptions.Default.MaximumGridX + 2;
        var (program, inputs) = MathBlockCudaOptionsTests.ElementwiseProgram(rows);

        var cut = Assert.Single(MathBlockCudaOptionsTests.Plan(program, inputs, new MathBlocksCudaOptions { BlockSize = 1 }, enforce: true).Launches);
        var raised = Assert.Single(MathBlockCudaOptionsTests.Plan(program, inputs, new MathBlocksCudaOptions { BlockSize = 1, MaximumGridX = rows }, enforce: true).Launches);

        Assert.Equal(MathBlocksCudaOptions.Default.MaximumGridX, cut.Blocks);
        Assert.Equal(rows, raised.Blocks);
    }

    private static void ScratchBudget()
    {
        var (program, inputs) = MathBlockCudaOptionsTests.WindowProgram(MathBlockCudaOptionsTests.SlidingSource, 10_000_000, 96);

        var cut = Assert.Single(MathBlockCudaOptionsTests.Plan(program, inputs, MathBlocksCudaOptions.Default, enforce: true).Launches);
        var raised = Assert.Single(MathBlockCudaOptionsTests.Plan(program, inputs, new MathBlocksCudaOptions { WindowScratchBudgetBytes = int.MaxValue }, enforce: true).Launches);

        Assert.Equal(nameof(MathBlocksCudaOptions.WindowScratchBudgetBytes), cut.ClampedBy);
        Assert.True(raised.Blocks > cut.Blocks);
    }

    private static Dictionary<string, MathBlockType> NoInputs() => new(StringComparer.Ordinal);

    // A document at the default would take hundreds of megabytes: the default is compared as a number, and the option is
    // tried at the length of a small document.
    private static void InterchangeCharacters()
    {
        Assert.Equal(100_663_296, MathBlockFormulaInterchangeOptions.Default.MaximumDocumentCharacters);
        var fits = new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = MathMlSum.Length };
        var short1 = new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = MathMlSum.Length - 1 };

        Assert.NotNull(MathBlockFormulaInterchange.Import(MathMlSum, MathBlockFormulaFormat.ContentMathMl, NoInputs(), "result", fits));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(MathMlSum, MathBlockFormulaFormat.ContentMathMl, NoInputs(), "result", short1));
    }

    private static void InterchangeBytes()
    {
        Assert.Equal(301_989_891, MathBlockFormulaInterchangeOptions.Default.MaximumDocumentUtf8Bytes);
        var bytes = Encoding.UTF8.GetBytes(MathMlSum);
        var fits = new MathBlockFormulaInterchangeOptions { MaximumDocumentUtf8Bytes = bytes.Length };
        var short1 = new MathBlockFormulaInterchangeOptions { MaximumDocumentUtf8Bytes = bytes.Length - 1 };

        Assert.NotNull(MathBlockFormulaInterchange.ImportUtf8(bytes, MathBlockFormulaFormat.ContentMathMl, NoInputs(), "result", fits));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.ImportUtf8(bytes, MathBlockFormulaFormat.ContentMathMl, NoInputs(), "result", short1));
    }

    private static string Sum(int terms) =>
        "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/>" + string.Concat(Enumerable.Repeat("<cn>1</cn>", terms)) + "</apply></math>";

    private static void Elements()
    {
        var wide = Sum(MathBlockFormulaInterchange.MaximumExpressionElements);

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(wide, MathBlockFormulaFormat.ContentMathMl, NoInputs(), "result"));
        Assert.NotNull(MathBlockFormulaInterchange.Import(wide, MathBlockFormulaFormat.ContentMathMl, NoInputs(), "result",
            new MathBlockFormulaInterchangeOptions { MaximumExpressionElements = 2 * MathBlockFormulaInterchange.MaximumExpressionElements }));
    }

    private static void Depth()
    {
        var levels = MathBlockFormulaInterchange.MaximumExpressionDepth + 1;
        var deep = "<math xmlns=\"http://www.w3.org/1998/Math/MathML\">" + string.Concat(Enumerable.Repeat("<apply><plus/>", levels)) +
            "<cn>1</cn>" + string.Concat(Enumerable.Repeat("<cn>1</cn></apply>", levels)) + "</math>";

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(deep, MathBlockFormulaFormat.ContentMathMl, NoInputs(), "result"));
        Assert.NotNull(MathBlockFormulaInterchange.Import(deep, MathBlockFormulaFormat.ContentMathMl, NoInputs(), "result",
            new MathBlockFormulaInterchangeOptions { MaximumExpressionDepth = 2 * levels }));
    }

    private static string OpenMathDocument()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var constant = builder.Constant(MathBlockValue.Scalar(1f));
        return MathBlockOpenMath.Export(builder.Output("value", constant).Build());
    }

    private static void OpenMathCharacters()
    {
        var padded = OpenMathDocument() + new string(' ', MathBlockOpenMath.MaximumDocumentCharacters);

        Assert.Throws<FormatException>(() => MathBlockOpenMath.Import(padded));
        Assert.NotNull(MathBlockOpenMath.Import(padded, new MathBlockOpenMathImportOptions { MaximumDocumentCharacters = padded.Length }));
    }

    private static void OpenMathBytes()
    {
        var bytes = new byte[MathBlockOpenMath.MaximumDocumentUtf8Bytes + 1];
        bytes.AsSpan().Fill((byte)' ');
        Encoding.UTF8.GetBytes(OpenMathDocument(), bytes);
        var characters = new MathBlockOpenMathImportOptions { MaximumDocumentCharacters = bytes.Length };

        Assert.Throws<FormatException>(() => MathBlockOpenMath.ImportUtf8(bytes, characters));
        Assert.NotNull(MathBlockOpenMath.ImportUtf8(bytes,
            new MathBlockOpenMathImportOptions { MaximumDocumentCharacters = bytes.Length, MaximumDocumentBytes = bytes.Length }));
    }
}
