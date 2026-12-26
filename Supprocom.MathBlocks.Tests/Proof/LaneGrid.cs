using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// A grid of independent lanes on the one-block harness: each lane is a run with its own arena (its own slots, payloads and scratch), and block b of the grid dispatches the steps of run b, as
/// PatternResearcher's persistent kernel runs one candidate lane per block. The device holds the array of each lane's steps and the array of each lane's slots.
/// </summary>
internal sealed class LaneGrid : IDisposable
{
    private const int LaunchesPerCell = 7;

    private readonly VectorBlockDevice device;
    private readonly int family;
    private readonly int lanes;
    private readonly int blockSize;
    private readonly ulong stepArray;
    private readonly ulong slotArray;
    private readonly IntPtr[] argumentBoxes;
    private readonly IntPtr argumentBlock;

    /// <summary>Builds the pointer arrays of the lanes and the argument block of the launch.</summary>
    internal LaneGrid(VectorBlockDevice device, VectorBlockRun[] runs, int steps, int blockSize)
    {
        this.device = device;
        family = runs[0].Family;
        for (var lane = 1; lane < runs.Length; lane++)
        {
            if (runs[lane].Family != family)
                throw new NotSupportedException($"LaneGrid expects a single operation family across lanes, found {family} and {runs[lane].Family}.");
        }

        lanes = runs.Length;
        this.blockSize = blockSize;
        var stepPointers = new long[lanes];
        var slotPointers = new long[lanes];
        for (var lane = 0; lane < lanes; lane++)
        {
            stepPointers[lane] = unchecked((long)runs[lane].StepsPointer);
            slotPointers[lane] = unchecked((long)runs[lane].SlotsPointer);
        }

        stepArray = Upload(stepPointers);
        slotArray = Upload(slotPointers);
        argumentBoxes =
        [
            Marshal.AllocHGlobal(sizeof(int)),
            Marshal.AllocHGlobal(sizeof(long)),
            Marshal.AllocHGlobal(sizeof(long)),
            Marshal.AllocHGlobal(sizeof(int)),
            Marshal.AllocHGlobal(sizeof(int)),
            Marshal.AllocHGlobal(sizeof(int)),
            Marshal.AllocHGlobal(sizeof(int)),
            Marshal.AllocHGlobal(sizeof(int))
        ];
        Marshal.WriteInt32(argumentBoxes[0], 3);
        Marshal.WriteInt64(argumentBoxes[1], unchecked((long)stepArray));
        Marshal.WriteInt64(argumentBoxes[2], unchecked((long)slotArray));
        Marshal.WriteInt32(argumentBoxes[3], steps);
        Marshal.WriteInt32(argumentBoxes[4], 0);
        Marshal.WriteInt32(argumentBoxes[5], 0);
        Marshal.WriteInt32(argumentBoxes[6], 0);
        Marshal.WriteInt32(argumentBoxes[7], 0);
        argumentBlock = Marshal.AllocHGlobal(argumentBoxes.Length * IntPtr.Size);
        for (var index = 0; index < argumentBoxes.Length; index++)
            Marshal.WriteIntPtr(argumentBlock, index * IntPtr.Size, argumentBoxes[index]);
    }

    /// <summary>Launches the grid once and waits for it.</summary>
    internal void Execute()
    {
        VectorBlockDevice.LaunchLanesForFamily(family, lanes, blockSize, argumentBlock);
        VectorBlockDevice.Synchronize();
    }

    /// <summary>Times the grid with CUDA events: one warm-up launch, then the median of seven launches, in nanoseconds for the whole grid (every lane at once).</summary>
    internal float Nanoseconds()
    {
        Execute();
        var samples = new float[LaunchesPerCell];
        for (var index = 0; index < samples.Length; index++)
        {
            device.Begin();
            VectorBlockDevice.LaunchLanesForFamily(family, lanes, blockSize, argumentBlock);
            samples[index] = device.End();
        }

        return ProofTiming.Median(samples);
    }

    /// <summary>Frees the pointer arrays and the argument block.</summary>
    public void Dispose()
    {
        for (var index = 0; index < argumentBoxes.Length; index++)
            Marshal.FreeHGlobal(argumentBoxes[index]);
        Marshal.FreeHGlobal(argumentBlock);
        _ = VectorBlockDriver.cuMemFree(stepArray);
        _ = VectorBlockDriver.cuMemFree(slotArray);
    }

    private static ulong Upload(long[] values)
    {
        var bytes = values.Length * sizeof(long);
        VectorBlockDriver.Require(VectorBlockDriver.cuMemAlloc(out var pointer, new UIntPtr((ulong)bytes)), "cuMemAlloc");
        var host = Marshal.AllocHGlobal(bytes);
        try
        {
            Marshal.Copy(values, 0, host, values.Length);
            VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(pointer, host, new UIntPtr((ulong)bytes)), "cuMemcpyHtoD");
        }
        finally
        {
            Marshal.FreeHGlobal(host);
        }

        return pointer;
    }
}
