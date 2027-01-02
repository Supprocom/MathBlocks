using System.Runtime.InteropServices;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Calls the dispatch from a consumer-owned kernel for the two operations that work through scratch and have a result without it:
/// matrix.is-positive-definite and vector.sort.
/// </summary>
public sealed class MathBlockScratchlessKernelTests
{
    // NVRTC ignores source line endings; this is not a fingerprinted fixture.
#pragma warning disable MA0136
    private const string Kernel = """
        __device__ void scratch_probe_slot(MathBlockSlot* slot, const float* data, unsigned long long scratch, int rows, int columns)
        {
            slot->scalar_value = 0.0f;
            slot->data_pointer = (unsigned long long)data;
            slot->scratch_pointer = scratch;
            slot->scratch_bytes = scratch == 0ull ? 0 : 256;
            slot->boolean_value = 0;
            slot->valid = 1;
            slot->rows = rows;
            slot->columns = columns;
            slot->count = rows * columns;
            slot->capacity = rows * columns;
        }

        extern "C" __global__ void scratchless_probe(
            const float* matrix, const float* vector, float* sorted, float* scratch, int with_scratch, int* result)
        {
            __shared__ MathBlockSlot slots[4];
            __shared__ const MathBlockSlot* matrix_inputs[1];
            __shared__ const MathBlockSlot* vector_inputs[1];
            unsigned long long pointer = with_scratch ? (unsigned long long)scratch : 0ull;
            if (threadIdx.x == 0)
            {
                scratch_probe_slot(&slots[0], matrix, 0ull, 2, 2);
                scratch_probe_slot(&slots[1], vector, 0ull, 2, 1);
                scratch_probe_slot(&slots[2], 0, pointer, 0, 0);
                scratch_probe_slot(&slots[3], sorted, pointer, 2, 1);
                matrix_inputs[0] = &slots[0];
                vector_inputs[0] = &slots[1];
            }
            __syncthreads();
            mathblocks_operation_dispatch(4, 30, matrix_inputs, 1, &slots[2]);
            mathblocks_operation_dispatch(10, 43, vector_inputs, 1, &slots[3]);
            if (threadIdx.x == 0)
            {
                result[0] = slots[2].valid;
                result[1] = slots[2].boolean_value;
                result[2] = slots[3].valid;
            }
        }
        """;
#pragma warning restore MA0136

    /// <summary>Verifies that calling the scratch-using operations without scratch yields invalid results while supplying scratch succeeds.</summary>
    [Theory]
    [InlineData(0, 0, 0, 0)]
    [InlineData(1, 1, 1, 1)]
    [Trait("Category", "CudaDevice")]
    public void ANonEmptyInputWithoutScratchGivesAnInvalidResult(int withScratch, int definiteValid, int definite, int sortValid)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        Driver.Initialize();
        var ptx = MathBlockCudaTestPtx.Compile(Kernel, "scratchless.cu", MathBlockDomainOptions.Default);
        Driver.Require(Driver.cuModuleLoadData(out var module, ptx), "cuModuleLoadData");
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, "scratchless_probe"), "cuModuleGetFunction");
        var host = new List<IntPtr>();
        var buffers = new List<ulong>();
        try
        {
            var matrix = Upload([1f, 0f, 0f, 1f], host, buffers);
            var vector = Upload([2f, 1f], host, buffers);
            var sorted = Upload([0f, 0f], host, buffers);
            var scratch = Upload(new float[64], host, buffers);
            var result = Upload([-1f, -1f, -1f], host, buffers);
            IntPtr[] arguments =
            [
                Box(matrix, host), Box(vector, host), Box(sorted, host), Box(scratch, host), Box(withScratch, host), Box(result, host)
            ];
            var parameters = Allocate(arguments.Length * IntPtr.Size, host);
            for (var index = 0; index < arguments.Length; index++)
                Marshal.WriteIntPtr(parameters, index * IntPtr.Size, arguments[index]);
            Driver.Require(Driver.cuLaunchKernel(function, 1, 1, 1, 128, 1, 1, 0, IntPtr.Zero, parameters, IntPtr.Zero), "cuLaunchKernel");
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");

            var output = Allocate(3 * sizeof(int), host);
            Driver.Require(Driver.cuMemcpyDtoH(output, result, new UIntPtr(3 * sizeof(int))), "cuMemcpyDtoH");
            Assert.Equal(definiteValid, Marshal.ReadInt32(output));
            if (definiteValid != 0)
                Assert.Equal(definite, Marshal.ReadInt32(output, sizeof(int)));
            Assert.Equal(sortValid, Marshal.ReadInt32(output, 2 * sizeof(int)));
        }
        finally
        {
            foreach (ref readonly var pointer in CollectionsMarshal.AsSpan(host))
                Marshal.FreeHGlobal(pointer);
            foreach (ref readonly var buffer in CollectionsMarshal.AsSpan(buffers))
                _ = Driver.cuMemFree(buffer);
            _ = Driver.cuModuleUnload(module);
        }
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

    private static ulong Upload(float[] values, List<IntPtr> host, List<ulong> buffers)
    {
        var source = Allocate(values.Length * sizeof(float), host);
        Marshal.Copy(values, 0, source, values.Length);
        Driver.Require(Driver.cuMemAlloc(out var device, new UIntPtr((uint)(values.Length * sizeof(float)))), "cuMemAlloc");
        buffers.Add(device);
        Driver.Require(Driver.cuMemcpyHtoD(device, source, new UIntPtr((uint)(values.Length * sizeof(float)))), "cuMemcpyHtoD");
        return device;
    }
}
