using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Blocks CUDAProgram contract.</summary>
public sealed partial class MathBlocksCUDAProgram : IDisposable
{
    private const int SlotSize = MathBlockCudaSlotLayout.Size;

    private readonly Lock stateLock = new();
    private readonly MathBlockProgram program;
    private readonly MathBlocksCudaOptions options;
    private readonly MathBlockDomainOptions domainOptions;
    private readonly IReadOnlyList<MathBlockCudaLaunch> launches;
    private readonly int[] slotOffsets;
    private readonly int[] payloadOffsets;
    private readonly int[] payloadCapacities;
    private readonly MathBlockType[] resolvedTypes;
    private readonly int[] inputPointerOffsets;
    private readonly IntPtr[] graphNodes;
    private readonly List<KernelArgumentStorage> kernelArguments;
    private readonly int arenaSize;
    private readonly int downloadArenaOffset;
    private readonly int downloadArenaSize;
    private ulong deviceArena;
    private IntPtr uploadArena;
    private IntPtr downloadArena;
    private IntPtr stream;
    private IntPtr graph;
    private IntPtr executable;
    private bool inputsUploaded;
    private bool executionInFlight;
    private bool disposed;
    private readonly MathBlocksCudaKernelModule.ModuleState? counterModule;
    private IReadOnlyDictionary<string, long> nonConverged = EmptyNonConverged;

    private static readonly IReadOnlyDictionary<string, long> EmptyNonConverged =
        new System.Collections.ObjectModel.ReadOnlyDictionary<string, long>(new Dictionary<string, long>(StringComparer.Ordinal));

    private MathBlocksCUDAProgram(
        MathBlockProgram program,
        MathBlocksCudaOptions options,
        MathBlockDomainOptions domainOptions,
        IReadOnlyList<MathBlockCudaLaunch> launches,
        int[] slotOffsets,
        int[] payloadOffsets,
        int[] payloadCapacities,
        MathBlockType[] resolvedTypes,
        int[] inputPointerOffsets,
        IntPtr[] graphNodes,
        List<KernelArgumentStorage> kernelArguments,
        int arenaSize,
        int downloadArenaOffset,
        int downloadArenaSize,
        ulong deviceArena,
        IntPtr uploadArena,
        IntPtr downloadArena,
        IntPtr stream,
        IntPtr graph,
        IntPtr executable,
        bool inputsUploaded)
    {
        this.program = program;
        this.options = options;
        this.domainOptions = domainOptions;
        this.launches = launches;
        this.slotOffsets = slotOffsets;
        this.payloadOffsets = payloadOffsets;
        this.payloadCapacities = payloadCapacities;
        this.resolvedTypes = resolvedTypes;
        this.inputPointerOffsets = inputPointerOffsets;
        this.graphNodes = graphNodes;
        this.kernelArguments = kernelArguments;
        this.arenaSize = arenaSize;
        this.downloadArenaOffset = downloadArenaOffset;
        this.downloadArenaSize = downloadArenaSize;
        this.deviceArena = deviceArena;
        this.uploadArena = uploadArena;
        this.downloadArena = downloadArena;
        this.stream = stream;
        this.graph = graph;
        this.executable = executable;
        this.inputsUploaded = inputsUploaded;
        OperationNodeCount = CountOperationNodes(program.PlanNodes);
        MaximumParallelWidth = CalculateMaximumParallelWidth(program.PlanNodes);
        if (HasNonConvergenceCounters(program.PlanNodes))
            counterModule = MathBlocksCudaKernelModule.GetState(options.DeviceOrdinal, domainOptions);
    }

    // Whether any operation of the program can end without converging; only then does an execution zero and read the counters.
    private static bool HasNonConvergenceCounters(IReadOnlyList<MathBlockProgramNode> nodes)
    {
        var counted = new HashSet<string>(MathBlockCudaDevicePrelude.CountedIdentities, StringComparer.Ordinal);
        foreach (var node in nodes)
        {
            if (node.Kind == MathBlockProgramNodeKind.Operation && counted.Contains(node.OperationIdentity!))
                return true;
        }

        return false;
    }

    /// <summary>Gets, by operation identity, the evaluations of the latest synchronized execution that ended without converging; empty when there are none.</summary>
    /// <remarks>
    /// Each execution zeroes the module's counters before the launch, and the read after the synchronization fills this value. The counters belong to the
    /// compiled device module, which programs with the same <see cref="MathBlocksCudaOptions.DeviceOrdinal"/> and domain options share; <see cref="ExecuteWithDiagnostics"/>
    /// holds the module for the whole execution, so concurrent programs do not mix their counts, and a launch through <see cref="ExecuteResident"/> alone gives
    /// no such guarantee.
    /// </remarks>
    public IReadOnlyDictionary<string, long> NonConvergedEvaluations
    {
        get
        {
            lock (stateLock)
                return nonConverged;
        }
    }

    /// <summary>Gets the launch options the program was compiled with.</summary>
    public MathBlocksCudaOptions Options => options;

    /// <summary>Gets the domain limits the program was compiled with.</summary>
    public MathBlockDomainOptions DomainOptions => domainOptions;

    /// <summary>Gets the precision the program was compiled for.</summary>
    public MathBlockPrecision Precision => domainOptions.Precision;

    /// <summary>Gets the route of <see cref="MathBlockPrecision.Double"/> the program was compiled for, or null when <see cref="Precision"/> is Single.</summary>
    public MathBlockDoubleRoute? DoubleRoute => domainOptions.Precision == MathBlockPrecision.Double ? domainOptions.DoubleRoute : null;

    /// <summary>Gets the launch geometry of each kernel launch, fixed when the program is compiled from its planned row counts.</summary>
    public IReadOnlyList<MathBlockCudaLaunch> Launches => launches;

    /// <summary>Gets the program fingerprint value.</summary>
    public string ProgramFingerprint => program.Fingerprint;
    /// <summary>Gets the operation node count value.</summary>
    public int OperationNodeCount { get; }
    /// <summary>Gets the maximum parallel width value.</summary>
    public int MaximumParallelWidth { get; }
    /// <summary>Gets the graph instantiation count value.</summary>
    public int GraphInstantiationCount => 1;
    /// <summary>Gets the graph launch count value.</summary>
    public int GraphLaunchCount { get; private set; }
    /// <summary>Gets the synchronization count value.</summary>
    public int SynchronizationCount { get; private set; }
    /// <summary>Gets the host input write count value.</summary>
    public int HostInputWriteCount { get; private set; }
    /// <summary>Gets the host output read count value.</summary>
    public int HostOutputReadCount { get; private set; }
    /// <summary>Gets the host to device transfer count value.</summary>
    public int HostToDeviceTransferCount { get; private set; }
    /// <summary>Gets the device to host transfer count value.</summary>
    public int DeviceToHostTransferCount { get; private set; }
    /// <summary>Gets the host to device bytes per execution value.</summary>
    public int HostToDeviceBytesPerExecution => arenaSize;
    /// <summary>Gets the device to host bytes per execution value.</summary>
    public int DeviceToHostBytesPerExecution => downloadArenaSize;
    /// <summary>Gets the number of nodes dispatched on CoreCLR.</summary>
    public int CoreCLRNodeDispatchCount => 0;

    /// <summary>Copies named inputs into the resident CUDA staging buffers.</summary>
    public void UploadInputs(IReadOnlyDictionary<string, MathBlockValue> inputs)
    {
        ArgumentNullException.ThrowIfNull(inputs);
        lock (stateLock)
        {
            ThrowIfDisposed();
            if (executionInFlight)
                throw new InvalidOperationException("CUDA input cannot change during execution.");
            MathBlockPrecisionSupport.RequireValues(inputs.Values, Precision);
            foreach (var node in program.PlanNodes)
            {
                if (node.Kind != MathBlockProgramNodeKind.Input)
                    continue;
                if (!inputs.TryGetValue(node.Name!, out var value))
                    throw new KeyNotFoundException($"Program input '{node.Name}' is missing.");
                if (!node.Type.Accepts(value.Type))
                {
                    throw new InvalidOperationException(
                        $"Program input '{node.Name}' requires '{node.Type}', but received '{value.Type}'.");
                }
                var payloadPointer = payloadOffsets[node.Index] < 0
                    ? 0ul
                    : checked(deviceArena + (ulong)payloadOffsets[node.Index]);
                MathBlockCudaValueCodec.WriteValue(
                    uploadArena,
                    slotOffsets[node.Index],
                    payloadOffsets[node.Index],
                    payloadPointer,
                    0ul,
                    payloadCapacities[node.Index],
                    value);
                HostInputWriteCount++;
            }
            inputsUploaded = true;
        }
    }

    /// <summary>Runs the resident graph and downloads named outputs.</summary>
    public IReadOnlyDictionary<string, MathBlockValue> Execute(
        IReadOnlyDictionary<string, MathBlockValue> inputs) => ExecuteWithDiagnostics(inputs).Outputs;

    /// <summary>Runs the resident graph, downloads named outputs, and reports the evaluations that ended without converging.</summary>
    public MathBlockExecutionResult ExecuteWithDiagnostics(
        IReadOnlyDictionary<string, MathBlockValue> inputs)
    {
        ArgumentNullException.ThrowIfNull(inputs);
        lock (stateLock)
        {
            UploadInputs(inputs);
            if (counterModule is null)
            {
                ExecuteResident();
                return new MathBlockExecutionResult(ReadOutputs(), EmptyNonConverged, Precision, DoubleRoute);
            }

            lock (counterModule.CountsLock)
            {
                ExecuteResident();
                var outputs = ReadOutputs();
                return new MathBlockExecutionResult(outputs, nonConverged, Precision, DoubleRoute);
            }
        }
    }

    /// <summary>Launches the resident graph without downloading outputs.</summary>
    public void ExecuteResident()
    {
        lock (stateLock)
        {
            ThrowIfDisposed();
            if (!inputsUploaded)
                throw new InvalidOperationException("CUDA inputs are not available.");
            MathBlocksCudaNative.EnsureContext(options.DeviceOrdinal);
            if (counterModule is not null)
            {
                MathBlocksCudaNative.ThrowIfFailed(
                    MathBlocksCudaNative.cuMemsetD8OnStream(counterModule.CountsPointer, 0, new UIntPtr((uint)counterModule.CountsBytes), stream),
                    "cuMemsetD8Async(mathblocks non-convergence counters)");
            }
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuGraphLaunch(executable, stream),
                "cuGraphLaunch(mathblocks)");
            executionInFlight = true;
            GraphLaunchCount++;
            HostToDeviceTransferCount++;
            DeviceToHostTransferCount++;
        }
    }

    /// <summary>Waits for an in-flight resident graph execution.</summary>
    public void Synchronize()
    {
        lock (stateLock)
        {
            ThrowIfDisposed();
            if (!executionInFlight)
                return;
            MathBlocksCudaNative.EnsureContext(options.DeviceOrdinal);
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuStreamSynchronize(stream),
                "cuStreamSynchronize(mathblocks)");
            executionInFlight = false;
            SynchronizationCount++;
            ReadNonConvergence();
        }
    }

    /// <summary>Reads a formula or typed MathBlocks program from the supplied document.</summary>
    /// <exception cref="InvalidOperationException">A result of the execution needs more elements than it was planned with.</exception>
    public IReadOnlyDictionary<string, MathBlockValue> ReadOutputs()
    {
        lock (stateLock)
        {
            ThrowIfDisposed();
            if (executionInFlight)
                SynchronizeCore();
            var outputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
            var anyInvalid = false;
            foreach (var output in program.OutputNodeIndexes)
            {
                var value = MathBlockCudaValueCodec.ReadValue(
                    downloadArena,
                    checked(slotOffsets[output.Value] - downloadArenaOffset),
                    payloadOffsets[output.Value] < 0
                        ? -1
                        : checked(payloadOffsets[output.Value] - downloadArenaOffset),
                    resolvedTypes[output.Value]);
                anyInvalid |= !value.IsValid;
                outputs.Add(output.Key, program.PlannedOutput(output.Value, value));
                HostOutputReadCount++;
            }
            // Before the first launch the device arena holds no slot headers yet.
            if (anyInvalid && GraphLaunchCount > 0)
                ThrowIfANodeDidNotFit();
            return outputs;
        }
    }

    /// <summary>Releases CUDA graph, stream, and memory resources.</summary>
    public void Dispose()
    {
        lock (stateLock)
        {
            if (disposed)
                return;
            MathBlocksCudaNative.EnsureContext(options.DeviceOrdinal);
            if (executionInFlight)
            {
                _ = MathBlocksCudaNative.cuStreamSynchronize(stream);
                executionInFlight = false;
            }
            disposed = true;
            if (executable != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuGraphExecDestroy(executable);
            if (graph != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuGraphDestroy(graph);
            if (stream != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuStreamDestroy(stream);
            foreach (ref readonly var storage in CollectionsMarshal.AsSpan(kernelArguments))
                storage.Dispose();
            if (deviceArena != 0ul)
                _ = MathBlocksCudaNative.cuMemFree(deviceArena);
            if (uploadArena != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuMemFreeHost(uploadArena);
            if (downloadArena != IntPtr.Zero)
                _ = MathBlocksCudaNative.cuMemFreeHost(downloadArena);
            deviceArena = 0ul;
            uploadArena = IntPtr.Zero;
            downloadArena = IntPtr.Zero;
            executable = IntPtr.Zero;
            graph = IntPtr.Zero;
            stream = IntPtr.Zero;
        }
    }

    // The node whose result did not fit is often an intermediate one, whose consumers are then plainly invalid. Only the outputs are downloaded,
    // so the slots of the operation nodes are read from the device, in plan order, and only after an invalid output.
    private unsafe void ThrowIfANodeDidNotFit()
    {
        MathBlocksCudaNative.EnsureContext(options.DeviceOrdinal);
        MathBlockCudaSlotDescriptor slot = default;
        foreach (var node in program.PlanNodes)
        {
            if (node.Kind != MathBlockProgramNodeKind.Operation)
                continue;
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuMemcpyDtoH(
                    (IntPtr)(&slot),
                    checked(deviceArena + (ulong)slotOffsets[node.Index]),
                    new UIntPtr((uint)sizeof(MathBlockCudaSlotDescriptor))),
                "cuMemcpyDtoH(mathblocks slot)");
            if (slot.Valid == 0 && MathBlockCudaValueCodec.DidNotFit(slot, resolvedTypes[node.Index].Kind))
                throw MathBlockCudaValueCodec.ResultDidNotFit(slot, node.OperationIdentity);
        }
    }

    private void SynchronizeCore()
    {
        MathBlocksCudaNative.EnsureContext(options.DeviceOrdinal);
        MathBlocksCudaNative.ThrowIfFailed(
            MathBlocksCudaNative.cuStreamSynchronize(stream),
            "cuStreamSynchronize(mathblocks)");
        executionInFlight = false;
        SynchronizationCount++;
        ReadNonConvergence();
    }

    // Reads the module's counters, which the synchronized execution filled, into nonConverged by operation identity.
    private void ReadNonConvergence()
    {
        if (counterModule is null)
            return;
        var counts = new long[counterModule.CountsBytes / sizeof(long)];
        var handle = GCHandle.Alloc(counts, GCHandleType.Pinned);
        try
        {
            MathBlocksCudaNative.ThrowIfFailed(
                MathBlocksCudaNative.cuMemcpyDtoH(handle.AddrOfPinnedObject(), counterModule.CountsPointer, new UIntPtr((uint)counterModule.CountsBytes)),
                "cuMemcpyDtoH(mathblocks non-convergence counters)");
        }
        finally
        {
            handle.Free();
        }

        var identities = MathBlockCudaDeviceModule.OperationIdentities;
        var result = new Dictionary<string, long>(StringComparer.Ordinal);
        for (var index = 0; index < counts.Length && index < identities.Count; index++)
        {
            if (counts[index] != 0)
                result[identities[index]] = counts[index];
        }

        nonConverged = result.Count == 0 ? EmptyNonConverged : new System.Collections.ObjectModel.ReadOnlyDictionary<string, long>(result);
    }

    private static int[] CreateFilledIntArray(int count, int value)
    {
        var result = new int[count];
        for (var index = 0; index < count; index++)
            result[index] = value;
        return result;
    }

    private static int CountOperationNodes(IReadOnlyList<MathBlockProgramNode> nodes)
    {
        var result = 0;
        for (var index = 0; index < nodes.Count; index++)
            if (nodes[index].Kind == MathBlockProgramNodeKind.Operation)
                result++;
        return result;
    }

    private void ThrowIfDisposed()
    {
        ObjectDisposedException.ThrowIf(disposed, this);
    }
}
