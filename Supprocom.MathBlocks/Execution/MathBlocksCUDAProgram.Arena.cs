using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Cuda;

// Arena: device allocation, graph construction and rollback, the arena offsets and the kernel argument storage.
public sealed partial class MathBlocksCUDAProgram
{
    // Keep allocation, graph construction, and rollback in one auditable transaction.
#pragma warning disable MA0051
    internal static MathBlocksCUDAProgram Create(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs)
    {
        MathBlocksCudaNative.EnsureContext(0);
        var limits = MathBlocksCudaNative.GetDeviceLimits(0);
        var arenaPlan = PlanArenaForDevice(
            program,
            prototypeInputs,
            MathBlocksCudaOptions.Default,
            MathBlockDomainOptions.Default,
            enforceWindowBudget: false,
            limits.MultiprocessorCount);
        return Create(program, prototypeInputs, arenaPlan, MathBlocksCudaOptions.Default, MathBlockDomainOptions.Default, limits.MultiprocessorCount);
    }

    // CompileWithOptions: the options are checked before the device is touched where they can be (ranges, the window scratch
    // budget against the planned forms), then against the device and each compiled kernel.
    internal static MathBlocksCUDAProgram CreateWithOptions(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs,
        MathBlocksCudaOptions options,
        MathBlockDomainOptions domainOptions)
    {
        MathBlocksCudaOptionsValidator.ValidateRanges(options);
        _ = PlanArenaFor(program, prototypeInputs, options, domainOptions, enforceWindowBudget: true);
        MathBlocksCudaNative.EnsureContext(options.DeviceOrdinal);
        var limits = MathBlocksCudaNative.GetDeviceLimits(options.DeviceOrdinal);
        MathBlocksCudaOptionsValidator.ValidateDevice(options, limits);
        var arenaPlan = PlanArenaForDevice(program, prototypeInputs, options, domainOptions, enforceWindowBudget: true, limits.MultiprocessorCount);
        return Create(program, prototypeInputs, arenaPlan, options, domainOptions, limits.MultiprocessorCount);
    }

    private static MathBlocksCUDAProgram Create(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs,
        ArenaPlan arenaPlan,
        MathBlocksCudaOptions options,
        MathBlockDomainOptions domainOptions,
        int multiprocessorCount)
    {
        var plannedSlotOffsets = arenaPlan.SlotOffsets;
        var plannedPayloadOffsets = arenaPlan.PayloadOffsets;
        var payloadLayout = arenaPlan.Layout;
        var plannedPayloadCapacities = payloadLayout.Capacities;
        var plannedInputPointerOffsets = arenaPlan.InputPointerOffsets;
        var scratchOffsets = arenaPlan.ScratchOffsets;
        var plannedArenaSize = arenaPlan.ArenaSize;
        var plannedUploadSize = arenaPlan.UploadSize;
        var plannedClearedSize = arenaPlan.ClearedSize;
        var plannedDownloadArenaOffset = arenaPlan.DownloadArenaOffset;
        var plannedDownloadArenaSize = arenaPlan.DownloadArenaSize;
        var plannedGraphNodes = new IntPtr[program.PlanNodes.Count];
        var arguments = new List<KernelArgumentStorage>();
        var kernels = ResolveKernels(program, payloadLayout, options, domainOptions);

        var allocatedDeviceArena = 0ul;
        var allocatedUploadArena = IntPtr.Zero;
        var allocatedDownloadArena = IntPtr.Zero;
        var createdStream = IntPtr.Zero;
        var createdGraph = IntPtr.Zero;
        var createdExecutable = IntPtr.Zero;
        try
        {
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuMemAlloc(out allocatedDeviceArena, new UIntPtr(checked((uint)plannedArenaSize))),
                "cuMemAlloc(mathblocks arena)");
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuMemAllocHost(out allocatedUploadArena, new UIntPtr(checked((uint)plannedUploadSize))),
                "cuMemAllocHost(mathblocks upload arena)");
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuMemAllocHost(
                    out allocatedDownloadArena,
                    new UIntPtr(checked((uint)plannedDownloadArenaSize))),
                "cuMemAllocHost(mathblocks download arena)");
            ClearArena(allocatedUploadArena, plannedUploadSize);
            ClearArena(allocatedDownloadArena, plannedDownloadArenaSize);
            // UGG override: UGG7001
            // Why: CUDA driver API flag selecting a stream that does not synchronize with the legacy default stream.
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuStreamCreate(out createdStream, CudaStreamFlags.NonBlocking),
                "cuStreamCreate(mathblocks)");
            foreach (var node in program.PlanNodes)
            {
                var payloadPointer = plannedPayloadOffsets[node.Index] < 0
                    ? 0ul
                    : checked(allocatedDeviceArena + (ulong)plannedPayloadOffsets[node.Index]);
                var scratchPointer = scratchOffsets[node.Index] < 0
                    ? 0ul
                    : checked(allocatedDeviceArena + (ulong)scratchOffsets[node.Index]);
                MathBlockCudaValueCodec.WriteHeader(
                    allocatedUploadArena,
                    plannedSlotOffsets[node.Index],
                    payloadPointer,
                    scratchPointer,
                    plannedPayloadCapacities[node.Index],
                    payloadLayout.ResolvedTypes[node.Index],
                    valid: false);
                if (node.Kind == MathBlockProgramNodeKind.Constant)
                {
                    MathBlockCudaValueCodec.WriteValue(
                        allocatedUploadArena,
                        plannedSlotOffsets[node.Index],
                        plannedPayloadOffsets[node.Index],
                        payloadPointer,
                        scratchPointer,
                        plannedPayloadCapacities[node.Index],
                        node.Value);
                }
                else if (node.Kind == MathBlockProgramNodeKind.Input &&
                         prototypeInputs is not null &&
                         prototypeInputs.TryGetValue(node.RequiredName, out var prototype))
                {
                    MathBlockCudaValueCodec.WriteValue(
                        allocatedUploadArena,
                        plannedSlotOffsets[node.Index],
                        plannedPayloadOffsets[node.Index],
                        payloadPointer,
                        scratchPointer,
                        plannedPayloadCapacities[node.Index],
                        prototype);
                }
            }
            foreach (var node in program.PlanNodes)
            {
                if (node.Kind != MathBlockProgramNodeKind.Operation)
                    continue;
                WriteInputPointers(
                    allocatedUploadArena,
                    plannedInputPointerOffsets[node.Index],
                    allocatedDeviceArena,
                    plannedSlotOffsets,
                    node.Inputs);
            }

            // UGG override: UGG7001
            // Why: CUDA driver API flags argument is zero for cuGraphCreate; no optional creation flags are used.
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuGraphCreate(out createdGraph, CudaFlags.None),
                "cuGraphCreate(mathblocks)");
            var uploadCopy = MathBlocksCudaNative.MemoryCopy3D.HostToDevice(
                allocatedUploadArena,
                allocatedDeviceArena,
                plannedUploadSize);
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuGraphAddMemcpyNode(
                    out var uploadNode,
                    createdGraph,
                    null,
                    UIntPtr.Zero,
                    ref uploadCopy,
                    MathBlocksCudaNative.ContextFor(options.DeviceOrdinal)),
                "cuGraphAddMemcpyNode(mathblocks upload)");
            // What every kernel and the download depend on: the upload and, after it, the clearing of the operation payloads.
            var entryNode = uploadNode;
            if (plannedClearedSize > 0)
            {
                var clear = MathBlocksCudaNative.MemsetParameters.Bytes(
                    checked(allocatedDeviceArena + (ulong)plannedUploadSize),
                    plannedClearedSize);
                MathBlocksCudaNative.ThrowIfFailed(
                    MathBlocksCudaNative.cuGraphAddMemsetNode(
                        out entryNode,
                        createdGraph,
                        [uploadNode],
                        new UIntPtr(1),
                        ref clear,
                        MathBlocksCudaNative.ContextFor(options.DeviceOrdinal)),
                    "cuGraphAddMemsetNode(mathblocks results)");
            }
            foreach (var node in program.PlanNodes)
            {
                if (node.Kind != MathBlockProgramNodeKind.Operation || payloadLayout.AlwaysInvalid[node.Index])
                    continue;
                var kernel = kernels[node.Index];
                var launch = kernel.RowStriped
                    ? ResolveRowStripedLaunch(node, payloadLayout, options, enforceWindowBudget: false, domainOptions.Precision, multiprocessorCount).Launch
                    : new WindowLaunch(1, 0, 0);
                var inputPointers = checked(allocatedDeviceArena + (ulong)plannedInputPointerOffsets[node.Index]);
                var output = checked(allocatedDeviceArena + (ulong)plannedSlotOffsets[node.Index]);
                var dependencies = CreateKernelDependencies(node.Inputs, plannedGraphNodes, entryNode);
                var vectorRows = ResolveSplitRows(node, kernel, payloadLayout, options);
                if (vectorRows > 0)
                {
                    // A row-independent vector operation longer than one block: the head (one block) writes the header
                    // and the shape once, the rows (a grid sized from the row count) only clear validity, and the tail
                    // (one block, counts only) converts the counter. Each node depends on the one before it, and the
                    // consumers of the operation on the last, so no block reads or clears validity before the header
                    // is written and nothing reads the result before every row is done.
                    var head = AddKernelNode(
                        createdGraph, kernel.SplitFunction, 1, kernel.BlockX, kernel.Opcode, inputPointers, node.Inputs.Count,
                        output, VectorCudaBlockCatalog.HeadPhase, dependencies, arguments, node.OperationIdentity);
                    plannedGraphNodes[node.Index] = AddKernelNode(
                        createdGraph, kernel.SplitFunction,
                        (uint)VectorCudaBlockCatalog.GridX(vectorRows, options.BlockSize, options.MaximumGridX), kernel.BlockX,
                        kernel.Opcode, inputPointers, node.Inputs.Count, output, VectorCudaBlockCatalog.RowsPhase,
                        [head], arguments, node.OperationIdentity);
                    if (VectorCudaBlockCatalog.HasTail(kernel.Opcode))
                        plannedGraphNodes[node.Index] = AddKernelNode(
                            createdGraph, kernel.SplitFunction, 1, kernel.BlockX, kernel.Opcode, inputPointers,
                            node.Inputs.Count, output, VectorCudaBlockCatalog.TailPhase,
                            [plannedGraphNodes[node.Index]], arguments, node.OperationIdentity);
                    continue;
                }

                if (kernel.HeadFunction != IntPtr.Zero)
                {
                    // A window operation: the head (one block) writes the header, valid included, once; the rows (a grid)
                    // only clear validity, so each depends on the head and no block clears before valid is written.
                    var windowHead = AddKernelNode(
                        createdGraph, kernel.HeadFunction, 1, kernel.BlockX, kernel.Opcode, inputPointers,
                        node.Inputs.Count, output, launch.ScratchCapacity, dependencies, arguments, node.OperationIdentity);
                    dependencies = [windowHead];
                }

                plannedGraphNodes[node.Index] = AddKernelNode(
                    createdGraph, kernel.Function, (uint)launch.GridX, kernel.BlockX, kernel.Opcode, inputPointers,
                    node.Inputs.Count, output, kernel.ScratchCapacityArgument ? launch.ScratchCapacity : null,
                    dependencies, arguments, node.OperationIdentity);
            }

            var terminalDependencies = CreateTerminalDependencies(plannedGraphNodes, entryNode);
            var downloadCopy = MathBlocksCudaNative.MemoryCopy3D.DeviceToHost(
                checked(allocatedDeviceArena + (ulong)plannedDownloadArenaOffset),
                allocatedDownloadArena,
                plannedDownloadArenaSize);
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuGraphAddMemcpyNode(
                    out _,
                    createdGraph,
                    terminalDependencies,
                    new UIntPtr((uint)terminalDependencies.Length),
                    ref downloadCopy,
                    MathBlocksCudaNative.ContextFor(options.DeviceOrdinal)),
                "cuGraphAddMemcpyNode(mathblocks download)");

            // UGG override: UGG7001
            // Why: CUDA driver API flags argument is zero for standard graph instantiation without optional flags.
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuGraphInstantiateWithFlags(out createdExecutable, createdGraph, CudaLongFlags.None),
                "cuGraphInstantiate(mathblocks)");
            var staged = InputsAreStaged(program, prototypeInputs);
            return new MathBlocksCUDAProgram(
                program,
                options,
                domainOptions,
                arenaPlan.Launches,
                plannedSlotOffsets,
                plannedPayloadOffsets,
                plannedPayloadCapacities,
                payloadLayout.ResolvedTypes,
                plannedInputPointerOffsets,
                plannedGraphNodes,
                arguments,
                plannedUploadSize,
                plannedDownloadArenaOffset,
                plannedDownloadArenaSize,
                allocatedDeviceArena,
                allocatedUploadArena,
                allocatedDownloadArena,
                createdStream,
                createdGraph,
                createdExecutable,
                staged,
                scratchOffsets,
                arenaPlan.ScratchSizes,
                arenaPlan.SizeReads,
                staged ? prototypeInputs : null);
        }
        catch
        {
            if (createdExecutable != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuGraphExecDestroy(createdExecutable);
            if (createdGraph != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuGraphDestroy(createdGraph);
            if (createdStream != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuStreamDestroy(createdStream);
            foreach (ref readonly var storage in CollectionsMarshal.AsSpan(arguments))
                storage.Dispose();
            if (allocatedDeviceArena != 0ul)
                _ = MathBlocksCudaNative.cuMemFree(allocatedDeviceArena);
            if (allocatedUploadArena != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuMemFreeHost(allocatedUploadArena);
            if (allocatedDownloadArena != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuMemFreeHost(allocatedDownloadArena);
            throw;
        }
    }

#pragma warning restore MA0051
    private static IntPtr[] CreateKernelDependencies(
        IReadOnlyList<int> inputs,
        nint[] graphNodes,
        IntPtr entryNode)
    {
        var values = new IntPtr[inputs.Count + 1];
        var count = 0;
        for (var index = 0; index < inputs.Count; index++)
            AddUniqueDependency(values, ref count, graphNodes[inputs[index]]);
        AddUniqueDependency(values, ref count, entryNode);
        return CopyDependencies(values, count);
    }

    private static IntPtr[] CreateTerminalDependencies(
        nint[] graphNodes,
        IntPtr entryNode)
    {
        var values = new IntPtr[graphNodes.Length + 1];
        var count = 0;
        for (var index = 0; index < graphNodes.Length; index++)
            AddUniqueDependency(values, ref count, graphNodes[index]);
        AddUniqueDependency(values, ref count, entryNode);
        return CopyDependencies(values, count);
    }

    private static void AddUniqueDependency(IntPtr[] values, ref int count, IntPtr value)
    {
        if (value == IntPtr.Zero)
            return;
        for (var index = 0; index < count; index++)
            if (values[index] == value)
                return;
        values[count++] = value;
    }

    private static IntPtr[] CopyDependencies(IntPtr[] values, int count)
    {
        var result = new IntPtr[count];
        for (var index = 0; index < count; index++)
            result[index] = values[index];
        return result;
    }

    private static long AlignArenaOffset(long offset) => checked((offset + 7L) & ~7L);

    private static bool InputsAreStaged(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs)
    {
        if (program.Inputs.Count == 0)
            return true;
        if (prototypeInputs is null)
            return false;
        foreach (var input in program.Inputs.Keys)
            if (!prototypeInputs.ContainsKey(input))
                return false;
        return true;
    }

    private static unsafe void ClearArena(IntPtr arena, int size) =>
        new Span<byte>((void*)arena, size).Clear();

    private static unsafe void WriteInputPointers(
        IntPtr arena,
        int offset,
        ulong deviceArena,
        int[] slotOffsets,
        IReadOnlyList<int> inputs)
    {
        // UGG override: UGG4002
        // Why: the planner placed a table of 8-byte pointers at this offset of the arena it sized.
        var destination = (ulong*)((byte*)arena + offset);
        for (var index = 0; index < inputs.Count; index++)
            destination[index] = checked(deviceArena + (ulong)slotOffsets[inputs[index]]);
    }

    private sealed class KernelArgumentStorage : IDisposable
    {
        private readonly IntPtr[] values;
        private bool disposed;

        public KernelArgumentStorage(int opcode, ulong inputs, int inputCount, ulong output, int? scratchCapacity)
        {
            values = scratchCapacity is { } capacity
                ?
                [
                    AllocateInt32(opcode),
                    AllocatePointer(inputs),
                    AllocateInt32(inputCount),
                    AllocatePointer(output),
                    AllocateInt32(capacity)
                ]
                :
                [
                    AllocateInt32(opcode),
                    AllocatePointer(inputs),
                    AllocateInt32(inputCount),
                    AllocatePointer(output)
                ];
            PointerArray = Marshal.AllocHGlobal(IntPtr.Size * values.Length);
            for (var index = 0; index < values.Length; index++)
                Marshal.WriteIntPtr(PointerArray, index * IntPtr.Size, values[index]);
        }

        public IntPtr PointerArray { get; private set; }

        public void Dispose()
        {
            if (disposed)
                return;
            disposed = true;
            if (PointerArray != IntPtr.Zero)
                Marshal.FreeHGlobal(PointerArray);
            PointerArray = IntPtr.Zero;
            foreach (var value in values)
                Marshal.FreeHGlobal(value);
        }

        private static IntPtr AllocateInt32(int value)
        {
            var pointer = Marshal.AllocHGlobal(sizeof(int));
            Marshal.WriteInt32(pointer, value);
            return pointer;
        }

        private static IntPtr AllocatePointer(ulong value)
        {
            var pointer = Marshal.AllocHGlobal(sizeof(long));
            Marshal.WriteInt64(pointer, unchecked((long)value));
            return pointer;
        }
    }
}
