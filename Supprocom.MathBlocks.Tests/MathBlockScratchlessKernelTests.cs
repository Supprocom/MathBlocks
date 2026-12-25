using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Calls the dispatch from a consumer-owned kernel for matrix.is-positive-definite and vector.sort: a non-empty input with a scratch pointer of 0 gives an
/// invalid result.
/// </summary>
public sealed class MathBlockScratchlessKernelTests
{
    private const string Driver = "libcuda.so.1";

    /// <summary>Verifies the result with and without scratch.</summary>
    [Theory]
    [InlineData(0, 0, 0, 0)]
    [InlineData(1, 1, 1, 1)]
    [Trait("Category", "CudaDevice")]
    public void ANonEmptyInputWithoutScratchGivesAnInvalidResult(int withScratch, int definiteValid, int definite, int sortValid)
    {
        Assert.True(MathBlocksCUDAWorker.IsAvailable, "A CUDA device is required.");
        var definiteOperation = MathBlockCudaDeviceModule.GetOperation("matrix.is-positive-definite@1");
        var sort = MathBlockCudaDeviceModule.GetOperation("vector.sort@1");
        var source = $$"""
            __device__ void scratch_probe_slot(MathBlockSlot* slot, const double* data, unsigned long long scratch, int rows, int columns)
            {
                slot->scalar_value = 0.0;
                slot->data_pointer = (unsigned long long)data;
                slot->scratch_pointer = scratch;
                slot->boolean_value = 0;
                slot->valid = 1;
                slot->rows = rows;
                slot->columns = columns;
                slot->count = rows * columns;
                slot->capacity = rows * columns;
            }

            extern "C" __global__ void scratchless_probe(
                const double* matrix, const double* vector, double* sorted, double* scratch, int with_scratch, int* result)
            {
                __shared__ MathBlockSlot slots[4];
                __shared__ const MathBlockSlot* matrix_inputs[1];
                __shared__ const MathBlockSlot* vector_inputs[1];
                unsigned long long pointer = with_scratch ? (unsigned long long)scratch : 0ull;
                if (threadIdx.x == 0)
                {
                    scratch_probe_slot(&slots[0], matrix, 0ull, 2, 2);
                    scratch_probe_slot(&slots[2], 0, pointer, 0, 0);
                    scratch_probe_slot(&slots[1], vector, 0ull, 2, 1);
                    scratch_probe_slot(&slots[3], sorted, pointer, 2, 1);
                    vector_inputs[0] = &slots[1];
                    matrix_inputs[0] = &slots[0];
                }
                __syncthreads();
                mathblocks_operation_dispatch({{(int)definiteOperation.Family}}, {{definiteOperation.Opcode}}, matrix_inputs, 1, &slots[2]);
                mathblocks_operation_dispatch({{(int)sort.Family}}, {{sort.Opcode}}, vector_inputs, 1, &slots[3]);
                if (threadIdx.x == 0)
                {
                    result[0] = slots[2].valid;
                    result[1] = slots[2].boolean_value;
                    result[2] = slots[3].valid;
                }
            }
            """;

        Require(cuInit(0), "cuInit");
        Require(cuDeviceGet(out var device, 0), "cuDeviceGet");
        Require(cuDevicePrimaryCtxRetain(out var context, device), "cuDevicePrimaryCtxRetain");
        Require(cuCtxSetCurrent(context), "cuCtxSetCurrent");
        var ptx = MathBlockCudaDeviceModule.CompilePtx(source, "scratchless.cu");
        Require(cuModuleLoadData(out var module, ptx), "cuModuleLoadData");
        Require(cuModuleGetFunction(out var function, module, "scratchless_probe"), "cuModuleGetFunction");
        var host = new List<IntPtr>();
        var buffers = new List<ulong>();
        try
        {
            var matrix = Upload([1d, 0d, 0d, 1d], host, buffers);
            var vector = Upload([2d, 1d], host, buffers);
            var sorted = Upload([0d, 0d], host, buffers);
            var scratch = Upload(new double[64], host, buffers);
            var result = Upload([-1d, -1d, -1d], host, buffers);
            IntPtr[] arguments = [Box(matrix, host), Box(vector, host), Box(sorted, host), Box(scratch, host), Box(withScratch, host), Box(result, host)];
            var parameters = Allocate(arguments.Length * IntPtr.Size, host);
            for (var index = 0; index < arguments.Length; index++)
                Marshal.WriteIntPtr(parameters, index * IntPtr.Size, arguments[index]);
            Require(cuLaunchKernel(function, 1, 1, 1, 128, 1, 1, 0, IntPtr.Zero, parameters, IntPtr.Zero), "cuLaunchKernel");
            Require(cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");

            var output = Allocate(3 * sizeof(int), host);
            Require(cuMemcpyDtoH(output, result, new UIntPtr(3 * sizeof(int))), "cuMemcpyDtoH");
            Assert.Equal(definiteValid, Marshal.ReadInt32(output));
            if (definiteValid != 0)
                Assert.Equal(definite, Marshal.ReadInt32(output, sizeof(int)));
            Assert.Equal(sortValid, Marshal.ReadInt32(output, 2 * sizeof(int)));
        }
        finally
        {
            foreach (var pointer in host)
                Marshal.FreeHGlobal(pointer);
            foreach (var buffer in buffers)
                _ = cuMemFree(buffer);
            _ = cuModuleUnload(module);
        }
    }

    private static void Require(int result, string operation)
    {
        if (result != 0)
            throw new InvalidOperationException($"{operation} failed with CUDA result {result}.");
    }

    private static IntPtr Allocate(int bytes, List<IntPtr> host)
    {
        var pointer = Marshal.AllocHGlobal(bytes);
        host.Add(pointer);
        return pointer;
    }

    private static IntPtr Box(int value, List<IntPtr> host)
    {
        var pointer = Allocate(sizeof(int), host);
        Marshal.WriteInt32(pointer, value);
        return pointer;
    }

    private static IntPtr Box(ulong value, List<IntPtr> host)
    {
        var pointer = Allocate(sizeof(ulong), host);
        Marshal.WriteInt64(pointer, unchecked((long)value));
        return pointer;
    }

    private static ulong Upload(double[] values, List<IntPtr> host, List<ulong> buffers)
    {
        var source = Allocate(values.Length * sizeof(double), host);
        Marshal.Copy(values, 0, source, values.Length);
        Require(cuMemAlloc(out var device, new UIntPtr((uint)(values.Length * sizeof(double)))), "cuMemAlloc");
        buffers.Add(device);
        Require(cuMemcpyHtoD(device, source, new UIntPtr((uint)(values.Length * sizeof(double)))), "cuMemcpyHtoD");
        return device;
    }

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuInit(uint flags);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuDeviceGet(out int device, int ordinal);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuDevicePrimaryCtxRetain(out IntPtr context, int device);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuCtxSetCurrent(IntPtr context);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuModuleLoadData(out IntPtr module, byte[] image);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, CharSet = CharSet.Ansi, BestFitMapping = false, ThrowOnUnmappableChar = true, CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuModuleGetFunction(out IntPtr function, IntPtr module, [MarshalAs(UnmanagedType.LPUTF8Str)] string name);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuModuleUnload(IntPtr module);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, EntryPoint = "cuMemAlloc_v2", CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuMemAlloc(out ulong device, UIntPtr bytes);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, EntryPoint = "cuMemFree_v2", CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuMemFree(ulong device);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, EntryPoint = "cuMemcpyHtoD_v2", CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuMemcpyHtoD(ulong destination, IntPtr source, UIntPtr bytes);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, EntryPoint = "cuMemcpyDtoH_v2", CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuMemcpyDtoH(IntPtr destination, ulong source, UIntPtr bytes);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuStreamSynchronize(IntPtr stream);

    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    [DllImport(Driver, CallingConvention = CallingConvention.Cdecl)]
    private static extern int cuLaunchKernel(IntPtr function, uint gridX, uint gridY, uint gridZ, uint blockX, uint blockY, uint blockZ, uint sharedBytes, IntPtr stream, IntPtr parameters, IntPtr extra);
}
