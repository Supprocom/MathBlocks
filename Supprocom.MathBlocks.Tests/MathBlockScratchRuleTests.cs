using System.Globalization;
using System.Text.RegularExpressions;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the size rule of the working memory covers every operation of the catalog: its cases name their operations, and on the card every
/// operation that plans scratch refuses less than it needs and writes nothing behind it.
/// </summary>
public sealed partial class MathBlockScratchRuleTests
{
    private const int GuardBytes = 64;

    private const int ShortBytes = 8;

    private const string MemoryMessage = "bytes of working memory";

    private const string CapacityMessage = "does not fit its planned capacity";

    // Left out, by the start of the identity: the window forms and the two rolling order statistics.
    private static readonly string[] SizedElsewhere = ["window", "sequence.rolling-median@", "sequence.rolling-quantile@"];

    /// <summary>Verifies each opcode of the size rule has the comment that names its operation, with the family and opcode of the device module.</summary>
    [Fact]
    public void TheSizeRuleNamesTheOperationOfEveryOpcode()
    {
        var source = File.ReadAllText(Path.Combine(
            RepositoryRoot.Find(), "Supprocom.MathBlocks", "Core", "Scratch", "MathBlockScratchRequirement.cs"));
        var family = -1;
        var named = new List<int>();
        var checkedOpcodes = 0;
        foreach (var line in source.ReplaceLineEndings("\n").Split('\n').Select(line => line.Trim()))
        {
            if (FamilyCase().Match(line) is { Success: true } familyCase)
            {
                family = int.Parse(familyCase.Groups[1].Value, CultureInfo.InvariantCulture);
            }
            else if (NameComment().Match(line) is { Success: true } name)
            {
                var contract = MathBlockCudaDeviceModule.GetOperation(name.Groups[2].Value);
                var opcode = int.Parse(name.Groups[1].Value, CultureInfo.InvariantCulture);
                Assert.Equal((family, opcode), ((int)contract.Family, contract.Opcode));
                named.Add(opcode);
            }
            else if (line.StartsWith("if (opcode", StringComparison.Ordinal))
            {
                var tested = OpcodeCase().Matches(line).Select(match => int.Parse(match.Groups[1].Value, CultureInfo.InvariantCulture)).ToArray();
                Assert.Equal(tested, named);
                checkedOpcodes += tested.Length;
                named.Clear();
            }
        }

        Assert.NotEqual(0, checkedOpcodes);
        Assert.Empty(named);
    }

    /// <summary>Verifies every operation that plans scratch for the sample inputs of its performance case refuses that scratch less 8 bytes.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAEveryOperationRefusesLessScratchThanItPlans()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var checkedOperations = 0;
        foreach (var (identity, program, sample) in OperationsThatPlanScratch())
        {
            checkedOperations++;
            ExpectRefusal(
                identity,
                () => MathBlockCudaHarness.Run(program, Named(sample), scratchGuardBytes: GuardBytes, scratchShortBytes: ShortBytes),
                failures,
                MemoryMessage);
        }

        Assert.NotEqual(0, checkedOperations);
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies every operation that plans scratch and whose inputs that are not single values are vectors and matrices refuses inputs of twice
    /// the size in the planned slots.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAEveryOperationRefusesLargerInputsThanItPlans()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var checkedOperations = 0;
        foreach (var (identity, program, sample) in OperationsThatPlanScratch())
        {
            var lists = sample
                .Where(input => input.Type.Kind is not (MathBlockValueKind.Scalar or MathBlockValueKind.Boolean or MathBlockValueKind.Complex))
                .ToArray();
            if (lists.Length == 0 || !lists.All(input => input.Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector or
                    MathBlockValueKind.ComplexVector or MathBlockValueKind.Matrix))
            {
                continue;
            }

            checkedOperations++;
            var larger = Named(sample.Select(Doubled).ToArray());
            ExpectRefusal(
                identity,
                () => MathBlockCudaHarness.Run(program, larger, scratchGuardBytes: GuardBytes, planInputs: Named(sample)),
                failures,
                MemoryMessage,
                CapacityMessage);
        }

        Assert.NotEqual(0, checkedOperations);
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies every operation that plans scratch, planned and launched with inputs its rules refuse, gives an invalid value as CoreCLR does and
    /// no exception. The inputs are those of the out-of-domain variants, one for each combination of sizes and single values.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAEveryOperationWithScratchGivesRefusedInputsAnInvalidValue()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var launches = 0;
        foreach (var (identity, _, _) in OperationsThatPlanScratch())
        {
            var operation = MathBlockCatalog.Standard.Operations.Single(item => item.Identity == identity);
            var variants = MathBlockInvalidStateTests.Variants(operation);
            // One row above the largest subset size, which the assignment refuses.
            if (identity == "transport.minimum-assignment@1")
            {
                var size = MathBlockDomainOptions.Default.MaximumExplicitSubsetSize + 1;
                variants = variants.Prepend([MathBlockValue.Matrix(new MathBlockMatrix(size, size, new float[size * size]))]);
            }

            var seen = new HashSet<string>(StringComparer.Ordinal);
            foreach (var inputs in variants)
            {
                var sizes = string.Join(' ', inputs.Select(SizeOf));
                if (seen.Contains(sizes) || !inputs.All(input => input.IsValid))
                    continue;
                MathBlockProgram program;
                try
                {
                    var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
                    var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
                    program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
                }
                catch (Exception exception) when (exception is InvalidOperationException or ArgumentException)
                {
                    continue;
                }

                if (operation.Evaluate(inputs).IsValid)
                    continue;
                _ = seen.Add(sizes);
                launches++;
                try
                {
                    var run = MathBlockCudaHarness.Run(program, Named(inputs), scratchGuardBytes: GuardBytes);
                    if (run.Outputs["result"].IsValid)
                        failures.Add($"{identity} ({sizes}): valid on CUDA");
                    if (run.NodesThatWrotePastTheirScratch.Count != 0)
                        failures.Add($"{identity} ({sizes}): a guard changed");
                }
                // A size that is not a nonnegative integer is refused by the planner itself, before anything is launched.
                catch (InvalidOperationException exception) when (!exception.Message.Contains("is not a nonnegative integer", StringComparison.Ordinal))
                {
                    failures.Add($"{identity} ({sizes}): {exception.Message}");
                }
                catch (InvalidOperationException)
                {
                    launches--;
                }
            }
        }

        Assert.NotEqual(0, launches);
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    // The size of a list or a matrix, or the single value itself.
    private static string SizeOf(MathBlockValue value) => !value.IsValid ? "invalid" : value.Type.Kind switch
    {
        MathBlockValueKind.Scalar => value.AsScalar().ToString("R", CultureInfo.InvariantCulture),
        MathBlockValueKind.Vector => $"{value.AsVector().Count}",
        MathBlockValueKind.BooleanVector => $"{value.AsBooleanVector().Count}",
        MathBlockValueKind.ComplexVector => $"{value.AsComplexVector().Count}",
        MathBlockValueKind.Matrix => $"{value.AsMatrix().Rows}x{value.AsMatrix().Columns}",
        MathBlockValueKind.PointSet => $"{value.AsPointSet().Count}",
        MathBlockValueKind.Graph => $"{value.AsGraph().VertexCount}/{value.AsGraph().Count}",
        _ => value.Type.Kind.ToString()
    };

    private static IEnumerable<(string Identity, MathBlockProgram Program, MathBlockValue[] Sample)> OperationsThatPlanScratch()
    {
        var supported = MathBlockCudaDeviceModule.Operations.Select(contract => contract.Identity).ToHashSet(StringComparer.Ordinal);
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            if (!supported.Contains(operation.Identity) ||
                SizedElsewhere.Any(start => operation.Identity.StartsWith(start, StringComparison.Ordinal)))
            {
                continue;
            }

            var sample = operation.PerformanceCase.Inputs.ToArray();
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var nodes = sample.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
            var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
            var layout = MathBlockCudaHarness.Plan(
                program, Named(sample), MathBlockDomainOptions.Default, MathBlockCudaDeviceModule.DispatcherBlockSize);
            if (layout.ScratchBytes.Max() > 0)
                yield return (operation.Identity, program, sample);
        }
    }

    // The launch throws one of the messages, and no guard behind a scratch has changed.
    private static void ExpectRefusal(string identity, Func<MathBlockCudaHarnessResult> launch, List<string> failures, params string[] messages)
    {
        try
        {
            _ = launch();
            failures.Add($"{identity}: no exception");
        }
        catch (InvalidOperationException exception) when (messages.Any(message => exception.Message.Contains(message, StringComparison.Ordinal)))
        {
            if (exception.Data[nameof(MathBlockCudaHarnessResult.NodesThatWrotePastTheirScratch)] is not List<int> { Count: 0 })
                failures.Add($"{identity}: a guard changed");
        }
    }

    private static Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs) =>
        inputs.Select((input, index) => (Name: $"input-{index}", Input: input))
            .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);

    // A vector of twice the length, or a matrix of twice the rows and columns, with the values repeated; a single value as it is.
    private static MathBlockValue Doubled(MathBlockValue value)
    {
        var unit = value.Type.Unit;
        switch (value.Type.Kind)
        {
            case MathBlockValueKind.Vector:
                var numbers = value.AsVector().ToArray();
                return MathBlockValue.Vector([.. numbers, .. numbers], unit);
            case MathBlockValueKind.BooleanVector:
                var flags = value.AsBooleanVector().ToArray();
                return MathBlockValue.BooleanVector([.. flags, .. flags]);
            case MathBlockValueKind.ComplexVector:
                var complex = value.AsComplexVector().ToArray();
                return MathBlockValue.ComplexVector([.. complex, .. complex], unit);
            case MathBlockValueKind.Matrix:
                var matrix = value.AsMatrix();
                var cells = new float[4 * matrix.Rows * matrix.Columns];
                for (var index = 0; index < cells.Length; index++)
                {
                    var row = index / (2 * matrix.Columns);
                    var column = index % (2 * matrix.Columns);
                    cells[index] = matrix[row % matrix.Rows, column % matrix.Columns];
                }

                return MathBlockValue.Matrix(new MathBlockMatrix(2 * matrix.Rows, 2 * matrix.Columns, cells), unit);
            default:
                return value;
        }
    }

    [GeneratedRegex(@"^if \(family == (\d+)\)")]
    private static partial Regex FamilyCase();

    [GeneratedRegex(@"^// (\d+) ([a-z0-9.-]+@\d+)$")]
    private static partial Regex NameComment();

    [GeneratedRegex(@"opcode == (\d+)")]
    private static partial Regex OpcodeCase();
}
