using System.Globalization;
using System.Text.RegularExpressions;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the working memory of every operation of the catalog: the cases of the size rule name their operations, and on the card every
/// operation that plans scratch runs with exactly what it needs, refuses less and writes nothing behind it.
/// </summary>
public sealed partial class MathBlockScratchRuleTests
{
    private const int GuardBytes = 64;

    private const string MemoryMessage = "bytes of working memory";

    private const string CapacityMessage = "does not fit its planned capacity";

    /// <summary>Verifies each opcode of the size rule has the comment that names its operation, with the family and opcode of the device module.</summary>
    [Fact]
    public void TheSizeRuleNamesTheOperationOfEveryOpcode()
    {
        var source = File.ReadAllText(Path.Combine(
            RepositoryRoot.Find(), "Supprocom.MathBlocks", "Core", "Scratch", "MathBlockScratchRequirement.cs"));
        var lines = source.ReplaceLineEndings("\n").Split('\n');
        var enums = ParseEnums(lines);
        var families = enums["Family"];
        var family = -1;
        string? opcodeEnumName = null;
        Dictionary<string, int>? opcodeEnum = null;
        var named = new List<int>();
        var tested = new List<int>();
        var checkedOpcodes = 0;
        foreach (var rawLine in lines)
        {
            var line = rawLine.Trim();
            if (tested.Count > 0 && !line.StartsWith("case ", StringComparison.Ordinal))
            {
                Assert.Equal(tested, named);
                checkedOpcodes += tested.Count;
                tested.Clear();
                named.Clear();
            }

            if (OpcodeSwitch().Match(line) is { Success: true } opcodeSwitch)
            {
                var familyName = opcodeSwitch.Groups["family"].Value;
                family = families[familyName];
                opcodeEnumName = familyName + "Opcode";
                opcodeEnum = enums[opcodeEnumName];
            }
            else if (NameComment().Match(line) is { Success: true } name)
            {
                var contract = MathBlockCudaDeviceModule.GetOperation(name.Groups["identity"].Value);
                var opcode = int.Parse(name.Groups["opcode"].Value, CultureInfo.InvariantCulture);
                Assert.Equal((family, opcode), ((int)contract.Family, contract.Opcode));
                named.Add(opcode);
            }
            else if (OpcodeCase().Match(line) is { Success: true } opcodeCase)
            {
                Assert.Equal(opcodeEnumName, opcodeCase.Groups["enum"].Value);
                Assert.NotNull(opcodeEnum);
                tested.Add(opcodeEnum[opcodeCase.Groups["member"].Value]);
            }
        }

        Assert.NotEqual(0, checkedOpcodes);
        Assert.Empty(tested);
        Assert.Empty(named);
    }

    /// <summary>
    /// Verifies every operation that plans scratch for the sample inputs of its performance case runs with that scratch and refuses it less one
    /// byte.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAEveryOperationRunsWithTheScratchItPlansAndRefusesOneByteLess()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var checkedOperations = 0;
        foreach (var (identity, program, sample) in OperationsThatPlanScratch())
        {
            checkedOperations++;
            try
            {
                if (MathBlockCudaHarness.Run(program, Named(sample), scratchGuardBytes: GuardBytes).NodesThatWrotePastTheirScratch.Count != 0)
                    failures.Add($"{identity}: a guard changed with the planned scratch");
            }
            catch (InvalidOperationException exception)
            {
                failures.Add($"{identity}: {exception.Message}");
            }

            ExpectRefusal(
                identity,
                () => MathBlockCudaHarness.Run(program, Named(sample), scratchGuardBytes: GuardBytes, scratchShortBytes: 1),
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
            var operation = MathBlockCatalog.Standard.Operations.Single(item => string.Equals(item.Identity, identity, StringComparison.Ordinal));
            var seen = new HashSet<string>(StringComparer.Ordinal);
            foreach (var inputs in MathBlockInvalidStateTests.Variants(operation))
            {
                var sizes = string.Join(' ', inputs.Select(SizeOf));
                if (seen.Contains(sizes) || !inputs.All(input => input.IsValid))
                    continue;
                MathBlockProgram program;
                try
                {
                    program = ProgramOf(operation, inputs);
                }
                catch (Exception exception) when (exception is InvalidOperationException or ArgumentException)
                {
                    continue;
                }

                if (operation.Evaluate(inputs).IsValid)
                    continue;
                _ = seen.Add(sizes);
                // A size that is not a nonnegative integer is refused by the planner itself, before anything is launched.
                if (ExpectInvalid(identity, program, inputs, failures))
                    launches++;
            }
        }

        Assert.NotEqual(0, launches);
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies one input with each kind of wrong parameter, and one row above the largest subset size, gives an invalid value as CoreCLR does and
    /// no exception.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAEachWrongParameterGivesAnInvalidValue()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var size = MathBlockDomainOptions.Default.MaximumExplicitSubsetSize + 1;
        var large = MathBlockValue.Matrix(new MathBlockMatrix(size, size, new float[size * size]));
        var three = MathBlockValue.Vector([1f, 2f, 3f]);
        var emptyNonSquare = MathBlockCatalog.Standard.Get("matrix.outer-product").Evaluate([three, MathBlockValue.Vector([])]);
        var pair = MathBlockValue.Vector([1f, 2f]);
        var two = MathBlockValue.Scalar(2f);
        (string Identity, MathBlockValue[] Inputs)[] cases =
        [
            ("vector.quantile@1", [three, MathBlockValue.Scalar(1.5f)]),
            ("sequence.rolling-maximum@1", [three, MathBlockValue.Scalar(0f)]),
            ("sequence.rolling-maximum@1", [three, MathBlockValue.Scalar(4f)]),
            ("sequence.rolling-minimum@1", [three, MathBlockValue.Scalar(0f)]),
            ("sequence.rolling-minimum@1", [three, MathBlockValue.Scalar(4f)]),
            ("matrix.schur-complement@1", [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [2f, 0f, 0f, 2f])), two]),
            ("information.conditional-mutual-information@1", [MathBlockValue.Vector([0.25f, 0.25f, 0.25f, 0.25f]), two, two, two]),
            ("graph.undirected-shortest-paths@1",
                [MathBlockValue.Graph(new MathBlockGraph(3, [new MathBlockGraphEdge(0, 1, 1f)])), MathBlockValue.Scalar(3f)]),
            ("polynomial.elementary-symmetric@1", [three, MathBlockValue.Scalar(4f)]),
            ("transport.uniform-wasserstein@1", [pair, pair, MathBlockValue.Scalar(0.5f)]),
            ("matrix.principal-minors@1", [large]),
            ("combinatorics.nonempty-subset-sums@1", [MathBlockValue.Vector(new float[size])]),
            ("transport.minimum-assignment@2", [emptyNonSquare])
        ];

        var failures = new List<string>();
        foreach (var (identity, inputs) in cases)
        {
            var operation = MathBlockCatalog.Standard.Operations.Single(item => string.Equals(item.Identity, identity, StringComparison.Ordinal));
            Assert.False(operation.Evaluate(inputs).IsValid, $"{identity}: valid on CoreCLR");
            Assert.True(ExpectInvalid(identity, ProgramOf(operation, inputs), inputs, failures), $"{identity}: not launched");
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    private static MathBlockProgram ProgramOf(MathBlockOperation operation, MathBlockValue[] inputs)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        return builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
    }

    // Runs refused inputs on the card and records any difference from an invalid value; false when the planner refuses a size before the launch.
    private static bool ExpectInvalid(string identity, MathBlockProgram program, MathBlockValue[] inputs, List<string> failures)
    {
        var sizes = string.Join(' ', inputs.Select(SizeOf));
        try
        {
            var run = MathBlockCudaHarness.Run(program, Named(inputs), scratchGuardBytes: GuardBytes);
            if (run.Outputs["result"].IsValid)
                failures.Add($"{identity} ({sizes}): valid on CUDA");
            if (run.NodesThatWrotePastTheirScratch.Count != 0)
                failures.Add($"{identity} ({sizes}): a guard changed");
        }
        catch (InvalidOperationException exception) when (exception.Message.Contains("is not a nonnegative integer", StringComparison.Ordinal))
        {
            return false;
        }
        catch (InvalidOperationException exception)
        {
            failures.Add($"{identity} ({sizes}): {exception.Message}");
        }

        return true;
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
            if (!supported.Contains(operation.Identity))
                continue;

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

    private static Dictionary<string, Dictionary<string, int>> ParseEnums(string[] lines)
    {
        var enums = new Dictionary<string, Dictionary<string, int>>(StringComparer.Ordinal);
        Dictionary<string, int>? current = null;
        foreach (var rawLine in lines)
        {
            var line = rawLine.Trim();
            if (EnumHeader().Match(line) is { Success: true } header)
            {
                current = new Dictionary<string, int>(StringComparer.Ordinal);
                enums.Add(header.Groups["name"].Value, current);
            }
            else if (current is not null)
            {
                if (string.Equals(line, "}", StringComparison.Ordinal))
                {
                    current = null;
                }
                else if (EnumMember().Match(line) is { Success: true } member)
                {
                    current.Add(member.Groups["name"].Value, int.Parse(member.Groups["value"].Value, CultureInfo.InvariantCulture));
                }
            }
        }

        return enums;
    }

    [GeneratedRegex(@"^private enum (?<name>[A-Za-z]+)$", RegexOptions.ExplicitCapture, matchTimeoutMilliseconds: 5000)]
    private static partial Regex EnumHeader();

    [GeneratedRegex(@"^(?<name>[A-Za-z0-9]+) = (?<value>\d+),?$", RegexOptions.ExplicitCapture, matchTimeoutMilliseconds: 5000)]
    private static partial Regex EnumMember();

    [GeneratedRegex(@"^switch \(\((?<family>[A-Za-z]+)Opcode\)opcode\)$", RegexOptions.ExplicitCapture, matchTimeoutMilliseconds: 5000)]
    private static partial Regex OpcodeSwitch();

    [GeneratedRegex(@"^// (?<opcode>\d+) (?<identity>[a-z0-9.-]+@\d+)$", RegexOptions.ExplicitCapture, matchTimeoutMilliseconds: 5000)]
    private static partial Regex NameComment();

    [GeneratedRegex(@"^case (?<enum>[A-Za-z]+Opcode)\.(?<member>[A-Za-z0-9]+):$", RegexOptions.ExplicitCapture, matchTimeoutMilliseconds: 5000)]
    private static partial Regex OpcodeCase();
}
