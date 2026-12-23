using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The composed source holds one device constant, mathblocks_abi_version, whose value is the ABI version. An application looks the symbol up in its loaded
/// module with the driver before the first launch and compares the value with <see cref="MathBlockCudaDeviceModule.AbiVersion"/>.
/// </summary>
public sealed class MathBlockAbiVersionSymbolTests
{
    // The consumer kernel never touches the symbol: the constant is in the module because the composed source defines it.
    private const string Kernel = """
        extern "C" __global__ void unrelated_kernel(float* output) { output[0] = 1.0f; }
        """;

    /// <summary>Verifies the composed source defines the symbol once, with the ABI version as its value, and the library names it.</summary>
    [Fact]
    public void TheComposedSourceHoldsTheAbiVersionConstantOnce()
    {
        Assert.Equal("mathblocks_abi_version", MathBlockCudaDeviceModule.AbiVersionSymbol);
        var definition = $"extern \"C\" __constant__ int {MathBlockCudaDeviceModule.AbiVersionSymbol} = {MathBlockCudaDeviceModule.AbiVersion};";
        var source = MathBlockCudaDeviceModule.ComposeSource(Kernel);
        Assert.Equal(1, CountOf(source, definition));
        Assert.Equal(1, CountOf(source, MathBlockCudaDeviceModule.AbiVersionSymbol + " ="));
        Assert.Equal(4, MathBlockCudaDeviceModule.AbiVersion);
    }

    /// <summary>Verifies the driver finds the symbol in a module whose kernels never use it, with the ABI version as its value, and no other name.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDriverFindsTheSymbolInAModuleThatNeverUsesIt()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var module = IntPtr.Zero;
        var staging = Marshal.AllocHGlobal(sizeof(int));
        try
        {
            Driver.Initialize();
            Driver.Require(Driver.cuModuleLoadData(out module, MathBlockCudaTestPtx.Compile(Kernel, "abi-version.cu", MathBlockDomainOptions.Default)), "cuModuleLoadData");
            Driver.Require(Driver.cuModuleGetGlobal(out var pointer, out var bytes, module, MathBlockCudaDeviceModule.AbiVersionSymbol), "cuModuleGetGlobal");
            Assert.Equal(sizeof(int), (int)bytes);
            Driver.Require(Driver.cuMemcpyDtoH(staging, pointer, new UIntPtr(sizeof(int))), "cuMemcpyDtoH");
            Assert.Equal(MathBlockCudaDeviceModule.AbiVersion, Marshal.ReadInt32(staging));
            Assert.NotEqual(0, Driver.cuModuleGetGlobal(out _, out _, module, "mathblocks_abi_version_missing"));
        }
        finally
        {
            Marshal.FreeHGlobal(staging);
            if (module != IntPtr.Zero)
                _ = Driver.cuModuleUnload(module);
        }
    }

    private static int CountOf(string text, string value)
    {
        var count = 0;
        var index = text.IndexOf(value, StringComparison.Ordinal);
        while (index >= 0)
        {
            count++;
            index = text.IndexOf(value, index + value.Length, StringComparison.Ordinal);
        }

        return count;
    }
}
