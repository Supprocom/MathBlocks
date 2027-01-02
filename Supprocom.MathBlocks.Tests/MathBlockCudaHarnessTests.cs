using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the test harness without a device: the options it compiles with, its kernel, and the arena it lays out.</summary>
public sealed class MathBlockCudaHarnessPlanTests
{
    /// <summary>Verifies the public list is the options that the equality of bits depends on, and the harness compiles with exactly them.</summary>
    [Fact]
    public void TheHarnessCompilesWithThePublicCompileOptions()
    {
        Assert.Equal(["--fmad=false", "--prec-div=true", "--prec-sqrt=true"], MathBlockCudaDeviceModule.CompileOptions);
        Assert.Equal(
            ["--gpu-architecture=compute_80", "--fmad=false", "--prec-div=true", "--prec-sqrt=true"],
            MathBlockCudaTestPtx.Options("compute_80"));
    }

    /// <summary>Verifies the one kernel of every program compiles after the device module, with NVRTC and no device.</summary>
    [Fact]
    public void TheProgramKernelCompiles() =>
        Assert.NotEmpty(MathBlockCudaTestPtx.CompileFor(
            MathBlockCudaHarness.KernelSource, "mathblocks-test-program.cu", MathBlockDomainOptions.Default, "compute_80"));

    /// <summary>Verifies every operation fits a step of the kernel.</summary>
    [Fact]
    public void EveryOperationFitsAStep() =>
        Assert.All(
            MathBlockCudaDeviceModule.Operations,
            operation => Assert.InRange(operation.Arity, 0, MathBlockCudaHarness.MaximumInputs));

    /// <summary>Verifies a program of two nodes gets one step per node, in order, and payloads that do not overlap.</summary>
    [Fact]
    public void AProgramIsLaidOutNodeByNode()
    {
        var program = MathBlockCudaHarnessDeviceTests.Chain();
        var inputs = MathBlockCudaHarnessDeviceTests.ChainInputs();

        var layout = MathBlockCudaHarness.Plan(program, inputs, MathBlockDomainOptions.Default, MathBlockCudaDeviceModule.DispatcherBlockSize);

        Assert.Equal(2, layout.StepCount);
        var add = MathBlockCudaDeviceModule.GetOperation("vector.add@1");
        var sum = MathBlockCudaDeviceModule.GetOperation("vector.sum@1");
        int[] steps = [(int)add.Family, add.Opcode, 2, 2, 0, 1, (int)sum.Family, sum.Opcode, 1, 3, 2];
        Assert.Equal(steps, layout.Steps);
        var payloads = layout.PayloadOffsets.Where(offset => offset >= 0).ToArray();
        Assert.Equal(3, payloads.Length);
        int[] ascending = [.. payloads.Order().Distinct()];
        Assert.Equal(ascending, payloads);
        Assert.All(layout.ScratchOffsets.Where(offset => offset >= 0), offset => Assert.True(offset >= layout.DataBytes));
    }
}

/// <summary>Verifies programs run through the harness give the CoreCLR bits: vector operations, chained.</summary>
[Trait("Category", "CudaDevice")]
public sealed class MathBlockCudaHarnessDeviceTests
{
    private static readonly Dictionary<string, (string Identity, Func<MathBlockValue[]> Inputs)> Cases = new(StringComparer.Ordinal)
    {
        ["add"] = ("vector.add@1", () => [Vector(1f, 2.5f, -3f), Vector(0.25f, -4f, 1e20f)]),
        ["multiply"] = ("vector.multiply@1", () => [Vector(1.5f, -2f, 0f), Vector(3f, 7f, -1f)]),
        ["absolute"] = ("vector.absolute@1", () => [Vector(-1.5f, 0f, -0f, 2f)]),
        ["square-root"] = ("vector.square-root@1", () => [Vector(0f, 2f, 9f)]),
        ["square-root-of-a-negative"] = ("vector.square-root@1", () => [Vector(4f, -1f)]),
        ["sum"] = ("vector.sum@1", () => [Vector(1e20f, 1f, -1e20f, 3f)]),
        ["mean"] = ("vector.mean@1", () => [Vector(0.1f, 0.2f, 0.3f, 0.4f, 0.5f)]),
        ["sort"] = ("vector.sort@1", () => [Vector(3f, -1f, 2f, -0f, 0f)])
    };

    /// <summary>Gets the case names.</summary>
    public static TheoryData<string> CaseNames => [.. Cases.Keys.Order(StringComparer.Ordinal)];

    /// <summary>Verifies one operation gives the CoreCLR result.</summary>
    [Theory]
    [MemberData(nameof(CaseNames))]
    public void CUDADeviceHarnessGivesTheCoreCLRResult(string name)
    {
        ArgumentException.ThrowIfNullOrEmpty(name);
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var (identity, create) = Cases[name];
        var values = create();
        var operation = MathBlockCudaDeviceModule.GetOperation(identity);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var nodes = new int[values.Length];
        for (var index = 0; index < values.Length; index++)
        {
            var input = string.Create(System.Globalization.CultureInfo.InvariantCulture, $"input{index}");
            inputs.Add(input, values[index]);
            nodes[index] = builder.Input(input, values[index].Type);
        }

        var program = builder.Output("output", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();

        AssertSame(program.Evaluate(inputs)["output"], MathBlockCudaHarness.Execute(program, inputs)["output"]);
    }

    /// <summary>Verifies a node that reads the result of another node on the card.</summary>
    [Fact]
    public void CUDADeviceHarnessRunsTheNodesInOrder()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var program = Chain();
        var inputs = ChainInputs();

        var result = MathBlockCudaHarness.Run(program, inputs);

        AssertSame(program.Evaluate(inputs)["output"], result.Outputs["output"]);
        Assert.Empty(result.NonConvergedEvaluations);
    }

    internal static MathBlockProgram Chain()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input("left", MathBlockType.Vector());
        var right = builder.Input("right", MathBlockType.Vector());
        var sum = builder.Apply("vector.add", 1, left, right);
        return builder.Output("output", builder.Apply("vector.sum", 1, sum)).Build();
    }

    internal static Dictionary<string, MathBlockValue> ChainInputs() => new(StringComparer.Ordinal)
    {
        ["left"] = Vector(1f, 2f, 3f, 1e20f),
        ["right"] = Vector(0.5f, 0.25f, -3f, -1e20f)
    };

    private static void AssertSame(MathBlockValue expected, MathBlockValue actual)
    {
        Assert.Equal(expected.IsValid, actual.IsValid);
        Assert.Equal(expected.Type, actual.Type);
        if (!expected.IsValid)
            return;
        if (expected.Type.Kind == MathBlockValueKind.Scalar)
        {
            Assert.Equal(BitConverter.SingleToInt32Bits(expected.AsScalar()), BitConverter.SingleToInt32Bits(actual.AsScalar()));
            return;
        }

        Assert.Equal(
            expected.AsVector().Select(BitConverter.SingleToInt32Bits).ToArray(),
            actual.AsVector().Select(BitConverter.SingleToInt32Bits).ToArray());
    }

    private static MathBlockValue Vector(params float[] values) => MathBlockValue.Vector(values);
}
