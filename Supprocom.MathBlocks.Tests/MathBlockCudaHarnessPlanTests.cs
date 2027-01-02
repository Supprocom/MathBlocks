using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the test harness without a device: the options it compiles with, its kernel, and the arena it lays out.</summary>
public sealed class MathBlockCudaHarnessPlanTests
{
    /// <summary>Verifies the public list is the options that the equality of bits depends on, and the harness compiles with exactly them.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheHarnessCompilesWithThePublicCompileOptions()
    {
        Assert.Equal(["--fmad=false", "--prec-div=true", "--prec-sqrt=true"], MathBlockCudaDeviceModule.CompileOptions);
        Assert.Equal(
            ["--gpu-architecture=compute_80", "--fmad=false", "--prec-div=true", "--prec-sqrt=true"],
            MathBlockCudaTestPtx.Options("compute_80"));
    }

    /// <summary>Verifies the one kernel of every program compiles after the device module, with NVRTC and no device.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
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
