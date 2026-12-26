using System.Reflection;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The square root of the generated source is rounded to nearest whatever the compiler's --prec-sqrt: the source holds no plain sqrtf, and a consumer's kernel built
/// with --prec-sqrt=false or true gives CoreCLR's bits on 1,000,000 seeded values.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockSquareRootOptionsTests
{
    private const int Count = 1_000_000;

#pragma warning disable MA0136
    private const string Kernel = """
        extern "C" __global__ void square_root_rows(const float* x, float* output, int* valid, int count)
        {
            int row = blockIdx.x * blockDim.x + threadIdx.x;
            if (row >= count)
                return;
            float value;
            valid[row] = mathblocks_row_square_root(x[row], 0.0f, &value) ? 1 : 0;
            output[row] = value;
        }
        """;
#pragma warning restore MA0136

    /// <summary>Verifies the device source and the row functions contain no plain sqrtf call, whose result depends on --prec-sqrt.</summary>
    [Fact]
    public void TheDeviceSourceHasNoPlainSqrtf()
    {
        Assert.DoesNotContain("sqrtf(", MathBlockCudaDeviceModule.Source, StringComparison.Ordinal);
        Assert.DoesNotContain("sqrtf(", MathBlockCudaDeviceModule.GetSource(MathBlockDomainOptions.Default), StringComparison.Ordinal);
        Assert.DoesNotContain("sqrtf(", MathBlockCudaDeviceModule.ConsumerRowFunctionSource, StringComparison.Ordinal);
        Assert.Contains("__fsqrt_rn(", MathBlockCudaDeviceModule.ConsumerRowFunctionSource, StringComparison.Ordinal);
    }

    /// <summary>Verifies a kernel compiled with --prec-sqrt=false and with --prec-sqrt=true gives the CoreCLR square root's bits on seeded values.</summary>
    [Theory]
    [InlineData("false")]
    [InlineData("true")]
    [Trait("Category", "CudaDevice")]
    public void TheRowSquareRootEqualsCoreCLRUnderEveryPrecSqrt(string precSqrt) =>
        AssertEqualsCoreCLR("--prec-sqrt=" + precSqrt, ArchitectureOption("compute_86"), "--fmad=false", "--prec-div=true", "--prec-sqrt=" + precSqrt);

    /// <summary>Verifies a kernel compiled with --use_fast_math followed by --ftz=false (no define needed) gives the CoreCLR square root's bits on seeded values.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheRowSquareRootEqualsCoreCLRUnderFastMathWithFlushingOff() =>
        AssertEqualsCoreCLR("--use_fast_math --ftz=false", ArchitectureOption("compute_86"), "--use_fast_math", "--ftz=false");

    private static void AssertEqualsCoreCLR(string label, params string[] options)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var random = new Random(12345);
        var x = new float[Count];
        for (var index = 0; index < Count; index++)
        {
            x[index] = (float)(random.NextDouble() * 1e6);
            if (x[index] <= 0f)
                x[index] = 1f;
        }

        var expected = MathBlockCatalog.Standard.Get("vector.square-root", 1).Evaluate([MathBlockValue.Vector(x)]).AsVector().ToArray();
        var compiled = MathBlockNvrtcWithOptions.Compile(MathBlockCudaTestPtx.DemoteRunnerEntryPoints(MathBlockCudaDeviceModule.ComposeSource(Kernel)), options);
        Assert.True(compiled.Code == 0, compiled.Log);
        var actual = Run(compiled.Ptx, x, out var validRows);
        var differing = 0;
        for (var index = 0; index < Count; index++)
            if (BitConverter.SingleToInt32Bits(actual[index]) != BitConverter.SingleToInt32Bits(expected[index]))
                differing++;
        Assert.True(differing == 0, $"{label}: {differing} of {Count} rows differ from CoreCLR; {validRows} rows valid.");
        Assert.Equal(Count, validRows);
    }

    // The option that names the architecture, as the library writes it.
    private static string ArchitectureOption(string architecture) =>
        (string)typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
            .GetMethod("ArchitectureOption", BindingFlags.NonPublic | BindingFlags.Static)!
            .Invoke(null, [architecture])!;

    private static float[] Run(byte[] ptx, float[] x, out int validRows)
    {
        var buffers = new List<ulong>();
        var host = new List<IntPtr>();
        var module = IntPtr.Zero;
        try
        {
            Driver.Initialize();
            Driver.Require(Driver.cuModuleLoadData(out module, ptx), "cuModuleLoadData");
            Driver.Require(Driver.cuModuleGetFunction(out var function, module, "square_root_rows"), "cuModuleGetFunction");
            var xDevice = Allocate(Count * sizeof(float), buffers);
            var outputDevice = Allocate(Count * sizeof(float), buffers);
            var validDevice = Allocate(Count * sizeof(int), buffers);
            var staging = Marshal.AllocHGlobal(Count * sizeof(float));
            host.Add(staging);
            Marshal.Copy(x, 0, staging, Count);
            Driver.Require(Driver.cuMemcpyHtoD(xDevice, staging, new UIntPtr((uint)(Count * sizeof(float)))), "cuMemcpyHtoD");
            IntPtr[] arguments = [Box(xDevice, host), Box(outputDevice, host), Box(validDevice, host), Box(Count, host)];
            var parameterArray = Marshal.AllocHGlobal(arguments.Length * IntPtr.Size);
            host.Add(parameterArray);
            for (var index = 0; index < arguments.Length; index++)
                Marshal.WriteIntPtr(parameterArray, index * IntPtr.Size, arguments[index]);
            Driver.Require(Driver.cuLaunchKernel(function, (uint)((Count + 255) / 256), 1, 1, 256, 1, 1, 0, IntPtr.Zero, parameterArray, IntPtr.Zero), "cuLaunchKernel");
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
            var bits = new int[Count];
            Driver.Require(Driver.cuMemcpyDtoH(staging, outputDevice, new UIntPtr((uint)(Count * sizeof(float)))), "cuMemcpyDtoH");
            Marshal.Copy(staging, bits, 0, Count);
            var values = new float[Count];
            for (var index = 0; index < Count; index++)
                values[index] = BitConverter.Int32BitsToSingle(bits[index]);
            var valid = new int[Count];
            Driver.Require(Driver.cuMemcpyDtoH(staging, validDevice, new UIntPtr((uint)(Count * sizeof(int)))), "cuMemcpyDtoH");
            Marshal.Copy(staging, valid, 0, Count);
            validRows = valid.Count(flag => flag != 0);
            return values;
        }
        finally
        {
            for (var index = 0; index < host.Count; index++)
                Marshal.FreeHGlobal(host[index]);
            for (var index = 0; index < buffers.Count; index++)
                _ = Driver.cuMemFree(buffers[index]);
            if (module != IntPtr.Zero)
                _ = Driver.cuModuleUnload(module);
        }
    }

    private static ulong Allocate(int bytes, List<ulong> buffers)
    {
        Driver.Require(Driver.cuMemAlloc(out var pointer, new UIntPtr((uint)bytes)), "cuMemAlloc");
        buffers.Add(pointer);
        return pointer;
    }

    private static IntPtr Box(ulong value, List<IntPtr> host)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(ulong));
        Marshal.WriteInt64(pointer, (long)value);
        host.Add(pointer);
        return pointer;
    }

    private static IntPtr Box(int value, List<IntPtr> host)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(int));
        Marshal.WriteInt32(pointer, value);
        host.Add(pointer);
        return pointer;
    }
}
