using System.Diagnostics;
using System.Reflection;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the binomial loop that multiplies by divided factors ends once the running value is infinite.</summary>
public sealed class MathBlockBinomialLoopEndTests
{
    private const string Kernel = """
        extern "C" __global__ void binomial_loop_end(float* result)
        {
            if (threadIdx.x == 0)
                *result = mathblocks_probability_binomial_ordered(1LL << 40, 2147483647);
        }
        """;

    /// <summary>
    /// Verifies the loop with the largest choice count, which the public operations answer without it: only an end at the first infinity
    /// lets the counter of the loop stop short of int.MaxValue.
    /// </summary>
    [Fact]
    public async Task TheDividedFactorLoopEndsAtTheFirstInfinity()
    {
        var ordered = typeof(MathBlockProbability).GetMethod("BinomialCoefficientOrdered", BindingFlags.Static | BindingFlags.NonPublic)!;

        var value = await Task.Run(() => (float)ordered.Invoke(null, [1L << 40, int.MaxValue])!)
            .WaitAsync(TimeSpan.FromSeconds(10));

        Assert.Equal(float.PositiveInfinity, value);
    }

    /// <summary>
    /// Verifies the same loop of the device source, called from a consumer kernel. A launch that has not ended after 30 seconds fails the test and
    /// is left running, since releasing its module or buffer would wait for it.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceDividedFactorLoopEndsAtTheFirstInfinity()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        Driver.Initialize();
        var ptx = MathBlockCudaDeviceModule.CompilePtx(Kernel, "binomial-loop-end.cu");
        Driver.Require(Driver.cuModuleLoadData(out var module, ptx), "cuModuleLoadData");
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, "binomial_loop_end"), "cuModuleGetFunction");
        Driver.Require(Driver.cuMemAlloc(out var device, new UIntPtr(sizeof(float))), "cuMemAlloc");
        Driver.Require(cuStreamCreate(out var stream, 0), "cuStreamCreate");
        var argument = Marshal.AllocHGlobal(sizeof(ulong));
        var parameters = Marshal.AllocHGlobal(IntPtr.Size);
        var host = Marshal.AllocHGlobal(sizeof(float));
        try
        {
            Marshal.WriteInt64(argument, unchecked((long)device));
            Marshal.WriteIntPtr(parameters, argument);
            Driver.Require(Driver.cuLaunchKernel(function, 1, 1, 1, 128, 1, 1, 0, stream, parameters, IntPtr.Zero), "cuLaunchKernel");

            var timer = Stopwatch.StartNew();
            var state = cuStreamQuery(stream);
            while (state == NotReady && timer.Elapsed < TimeSpan.FromSeconds(30))
            {
                Thread.Sleep(50);
                state = cuStreamQuery(stream);
            }

            Assert.True(state != NotReady, "The launch had not ended after 30 seconds.");
            Driver.Require(state, "cuStreamQuery");
            Driver.Require(cuMemcpyDtoH(host, device, new UIntPtr(sizeof(float))), "cuMemcpyDtoH");
            Assert.Equal(float.PositiveInfinity, BitConverter.Int32BitsToSingle(Marshal.ReadInt32(host)));
            Driver.Require(Driver.cuMemFree(device), "cuMemFree");
            Driver.Require(Driver.cuModuleUnload(module), "cuModuleUnload");
        }
        finally
        {
            Marshal.FreeHGlobal(argument);
            Marshal.FreeHGlobal(parameters);
            Marshal.FreeHGlobal(host);
        }
    }

    // CUDA_ERROR_NOT_READY
    private const int NotReady = 600;

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuStreamCreate(out IntPtr stream, uint flags);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuStreamQuery(IntPtr stream);

    [DllImport("nvcuda.dll", EntryPoint = "cuMemcpyDtoH_v2", CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuMemcpyDtoH(IntPtr destination, ulong source, UIntPtr bytes);
}
