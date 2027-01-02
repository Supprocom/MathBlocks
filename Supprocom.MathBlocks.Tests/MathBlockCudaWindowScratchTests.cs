using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies every window operation works inside the <c>ScratchBytes</c> that <c>PlanCUDA</c> plans.</summary>
public sealed class MathBlockCudaWindowScratchTests
{
    // More rows than threads in the block, so that every thread of it, the last one too, evaluates rows.
    private const int Rows = 1_024;
    private const int Width = 17;
    private const int GuardBytes = 4_096;

    /// <summary>Gets every window operation.</summary>
    public static TheoryData<string> Identities =>
    [
        .. MathBlockCudaDeviceModule.Operations
            .Where(contract => contract.Family == MathBlockCudaOperationFamily.Window)
            .Select(contract => contract.Identity)
            .Order(StringComparer.Ordinal)
    ];

    /// <summary>Verifies the inputs of the card test give a valid result, so the kernel computes rows. Needs no device.</summary>
    [Theory]
    [MemberData(nameof(Identities))]
    public void TheInputsGiveAValidResult(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var (program, inputs) = Case(identity);

        var result = program.Evaluate(inputs)["output"];

        Assert.True(result.IsValid, result.InvalidReason);
    }

    /// <summary>Verifies the bytes right behind the planned scratch are unchanged after the run.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(Identities))]
    public void CUDADeviceWindowStaysInsideThePlannedScratch(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var (program, inputs) = Case(identity);

        var result = MathBlockCudaHarness.Run(program, inputs, scratchGuardBytes: GuardBytes);

        Assert.Empty(result.NodesThatWrotePastTheirScratch);
        var expected = program.Evaluate(inputs)["output"];
        Assert.Equal(Bits(expected), Bits(result.Outputs["output"]));
    }

    private static int[] Bits(MathBlockValue value)
    {
        Assert.True(value.IsValid, value.InvalidReason);
        return value.Type.Kind == MathBlockValueKind.BooleanVector
            ? value.AsBooleanVector().Select(flag => flag ? 1 : 0).ToArray()
            : value.AsVector().Select(BitConverter.SingleToInt32Bits).ToArray();
    }

    // The regression inputs of the operation, with every series of the given length and the window width set.
    internal static (MathBlockProgram Program, Dictionary<string, MathBlockValue> Inputs) Case(string identity, int rows = Rows, int width = Width)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var sample = contract.RegressionCases[0].Inputs;
        var sibling = contract.Opcode % 2 != 0;
        var masked = identity.StartsWith("window-masked", StringComparison.Ordinal);
        var widthInput = sample.Count - (masked ? (sibling ? 2 : 3) : (sibling ? 1 : 2));
        var random = new Random(41);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var nodes = new int[sample.Count];
        for (var index = 0; index < sample.Count; index++)
        {
            var value = sample[index].Type.Kind switch
            {
                MathBlockValueKind.Vector => MathBlockValue.Vector(
                    Enumerable.Range(0, rows).Select(_ => 0.25f + random.NextSingle()).ToArray(), sample[index].Type.Unit),
                // A presence flag is true in every row; a flag series of a source takes both values.
                MathBlockValueKind.BooleanVector => MathBlockValue.BooleanVector(
                    Enumerable.Range(0, rows).Select(row => masked || row % 3 != 0).ToArray()),
                _ => index == widthInput ? MathBlockValue.Scalar((float)width, sample[index].Type.Unit) : sample[index]
            };
            var name = string.Create(System.Globalization.CultureInfo.InvariantCulture, $"input{index}");
            inputs.Add(name, value);
            nodes[index] = builder.Input(name, value.Type);
        }

        return (builder.Output("output", builder.Apply(contract.Identifier, contract.Version, nodes)).Build(), inputs);
    }
}
