using System.Globalization;
using System.Text;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>Reads the resource use of the lane harness kernels from the driver, to compare the lane kernel between two device dispatch functions.</summary>
[Collection("CudaCard")]
public sealed class LaneKernelResourceTests(ITestOutputHelper output)
{
    private const int MaxThreadsPerBlock = 0;
    private const int SharedSizeBytes = 1;
    private const int LocalSizeBytes = 3;
    private const int NumRegs = 4;
    private const int MultiprocessorCount = 16;
    private const int BlockSize = 128;

    /// <summary>Writes registers, local memory, shared memory, thread limit and occupancy of the dispatch kernel and the lane kernel.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void LaneKernelResourceAttributes()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        using var device = new VectorBlockDevice();
        VectorBlockDriver.Require(VectorBlockDriver.cuDeviceGet(out var ordinal, 0), "cuDeviceGet");
        VectorBlockDriver.Require(VectorBlockDriver.cuDeviceGetAttribute(out var smCount, MultiprocessorCount, ordinal), "cuDeviceGetAttribute");
        var table = new StringBuilder("function\tnum_regs\tlocal_bytes\tshared_bytes\tmax_threads_per_block\tmax_blocks_per_sm_at_128\tsm_count\n");
        Append(table, "proof_vector_dispatch", VectorBlockDevice.DispatchFunction, smCount);
        Append(table, "proof_vector_lanes", VectorBlockDevice.LaneFunction, smCount);
        var text = table.ToString();
        output.WriteLine(text);
        _ = ProofReport.WriteText("lane-kernel-resources.tsv", text);
        Assert.True(smCount > 0);
    }

    private static void Append(StringBuilder table, string name, IntPtr function, int smCount)
    {
        var registers = Attribute(function, NumRegs);
        var local = Attribute(function, LocalSizeBytes);
        var shared = Attribute(function, SharedSizeBytes);
        var threads = Attribute(function, MaxThreadsPerBlock);
        VectorBlockDriver.Require(VectorBlockDriver.cuOccupancyMaxActiveBlocksPerMultiprocessor(out var blocks, function, BlockSize, UIntPtr.Zero), "cuOccupancyMaxActiveBlocksPerMultiprocessor");
        table.Append(name).Append('\t').Append(registers.ToString(CultureInfo.InvariantCulture)).Append('\t').Append(local.ToString(CultureInfo.InvariantCulture)).Append('\t')
            .Append(shared.ToString(CultureInfo.InvariantCulture)).Append('\t').Append(threads.ToString(CultureInfo.InvariantCulture)).Append('\t')
            .Append(blocks.ToString(CultureInfo.InvariantCulture)).Append('\t').Append(smCount.ToString(CultureInfo.InvariantCulture)).Append('\n');
        Assert.True(registers > 0 && threads > 0 && blocks >= 0);
    }

    private static int Attribute(IntPtr function, int attribute)
    {
        VectorBlockDriver.Require(VectorBlockDriver.cuFuncGetAttribute(out var value, attribute, function), "cuFuncGetAttribute");
        return value;
    }
}
