using System.Globalization;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Contiguous grow-only slab arena shared across all lanes of a window batch run: non-scratch descriptors, slots, input payloads, and output payloads
/// occupy the prefix (transferred once per batch via a single HtoD/DtoH copy), while per-lane scratch occupies the device-only tail (zeroed once per configure).
/// </summary>
internal sealed class LaneBatchArena : IDisposable
{
    private const int Alignment = 16;
    private const int StepBytes = 5 * sizeof(int);
    private const int BoxCount = 8;

    private static readonly ParallelOptions ParallelOptions = new() { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };

    private IntPtr hostSlab;
    private int hostCapacity;
    private IntPtr hostSnapshotSlab;
    private int snapshotCapacity;
    private ulong deviceSlab;
    private int deviceCapacity;
    private ulong deviceStepPointers;
    private ulong deviceSlotPointers;
    private IntPtr hostPointerStaging;
    private int pointerCapacity;
    private readonly IntPtr[] argumentBoxes;
    private readonly IntPtr argumentBlock;

    private int[] laneStepsOffsets = [];
    private int[] laneSlotBaseOffsets = [];
    private int[][][] inputPayloadOffsets = [];
    private int[][][] inputSlotOffsets = [];
    private int[][] firstInputCounts = [];
    private int[][] outputSlotOffsets = [];
    private int[][] outputPayloadOffsets = [];
    private int[][] outputPayloadByteCounts = [];
    private int[][] scratchOffsets = [];
    private MathBlockCudaOperationPlan[][] plansByLane = [];
    private int activeLanes;
    private int activeSteps;
    private int activeFamily;
    private int totalNonScratchBytes;
    private int totalArenaBytes;

    internal LaneBatchArena()
    {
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
        argumentBlock = Marshal.AllocHGlobal(BoxCount * IntPtr.Size);
        for (var index = 0; index < BoxCount; index++)
            Marshal.WriteIntPtr(argumentBlock, index * IntPtr.Size, argumentBoxes[index]);
    }

    internal void Configure(
        VectorBlockCall call,
        MathBlockValue[][][] inputsByLane,
        MathBlockValue[][][] prototypesByLane,
        long[]? scratchBytes,
        int[]? injectRows = null,
        float[]? injectValues = null)
    {
        var lanes = inputsByLane.Length;
        var steps = call.Contracts.Length;
        var contracts = ResolveContracts(call, out var family);
        EnsureMetadata(lanes, steps);
        activeLanes = lanes;
        activeSteps = steps;
        activeFamily = family;

        var cursor = LayoutNonScratch(lanes, steps, contracts, inputsByLane, prototypesByLane);
        totalNonScratchBytes = Align(cursor);
        totalArenaBytes = Align(LayoutScratch(lanes, steps, totalNonScratchBytes, scratchBytes));

        EnsureHostSlab(totalNonScratchBytes);
        EnsureDeviceSlab(totalArenaBytes);
        EnsurePointerArrays(lanes);
        ClearMemory(hostSlab, totalNonScratchBytes);

        PopulateHostSlab(lanes, steps, contracts, inputsByLane, prototypesByLane, injectRows, injectValues);
        UploadPointerArrays(lanes, steps);

        if (totalArenaBytes > totalNonScratchBytes)
            VectorBlockDriver.Require(
                VectorBlockDriver.cuMemsetD8(deviceSlab + (ulong)totalNonScratchBytes, 0, new UIntPtr((ulong)(totalArenaBytes - totalNonScratchBytes))),
                "cuMemsetD8");
        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(deviceSlab, hostSlab, new UIntPtr((ulong)totalNonScratchBytes)), "cuMemcpyHtoD");
    }

    internal void ReplaceFirstVectorInputsAndUpload(MathBlockValue[] columns, int[]? injectRows, float[]? injectValues)
    {
        var lanes = activeLanes;
        var steps = activeSteps;
        _ = Parallel.For(
            0,
            lanes,
            ParallelOptions,
            lane =>
            {
                var column = columns[lane];
                var injectRow = injectRows is not null ? injectRows[lane] : -1;
                var injectValue = injectValues is not null ? injectValues[lane] : 0f;
                for (var step = 0; step < steps; step++)
                {
                    var offset = inputPayloadOffsets[lane][step][0];
                    var pointer = offset < 0 ? 0UL : deviceSlab + (ulong)offset;
                    MathBlockCudaValueCodec.WriteValue(hostSlab, inputSlotOffsets[lane][step][0], offset, pointer, 0UL, firstInputCounts[lane][step], column);
                    if (injectRow >= 0 && offset >= 0)
                        Marshal.WriteInt32(hostSlab, offset + (injectRow * sizeof(float)), BitConverter.SingleToInt32Bits(injectValue));

                    var plan = plansByLane[lane][step];
                    var layoutType = new MathBlockType(plan.OutputType.Kind, plan.OutputType.Unit, plan.OutputRows, plan.OutputColumns);
                    var outputOffset = outputPayloadOffsets[lane][step];
                    var scratchOffset = scratchOffsets[lane][step];
                    var outputPointer = outputOffset < 0 ? 0UL : deviceSlab + (ulong)outputOffset;
                    var scratchPointer = scratchOffset < 0 ? 0UL : deviceSlab + (ulong)scratchOffset;
                    MathBlockCudaValueCodec.WriteHeader(hostSlab, outputSlotOffsets[lane][step], outputPointer, scratchPointer, plan.ScratchBytes, plan.OutputCapacity, layoutType, valid: false);
                    var outputBytes = outputPayloadByteCounts[lane][step];
                    if (outputOffset >= 0 && outputBytes > 0)
                        ClearMemory(hostSlab + outputOffset, outputBytes);
                }
            });

        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(deviceSlab, hostSlab, new UIntPtr((ulong)totalNonScratchBytes)), "cuMemcpyHtoD");
    }

    internal void ExecuteAndDownload(int blockSize)
    {
        VectorBlockDevice.LaunchLanesForFamily(activeFamily, activeLanes, blockSize, argumentBlock);
        VectorBlockDevice.Synchronize();
        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyDtoH(hostSlab, deviceSlab, new UIntPtr((ulong)totalNonScratchBytes)), "cuMemcpyDtoH");
    }

    internal MathBlockValue[] ReadOutputs(int lane)
    {
        var outputs = new MathBlockValue[activeSteps];
        for (var step = 0; step < activeSteps; step++)
            outputs[step] = MathBlockCudaValueCodec.ReadValue(hostSlab, outputSlotOffsets[lane][step], outputPayloadOffsets[lane][step], plansByLane[lane][step].OutputType);
        return outputs;
    }

    internal unsafe void SnapshotHostSlab()
    {
        EnsureSnapshotSlab(totalNonScratchBytes);
        Buffer.MemoryCopy((void*)hostSlab, (void*)hostSnapshotSlab, snapshotCapacity, totalNonScratchBytes);
    }

    internal unsafe void CompareSnapshotWithCurrentUpTo(
        int lane,
        int cut,
        string label,
        List<string> failures,
        Dictionary<string, int> flips,
        string cellKey,
        Lock syncLock)
    {
        var slot0 = outputSlotOffsets[lane][0];
        var slot1 = outputSlotOffsets[lane][1];
        var beforeValid0 = Marshal.ReadInt32(hostSnapshotSlab, slot0 + MathBlockCudaSlotLayout.ValidOffset) != 0;
        var afterValid0 = Marshal.ReadInt32(hostSlab, slot0 + MathBlockCudaSlotLayout.ValidOffset) != 0;
        var beforeValid1 = Marshal.ReadInt32(hostSnapshotSlab, slot1 + MathBlockCudaSlotLayout.ValidOffset) != 0;
        var afterValid1 = Marshal.ReadInt32(hostSlab, slot1 + MathBlockCudaSlotLayout.ValidOffset) != 0;
        if (beforeValid0 != afterValid0 || beforeValid1 != afterValid1)
        {
            lock (syncLock)
                flips[cellKey] = flips.GetValueOrDefault(cellKey) + 1;
            return;
        }

        if (!beforeValid0 || !beforeValid1)
            return;

        var count0Before = ReadCheckedCount(hostSnapshotSlab, slot0);
        var count0After = ReadCheckedCount(hostSlab, slot0);
        var count1Before = ReadCheckedCount(hostSnapshotSlab, slot1);
        var count1After = ReadCheckedCount(hostSlab, slot1);
        if (count0Before != count0After || count1Before != count1After || count0Before <= cut || count1Before <= cut)
        {
            lock (syncLock)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: the output lengths changed or are shorter than the cut ({count0Before}, {count0After}, {count1Before}, {count1After})"));
            return;
        }

        var valueOffset = outputPayloadOffsets[lane][0];
        var flagOffset = outputPayloadOffsets[lane][1];
        var beforeVal = (int*)(hostSnapshotSlab + valueOffset);
        var afterVal = (int*)(hostSlab + valueOffset);
        var beforeFlag = (int*)(hostSnapshotSlab + flagOffset);
        var afterFlag = (int*)(hostSlab + flagOffset);
        for (var row = 0; row <= cut; row++)
        {
            var flagBefore = beforeFlag[row] != 0;
            var flagAfter = afterFlag[row] != 0;
            if (beforeVal[row] != afterVal[row] || flagBefore != flagAfter)
            {
                var valueBefore = BitConverter.Int32BitsToSingle(beforeVal[row]);
                var valueAfter = BitConverter.Int32BitsToSingle(afterVal[row]);
                lock (syncLock)
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: row {row} changed from {valueBefore:R} (valid {flagBefore}) to {valueAfter:R} (valid {flagAfter})"));
                return;
            }
        }
    }

    public void Dispose()
    {
        for (var index = 0; index < argumentBoxes.Length; index++)
            Marshal.FreeHGlobal(argumentBoxes[index]);
        Marshal.FreeHGlobal(argumentBlock);
        if (hostSlab != IntPtr.Zero)
            Marshal.FreeHGlobal(hostSlab);
        if (hostSnapshotSlab != IntPtr.Zero)
            Marshal.FreeHGlobal(hostSnapshotSlab);
        if (hostPointerStaging != IntPtr.Zero)
            Marshal.FreeHGlobal(hostPointerStaging);
        if (deviceSlab != 0UL)
            _ = VectorBlockDriver.cuMemFree(deviceSlab);
        if (deviceStepPointers != 0UL)
            _ = VectorBlockDriver.cuMemFree(deviceStepPointers);
        if (deviceSlotPointers != 0UL)
            _ = VectorBlockDriver.cuMemFree(deviceSlotPointers);
        hostSlab = IntPtr.Zero;
        hostSnapshotSlab = IntPtr.Zero;
        hostPointerStaging = IntPtr.Zero;
        deviceSlab = 0UL;
        deviceStepPointers = 0UL;
        deviceSlotPointers = 0UL;
    }

    private static MathBlockCudaOperationContract[] ResolveContracts(VectorBlockCall call, out int family)
    {
        var steps = call.Contracts.Length;
        var contracts = new MathBlockCudaOperationContract[steps];
        for (var step = 0; step < steps; step++)
            contracts[step] = MathBlockCudaDeviceModule.GetOperation(call.Contracts[step]);
        family = (int)contracts[0].Family;
        for (var step = 1; step < steps; step++)
        {
            if ((int)contracts[step].Family != family)
                throw new NotSupportedException($"LaneBatchArena expects a single operation family per call, found {contracts[0].Family} and {contracts[step].Family}.");
        }

        return contracts;
    }

    private int LayoutNonScratch(
        int lanes,
        int steps,
        MathBlockCudaOperationContract[] contracts,
        MathBlockValue[][][] inputsByLane,
        MathBlockValue[][][] prototypesByLane)
    {
        var cursor = 0;
        for (var lane = 0; lane < lanes; lane++)
        {
            cursor = Align(cursor);
            laneStepsOffsets[lane] = cursor;
            cursor = Align(checked(cursor + (steps * StepBytes)));
            laneSlotBaseOffsets[lane] = cursor;
            var slotCount = 0;
            for (var step = 0; step < steps; step++)
            {
                var proto = prototypesByLane[lane][step];
                plansByLane[lane][step] = contracts[step].PlanCUDA(proto);
                slotCount += inputsByLane[lane][step].Length + 1;
            }

            cursor = checked(cursor + (slotCount * MathBlockCudaSlotLayout.Size));
            for (var step = 0; step < steps; step++)
            {
                var inputs = inputsByLane[lane][step];
                var protos = prototypesByLane[lane][step];
                var offsets = inputPayloadOffsets[lane][step];
                if (offsets.Length != inputs.Length)
                {
                    offsets = new int[inputs.Length];
                    inputPayloadOffsets[lane][step] = offsets;
                    inputSlotOffsets[lane][step] = new int[inputs.Length];
                }

                for (var index = 0; index < inputs.Length; index++)
                {
                    var value = protos[index];
                    var elementCount = MathBlockCudaValueCodec.GetElementCount(value);
                    if (index == 0)
                        firstInputCounts[lane][step] = elementCount;
                    offsets[index] = Allocate(ref cursor, MathBlockCudaValueCodec.GetPayloadByteCount(value.Type.Kind, elementCount));
                }

                var plan = plansByLane[lane][step];
                var outputBytes = MathBlockCudaValueCodec.GetPayloadByteCount(plan.OutputType.Kind, plan.OutputCapacity);
                outputPayloadByteCounts[lane][step] = outputBytes;
                outputPayloadOffsets[lane][step] = Allocate(ref cursor, outputBytes);
            }
        }

        return cursor;
    }

    private int LayoutScratch(int lanes, int steps, int startCursor, long[]? scratchBytes)
    {
        var cursor = startCursor;
        for (var lane = 0; lane < lanes; lane++)
        {
            for (var step = 0; step < steps; step++)
            {
                var bytes = scratchBytes is null ? plansByLane[lane][step].ScratchBytes : checked((int)scratchBytes[step]);
                scratchOffsets[lane][step] = Allocate(ref cursor, bytes);
            }
        }

        return cursor;
    }

    private void PopulateHostSlab(
        int lanes,
        int steps,
        MathBlockCudaOperationContract[] contracts,
        MathBlockValue[][][] inputsByLane,
        MathBlockValue[][][] prototypesByLane,
        int[]? injectRows,
        float[]? injectValues)
    {
        _ = Parallel.For(
            0,
            lanes,
            ParallelOptions,
            lane =>
            {
                var stepsOffset = laneStepsOffsets[lane];
                var slotBase = laneSlotBaseOffsets[lane];
                var nextSlot = 0;
                var injectRow = injectRows is not null ? injectRows[lane] : -1;
                var injectValue = injectValues is not null ? injectValues[lane] : 0f;
                for (var step = 0; step < steps; step++)
                {
                    var inputs = inputsByLane[lane][step];
                    var protos = prototypesByLane[lane][step];
                    var firstInputSlot = nextSlot;
                    var offsets = inputPayloadOffsets[lane][step];
                    var slotOffsets = inputSlotOffsets[lane][step];
                    for (var index = 0; index < inputs.Length; index++)
                    {
                        var offset = offsets[index];
                        var pointer = offset < 0 ? 0UL : deviceSlab + (ulong)offset;
                        slotOffsets[index] = slotBase + (nextSlot * MathBlockCudaSlotLayout.Size);
                        MathBlockCudaValueCodec.WriteValue(hostSlab, slotOffsets[index], offset, pointer, 0UL, MathBlockCudaValueCodec.GetElementCount(protos[index]), inputs[index]);
                        if (index == 0 && injectRow >= 0 && offset >= 0)
                            Marshal.WriteInt32(hostSlab, offset + (injectRow * sizeof(float)), BitConverter.SingleToInt32Bits(injectValue));
                        nextSlot++;
                    }

                    var outputSlotOffset = slotBase + (nextSlot * MathBlockCudaSlotLayout.Size);
                    outputSlotOffsets[lane][step] = outputSlotOffset;
                    var plan = plansByLane[lane][step];
                    var layoutType = new MathBlockType(plan.OutputType.Kind, plan.OutputType.Unit, plan.OutputRows, plan.OutputColumns);
                    var outputOffset = outputPayloadOffsets[lane][step];
                    var scratchOffset = scratchOffsets[lane][step];
                    var outputPointer = outputOffset < 0 ? 0UL : deviceSlab + (ulong)outputOffset;
                    var scratchPointer = scratchOffset < 0 ? 0UL : deviceSlab + (ulong)scratchOffset;
                    MathBlockCudaValueCodec.WriteHeader(hostSlab, outputSlotOffset, outputPointer, scratchPointer, plan.ScratchBytes, plan.OutputCapacity, layoutType, valid: false);

                    var descriptor = hostSlab + stepsOffset + (step * StepBytes);
                    Marshal.WriteInt32(descriptor, 0, (int)contracts[step].Family);
                    Marshal.WriteInt32(descriptor, 4, contracts[step].Opcode);
                    Marshal.WriteInt32(descriptor, 8, firstInputSlot);
                    Marshal.WriteInt32(descriptor, 12, inputs.Length);
                    Marshal.WriteInt32(descriptor, 16, nextSlot);
                    nextSlot++;
                }
            });
    }

    private void UploadPointerArrays(int lanes, int steps)
    {
        var bytes = new UIntPtr((ulong)(lanes * sizeof(long)));
        for (var lane = 0; lane < lanes; lane++)
            Marshal.WriteInt64(hostPointerStaging, lane * sizeof(long), unchecked((long)(deviceSlab + (ulong)laneStepsOffsets[lane])));
        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(deviceStepPointers, hostPointerStaging, bytes), "cuMemcpyHtoD");
        for (var lane = 0; lane < lanes; lane++)
            Marshal.WriteInt64(hostPointerStaging, lane * sizeof(long), unchecked((long)(deviceSlab + (ulong)laneSlotBaseOffsets[lane])));
        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(deviceSlotPointers, hostPointerStaging, bytes), "cuMemcpyHtoD");

        Marshal.WriteInt32(argumentBoxes[0], 3);
        Marshal.WriteInt64(argumentBoxes[1], unchecked((long)deviceStepPointers));
        Marshal.WriteInt64(argumentBoxes[2], unchecked((long)deviceSlotPointers));
        Marshal.WriteInt32(argumentBoxes[3], steps);
        Marshal.WriteInt32(argumentBoxes[4], 0);
        Marshal.WriteInt32(argumentBoxes[5], 0);
        Marshal.WriteInt32(argumentBoxes[6], 0);
        Marshal.WriteInt32(argumentBoxes[7], 0);
    }

    private void EnsureMetadata(int lanes, int steps)
    {
        if (laneStepsOffsets.Length >= lanes && outputSlotOffsets.Length >= lanes && outputSlotOffsets[0].Length == steps)
            return;
        laneStepsOffsets = new int[lanes];
        laneSlotBaseOffsets = new int[lanes];
        inputPayloadOffsets = new int[lanes][][];
        inputSlotOffsets = new int[lanes][][];
        firstInputCounts = new int[lanes][];
        outputSlotOffsets = new int[lanes][];
        outputPayloadOffsets = new int[lanes][];
        outputPayloadByteCounts = new int[lanes][];
        scratchOffsets = new int[lanes][];
        plansByLane = new MathBlockCudaOperationPlan[lanes][];
        for (var lane = 0; lane < lanes; lane++)
        {
            inputPayloadOffsets[lane] = new int[steps][];
            inputSlotOffsets[lane] = new int[steps][];
            for (var step = 0; step < steps; step++)
            {
                inputPayloadOffsets[lane][step] = [];
                inputSlotOffsets[lane][step] = [];
            }

            firstInputCounts[lane] = new int[steps];
            outputSlotOffsets[lane] = new int[steps];
            outputPayloadOffsets[lane] = new int[steps];
            outputPayloadByteCounts[lane] = new int[steps];
            scratchOffsets[lane] = new int[steps];
            plansByLane[lane] = new MathBlockCudaOperationPlan[steps];
        }
    }

    private void EnsureHostSlab(int required)
    {
        if (hostCapacity >= required)
            return;
        if (hostSlab != IntPtr.Zero)
            Marshal.FreeHGlobal(hostSlab);
        hostSlab = Marshal.AllocHGlobal(required);
        hostCapacity = required;
    }

    private void EnsureSnapshotSlab(int required)
    {
        if (snapshotCapacity >= required)
            return;
        if (hostSnapshotSlab != IntPtr.Zero)
            Marshal.FreeHGlobal(hostSnapshotSlab);
        hostSnapshotSlab = Marshal.AllocHGlobal(required);
        snapshotCapacity = required;
    }

    private void EnsureDeviceSlab(int required)
    {
        if (deviceCapacity >= required)
            return;
        if (deviceSlab != 0UL)
            _ = VectorBlockDriver.cuMemFree(deviceSlab);
        VectorBlockDriver.Require(VectorBlockDriver.cuMemAlloc(out deviceSlab, new UIntPtr((ulong)required)), "cuMemAlloc");
        deviceCapacity = required;
    }

    private void EnsurePointerArrays(int lanes)
    {
        if (pointerCapacity >= lanes)
            return;
        if (hostPointerStaging != IntPtr.Zero)
            Marshal.FreeHGlobal(hostPointerStaging);
        if (deviceStepPointers != 0UL)
            _ = VectorBlockDriver.cuMemFree(deviceStepPointers);
        if (deviceSlotPointers != 0UL)
            _ = VectorBlockDriver.cuMemFree(deviceSlotPointers);
        var bytes = new UIntPtr((ulong)(lanes * sizeof(long)));
        hostPointerStaging = Marshal.AllocHGlobal(lanes * sizeof(long));
        VectorBlockDriver.Require(VectorBlockDriver.cuMemAlloc(out deviceStepPointers, bytes), "cuMemAlloc");
        VectorBlockDriver.Require(VectorBlockDriver.cuMemAlloc(out deviceSlotPointers, bytes), "cuMemAlloc");
        pointerCapacity = lanes;
    }

    private static int ReadCheckedCount(IntPtr arena, int slotOffset)
    {
        var count = Marshal.ReadInt32(arena, slotOffset + MathBlockCudaSlotLayout.CountOffset);
        var capacity = Marshal.ReadInt32(arena, slotOffset + MathBlockCudaSlotLayout.CapacityOffset);
        if (count < 0 || count > capacity)
            throw new InvalidOperationException("The CUDA result count exceeds its arena capacity.");
        return count;
    }

    private static int Align(int value) => checked((value + Alignment - 1) & -Alignment);

    private static int Allocate(ref int cursor, int bytes)
    {
        if (bytes == 0)
            return -1;
        cursor = Align(cursor);
        var offset = cursor;
        cursor = checked(cursor + bytes);
        return offset;
    }

    private static unsafe void ClearMemory(IntPtr memory, int bytes) =>
        NativeMemory.Clear((void*)memory, (nuint)bytes);
}
