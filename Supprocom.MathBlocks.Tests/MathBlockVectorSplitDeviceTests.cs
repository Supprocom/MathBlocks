using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Runs the kernel of a split vector operation on slots whose scalar a CoreCLR value cannot hold.</summary>
public sealed class MathBlockVectorSplitDeviceTests
{
    private const int Rows = 1024;
    private const int BlockSize = 128;

    /// <summary>
    /// Verifies a NaN in the value slot of <c>vector.repeat@1</c> gives an invalid result through the head and the rows of the split kernel,
    /// as a NaN value is invalid on CoreCLR. The rows of this operation copy the scalar and check nothing themselves.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void ANaNScalarGivesAnInvalidResultThroughTheSplitKernel()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var operation = MathBlockCudaDeviceModule.GetOperation("vector.repeat@1");
        var size = MathBlockCudaSlotLayout.Size;
        var pointerOffset = 3 * size;
        var payloadOffset = pointerOffset + 2 * sizeof(ulong);
        var arenaBytes = payloadOffset + Rows * sizeof(float);
        var host = Marshal.AllocHGlobal(arenaBytes);
        var small = new List<IntPtr>();
        var device = 0UL;
        var module = IntPtr.Zero;
        try
        {
            Marshal.Copy(new byte[arenaBytes], 0, host, arenaBytes);
            Driver.Initialize();
            Driver.Require(Driver.cuMemAlloc(out device, new UIntPtr((uint)arenaBytes)), "cuMemAlloc");
            MathBlockCudaValueCodec.WriteValue(host, 0, -1, 0UL, 0UL, 0, MathBlockValue.Scalar(1f));
            MathBlockCudaValueCodec.WriteValue(host, size, -1, 0UL, 0UL, 0, MathBlockValue.Scalar(Rows));
            Marshal.WriteInt32(host, MathBlockCudaSlotLayout.ScalarValueOffset, BitConverter.SingleToInt32Bits(float.NaN));
            var output = 2 * size;
            MathBlockCudaValueCodec.WriteHeader(host, output, device + (ulong)payloadOffset, 0UL, Rows, MathBlockType.Vector(), valid: false);
            Marshal.WriteInt64(host, pointerOffset, (long)device);
            Marshal.WriteInt64(host, pointerOffset + sizeof(ulong), (long)(device + (ulong)size));
            Driver.Require(Driver.cuMemcpyHtoD(device, host, new UIntPtr((uint)arenaBytes)), "cuMemcpyHtoD");

            var ptx = MathBlockCudaTestPtx.Compile("// The kernels of the module only.", "vector-split.cu", MathBlockDomainOptions.Default);
            Driver.Require(Driver.cuModuleLoadData(out module, ptx), "cuModuleLoadData");
            Driver.Require(Driver.cuModuleGetFunction(out var function, module, "mathblocks_vector_split"), "cuModuleGetFunction");
            // Phase 1 is the head, one block; phase 2 the rows, a grid sized from the rows.
            foreach (var (phase, grid) in new[] { (1, 1), (2, Rows / BlockSize) })
            {
                IntPtr[] arguments =
                [
                    Box(operation.Opcode, small), Box(device + (ulong)pointerOffset, small), Box(2, small), Box(device + (ulong)output, small), Box(phase, small)
                ];
                var parameters = Marshal.AllocHGlobal(arguments.Length * IntPtr.Size);
                small.Add(parameters);
                for (var index = 0; index < arguments.Length; index++)
                    Marshal.WriteIntPtr(parameters, index * IntPtr.Size, arguments[index]);
                Driver.Require(Driver.cuLaunchKernel(function, (uint)grid, 1, 1, BlockSize, 1, 1, 0, IntPtr.Zero, parameters, IntPtr.Zero), "cuLaunchKernel");
            }

            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
            Driver.Require(Driver.cuMemcpyDtoH(host, device, new UIntPtr((uint)arenaBytes)), "cuMemcpyDtoH");

            Assert.Equal(0, Marshal.ReadInt32(host, output + MathBlockCudaSlotLayout.ValidOffset));
        }
        finally
        {
            for (var index = 0; index < small.Count; index++)
                Marshal.FreeHGlobal(small[index]);
            if (module != IntPtr.Zero)
                _ = Driver.cuModuleUnload(module);
            if (device != 0UL)
                _ = Driver.cuMemFree(device);
            Marshal.FreeHGlobal(host);
        }
    }

    private static IntPtr Box(ulong value, List<IntPtr> small)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(ulong));
        Marshal.WriteInt64(pointer, (long)value);
        small.Add(pointer);
        return pointer;
    }

    private static IntPtr Box(int value, List<IntPtr> small)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(int));
        Marshal.WriteInt32(pointer, value);
        small.Add(pointer);
        return pointer;
    }
}
