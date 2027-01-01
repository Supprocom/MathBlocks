using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>The slot arena of one call on one input set, on the device, with the launches and the readback of its outputs.</summary>
internal sealed class VectorBlockRun : IDisposable
{
    private const int Alignment = 16;
    private const int StepBytes = 5 * sizeof(int);
    private const int LaunchesPerCell = 7;

    private readonly Action<IntPtr> launch;
    private readonly Action begin;
    private readonly Func<float> end;
    private readonly VectorBlockCall call;
    private readonly MathBlockCudaOperationPlan[] plans;
    private readonly int[] outputSlotOffsets;
    private readonly int[] outputPayloadOffsets;
    private readonly int[] outputPayloadByteCounts;
    private readonly int[] scratchOffsets;
    private readonly int[] firstInputCounts;
    private readonly int[][] inputPayloadOffsets;
    private readonly int[][] inputSlotOffsets;
    private readonly int nonScratchBytes;
    private readonly int arenaBytes;
    private readonly IntPtr hostArena;
    private readonly ulong deviceArena;
    private readonly int slotBaseOffset;
    private readonly IntPtr argumentBlock;
    private readonly IntPtr[] argumentBoxes;

    /// <summary>Gets the CUDA operation family shared by every step of the run.</summary>
    internal int Family { get; }

    /// <summary>Gets the scratch bytes each dispatch was planned with.</summary>
    internal int[] ScratchBytes { get; }

#pragma warning disable MA0051
    internal VectorBlockRun(VectorBlockDevice device, VectorBlockCall call, MathBlockValue[][] inputs)
        : this(device, call, inputs, null)
    {
    }

    /// <summary>
    /// Builds the run; a plan needs valid inputs, so a dispatch whose operands include an invalid value is planned and sized from <paramref name="prototypes"/> (valid operands of the same types and
    /// lengths) while the slots are written from <paramref name="inputs"/>.
    /// </summary>
    internal VectorBlockRun(VectorBlockDevice device, VectorBlockCall call, MathBlockValue[][] inputs, MathBlockValue[][]? prototypes)
        : this(device, call, inputs, prototypes, null)
    {
    }

    /// <summary>
    /// Builds the run as above, and gives each dispatch exactly <paramref name="scratchBytes"/> of scratch when given (for a window form, one block's scratch per lane),
    /// while the payloads and the output are planned from <paramref name="prototypes"/> as before.
    /// </summary>
    internal VectorBlockRun(VectorBlockDevice device, VectorBlockCall call, MathBlockValue[][] inputs, MathBlockValue[][]? prototypes, long[]? scratchBytes)
    {
        begin = device.Begin;
        end = device.End;
        this.call = call;
        var steps = call.Contracts.Length;
        plans = new MathBlockCudaOperationPlan[steps];
        var contracts = new MathBlockCudaOperationContract[steps];
        ScratchBytes = new int[steps];
        var slotCount = 0;
        for (var step = 0; step < steps; step++)
        {
            contracts[step] = MathBlockCudaDeviceModule.GetOperation(call.Contracts[step]);
            plans[step] = contracts[step].PlanCUDA(prototypes?[step] ?? inputs[step]);
            ScratchBytes[step] = scratchBytes is null ? plans[step].ScratchBytes : checked((int)scratchBytes[step]);
            slotCount += inputs[step].Length + 1;
        }

        var family = (int)contracts[0].Family;
        for (var step = 1; step < steps; step++)
        {
            if ((int)contracts[step].Family != family)
                throw new NotSupportedException($"VectorBlockRun expects a single operation family per call, found {contracts[0].Family} and {contracts[step].Family}.");
        }

        Family = family;
        launch = device.Launch;

        var slotBase = Align(steps * StepBytes);
        slotBaseOffset = slotBase;
        var cursor = slotBase + slotCount * MathBlockCudaSlotLayout.Size;
        var inputOffsets = new int[steps][];
        inputPayloadOffsets = inputOffsets;
        inputSlotOffsets = new int[steps][];
        scratchOffsets = new int[steps];
        firstInputCounts = new int[steps];
        outputPayloadOffsets = new int[steps];
        outputPayloadByteCounts = new int[steps];
        outputSlotOffsets = new int[steps];
        for (var step = 0; step < steps; step++)
        {
            inputOffsets[step] = new int[inputs[step].Length];
            for (var index = 0; index < inputs[step].Length; index++)
            {
                var value = prototypes?[step][index] ?? inputs[step][index];
                var elementCount = MathBlockCudaValueCodec.GetElementCount(value);
                if (index == 0)
                    firstInputCounts[step] = elementCount;
                inputOffsets[step][index] = Allocate(ref cursor, MathBlockCudaValueCodec.GetPayloadByteCount(value.Type.Kind, elementCount));
            }

            outputPayloadByteCounts[step] = MathBlockCudaValueCodec.GetPayloadByteCount(plans[step].OutputType.Kind, plans[step].OutputCapacity);
            outputPayloadOffsets[step] = Allocate(ref cursor, outputPayloadByteCounts[step]);
        }

        nonScratchBytes = Align(cursor);
        cursor = nonScratchBytes;
        for (var step = 0; step < steps; step++)
            scratchOffsets[step] = Allocate(ref cursor, ScratchBytes[step]);

        arenaBytes = Align(cursor);
        hostArena = Marshal.AllocHGlobal(nonScratchBytes);
        Clear(hostArena, nonScratchBytes);
        VectorBlockDriver.Require(VectorBlockDriver.cuMemAlloc(out deviceArena, new UIntPtr((ulong)arenaBytes)), "cuMemAlloc");
        if (arenaBytes > nonScratchBytes)
            VectorBlockDriver.Require(VectorBlockDriver.cuMemsetD8(deviceArena + (ulong)nonScratchBytes, 0, new UIntPtr((ulong)(arenaBytes - nonScratchBytes))), "cuMemsetD8");
        var nextSlot = 0;
        for (var step = 0; step < steps; step++)
        {
            var firstInputSlot = nextSlot;
            inputSlotOffsets[step] = new int[inputs[step].Length];
            for (var index = 0; index < inputs[step].Length; index++)
            {
                var offset = inputOffsets[step][index];
                var pointer = offset < 0 ? 0UL : deviceArena + (ulong)offset;
                inputSlotOffsets[step][index] = slotBase + nextSlot * MathBlockCudaSlotLayout.Size;
                MathBlockCudaValueCodec.WriteValue(hostArena, inputSlotOffsets[step][index], offset, pointer, 0UL, MathBlockCudaValueCodec.GetElementCount(prototypes?[step][index] ?? inputs[step][index]), inputs[step][index]);
                nextSlot++;
            }

            outputSlotOffsets[step] = slotBase + nextSlot * MathBlockCudaSlotLayout.Size;
            var layoutType = new MathBlockType(plans[step].OutputType.Kind, plans[step].OutputType.Unit, plans[step].OutputRows, plans[step].OutputColumns);
            var outputPointer = outputPayloadOffsets[step] < 0 ? 0UL : deviceArena + (ulong)outputPayloadOffsets[step];
            var scratchPointer = scratchOffsets[step] < 0 ? 0UL : deviceArena + (ulong)scratchOffsets[step];
            MathBlockCudaValueCodec.WriteHeader(hostArena, outputSlotOffsets[step], outputPointer, scratchPointer, plans[step].ScratchBytes, plans[step].OutputCapacity, layoutType, valid: false);
            var descriptor = hostArena + step * StepBytes;
            Marshal.WriteInt32(descriptor, 0, (int)contracts[step].Family);
            Marshal.WriteInt32(descriptor, 4, contracts[step].Opcode);
            Marshal.WriteInt32(descriptor, 8, firstInputSlot);
            Marshal.WriteInt32(descriptor, 12, inputs[step].Length);
            Marshal.WriteInt32(descriptor, 16, nextSlot);
            nextSlot++;
        }

        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(deviceArena, hostArena, new UIntPtr((ulong)nonScratchBytes)), "cuMemcpyHtoD");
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
        Marshal.WriteInt32(argumentBoxes[0], 2);
        Marshal.WriteInt64(argumentBoxes[1], unchecked((long)deviceArena));
        Marshal.WriteInt64(argumentBoxes[2], unchecked((long)(deviceArena + (ulong)slotBase)));
        Marshal.WriteInt32(argumentBoxes[3], steps);
        Marshal.WriteInt32(argumentBoxes[4], 0);
        Marshal.WriteInt32(argumentBoxes[5], 0);
        Marshal.WriteInt32(argumentBoxes[6], 0);
        Marshal.WriteInt32(argumentBoxes[7], 0);
        argumentBlock = Marshal.AllocHGlobal(argumentBoxes.Length * IntPtr.Size);
        for (var index = 0; index < argumentBoxes.Length; index++)
            Marshal.WriteIntPtr(argumentBlock, index * IntPtr.Size, argumentBoxes[index]);
    }
#pragma warning restore MA0051

    /// <summary>Launches the first <paramref name="steps"/> dispatches without waiting.</summary>
    internal void Launch(int steps)
    {
        Marshal.WriteInt32(argumentBoxes[3], steps);
        launch(argumentBlock);
    }

    /// <summary>
    /// Overwrites one row of a float operand's payload with a raw value and uploads the arena again, so a slot that is marked valid holds a row that is not finite, as a consumer's own slot can.
    /// </summary>
    internal void SetInputRow(int step, int input, int row, float value)
    {
        Marshal.WriteInt32(hostArena, inputPayloadOffsets[step][input] + row * sizeof(float), BitConverter.SingleToInt32Bits(value));
        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(deviceArena, hostArena, new UIntPtr((ulong)nonScratchBytes)), "cuMemcpyHtoD");
    }

    /// <summary>Overwrites the opcode of one dispatch and uploads the arena again, so the card takes an opcode that no contract has.</summary>
    internal void SetOpcode(int step, int opcode)
    {
        Marshal.WriteInt32(hostArena, step * StepBytes + sizeof(int), opcode);
        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(deviceArena, hostArena, new UIntPtr((ulong)nonScratchBytes)), "cuMemcpyHtoD");
    }

    /// <summary>Overwrites a scalar operand's value in its (valid) slot header with a raw value and uploads the arena again, as a consumer's own slot can hold.</summary>
    internal void SetInputScalar(int step, int input, float value)
    {
        Marshal.WriteInt32(hostArena, inputSlotOffsets[step][input] + MathBlockCudaSlotLayout.ScalarValueOffset, BitConverter.SingleToInt32Bits(value));
        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(deviceArena, hostArena, new UIntPtr((ulong)nonScratchBytes)), "cuMemcpyHtoD");
    }

    /// <summary>Rewrites operand 0 of every step in place, resets output headers and payloads, optionally injects one raw row, and uploads the arena.</summary>
    internal void ReplaceFirstVectorInput(MathBlockValue column, int injectRow = -1, float injectValue = 0f)
    {
        for (var step = 0; step < plans.Length; step++)
        {
            var offset = inputPayloadOffsets[step][0];
            var pointer = offset < 0 ? 0UL : deviceArena + (ulong)offset;
            MathBlockCudaValueCodec.WriteValue(hostArena, inputSlotOffsets[step][0], offset, pointer, 0UL, firstInputCounts[step], column);
            if (injectRow >= 0 && offset >= 0)
                Marshal.WriteInt32(hostArena, offset + injectRow * sizeof(float), BitConverter.SingleToInt32Bits(injectValue));

            var layoutType = new MathBlockType(plans[step].OutputType.Kind, plans[step].OutputType.Unit, plans[step].OutputRows, plans[step].OutputColumns);
            var outputPointer = outputPayloadOffsets[step] < 0 ? 0UL : deviceArena + (ulong)outputPayloadOffsets[step];
            var scratchPointer = scratchOffsets[step] < 0 ? 0UL : deviceArena + (ulong)scratchOffsets[step];
            MathBlockCudaValueCodec.WriteHeader(hostArena, outputSlotOffsets[step], outputPointer, scratchPointer, plans[step].ScratchBytes, plans[step].OutputCapacity, layoutType, valid: false);
            if (outputPayloadOffsets[step] >= 0 && outputPayloadByteCounts[step] > 0)
                Clear(hostArena + outputPayloadOffsets[step], outputPayloadByteCounts[step]);
        }

        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(deviceArena, hostArena, new UIntPtr((ulong)nonScratchBytes)), "cuMemcpyHtoD");
    }

    /// <summary>Runs every dispatch once and returns each output as a MathBlocks value; an invalid slot is an invalid value. The kernel marks each output valid and empty before its dispatch.</summary>
    internal MathBlockValue[] Execute()
    {
        Launch(call.Contracts.Length);
        VectorBlockDevice.Synchronize();
        return Download();
    }

    /// <summary>Gets the device address of the steps (the start of the arena).</summary>
    internal ulong StepsPointer => deviceArena;

    /// <summary>Gets the device address of the slots.</summary>
    internal ulong SlotsPointer => deviceArena + (ulong)slotBaseOffset;

    /// <summary>Reads the outputs of the dispatches that ran (by <see cref="Execute"/> or by a lane launch) as MathBlocks values.</summary>
    internal MathBlockValue[] Download()
    {
        VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyDtoH(hostArena, deviceArena, new UIntPtr((ulong)nonScratchBytes)), "cuMemcpyDtoH");
        var outputs = new MathBlockValue[plans.Length];
        for (var step = 0; step < outputs.Length; step++)
            outputs[step] = MathBlockCudaValueCodec.ReadValue(hostArena, outputSlotOffsets[step], outputPayloadOffsets[step], plans[step].OutputType);
        return outputs;
    }

    /// <summary>
    /// Times the first <see cref="VectorBlockCall.TimedSteps"/> dispatches with CUDA events: one warm-up launch, then the median of seven launches, in nanoseconds per row.
    /// </summary>
    internal float NanosecondsPerRow(int rows)
    {
        Launch(call.TimedSteps);
        VectorBlockDevice.Synchronize();
        var samples = new float[LaunchesPerCell];
        for (var index = 0; index < samples.Length; index++)
        {
            begin();
            Launch(call.TimedSteps);
            samples[index] = end();
        }

        return ProofTiming.Median(samples) / rows;
    }

    /// <summary>Frees the arena and the argument block.</summary>
    public void Dispose()
    {
        for (var index = 0; index < argumentBoxes.Length; index++)
            Marshal.FreeHGlobal(argumentBoxes[index]);
        Marshal.FreeHGlobal(argumentBlock);
        Marshal.FreeHGlobal(hostArena);
        _ = VectorBlockDriver.cuMemFree(deviceArena);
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

    // Clears unmanaged arena bytes in place without heap allocations.
    private static unsafe void Clear(IntPtr memory, int bytes) =>
        NativeMemory.Clear((void*)memory, (nuint)bytes);

    /// <summary>Gets the description of the run for a failure message.</summary>
    public override string ToString() => $"{call.Name} {call.Parameter}";
}
