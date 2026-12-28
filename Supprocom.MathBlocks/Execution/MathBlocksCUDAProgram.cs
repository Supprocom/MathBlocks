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
    private readonly int uploadSize;
    private readonly int downloadArenaOffset;
    private readonly int downloadArenaSize;
    private ulong deviceArena;
    private IntPtr uploadArena;
    private IntPtr downloadArena;
    private IntPtr stream;
    private IntPtr graph;
    private IntPtr executable;
    private bool inputsUploaded;
    private readonly int[] plannedScratchOffsets;
    private readonly int[] plannedScratchSizes;
    // What the planner read of the inputs the scratch pointers in the upload arena were last checked for, and the second array an upload fills to compare with it.
    private readonly byte[] compiledSizeReads;
    private readonly byte[] sizeReads;
    private long[] checkedFacts;
    private long[] currentFacts;
    private bool factsAreChecked;
    private bool executionInFlight;
    private bool disposed;
    private readonly MathBlocksCudaKernelModule.ModuleState runtimeModule;
    private readonly MathBlocksCudaKernelModule.RuntimeLimits runtimeLimits;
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
        int uploadSize,
        int downloadArenaOffset,
        int downloadArenaSize,
        ulong deviceArena,
        IntPtr uploadArena,
        IntPtr downloadArena,
        IntPtr stream,
        IntPtr graph,
        IntPtr executable,
        bool inputsUploaded,
        int[] scratchOffsets,
        int[] scratchSizes,
        byte[] plannedSizeReads,
        IReadOnlyDictionary<string, MathBlockValue>? stagedInputs)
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
        this.uploadSize = uploadSize;
        this.downloadArenaOffset = downloadArenaOffset;
        this.downloadArenaSize = downloadArenaSize;
        this.deviceArena = deviceArena;
        this.uploadArena = uploadArena;
        this.downloadArena = downloadArena;
        this.stream = stream;
        this.graph = graph;
        this.executable = executable;
        this.inputsUploaded = inputsUploaded;
        plannedScratchOffsets = scratchOffsets;
        plannedScratchSizes = scratchSizes;
        compiledSizeReads = plannedSizeReads;
        sizeReads = CloneBytes(plannedSizeReads);
        checkedFacts = new long[program.PlanNodes.Count * FactsPerNode];
        currentFacts = new long[checkedFacts.Length];
        if (stagedInputs is not null)
        {
            FillFacts(program, stagedInputs, sizeReads, checkedFacts);
            factsAreChecked = true;
        }
        OperationNodeCount = CountOperationNodes(program.PlanNodes);
        MaximumParallelWidth = CalculateMaximumParallelWidth(program.PlanNodes);
        runtimeModule = MathBlocksCudaKernelModule.GetState(options.DeviceOrdinal, domainOptions);
        runtimeLimits = MathBlocksCudaKernelModule.RuntimeLimits.From(domainOptions);
        if (HasNonConvergenceCounters(program.PlanNodes))
            counterModule = runtimeModule;
    }

    // Whether any operation of the program can end without converging; only then does an execution zero and read the counters.
    private static bool HasNonConvergenceCounters(IReadOnlyList<MathBlockProgramNode> nodes)
    {
        var counted = new HashSet<string>(MathBlockCudaDevicePrelude.CountedIdentities, StringComparer.Ordinal);
        foreach (var node in nodes)
        {
            if (node.Kind == MathBlockProgramNodeKind.Operation && counted.Contains(node.RequiredOperationIdentity))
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
    internal MathBlockPrecision Precision => domainOptions.Precision;

    /// <summary>Gets the route of <see cref="MathBlockPrecision.Double"/> the program was compiled for, or null when <see cref="Precision"/> is Single.</summary>
    internal MathBlockDoubleRoute? DoubleRoute => domainOptions.Precision == MathBlockPrecision.Double ? domainOptions.DoubleRoute : null;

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
    public int HostToDeviceBytesPerExecution => uploadSize;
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
            // Nothing runs until a whole upload has succeeded.
            inputsUploaded = false;
            MathBlockPrecisionSupport.RequireValues(inputs.Values, Precision);
            foreach (var node in program.PlanNodes)
            {
                if (node.Kind == MathBlockProgramNodeKind.Input)
                {
                    if (!inputs.TryGetValue(node.RequiredName, out var value))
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
            }
            ApplyScratchPlan(inputs);
            inputsUploaded = true;
        }
    }

    // The scratch pointers follow the planner for the inputs of this upload.
    private void ApplyScratchPlan(IReadOnlyDictionary<string, MathBlockValue> inputs)
    {
        FillFacts(program, inputs, sizeReads, currentFacts);
        if (factsAreChecked && FactsEqual(currentFacts, checkedFacts))
            return;
        // Which values the planner reads can depend on the values: the inputs of the compiled plan together with those of this one.
        var reads = CloneBytes(compiledSizeReads);
        // Planned node by node: what throws for one operation takes the scratch of that operation and of those that depend on it.
        // The offsets of the arena are those of the compiled plan.
        var layout = ResolvePayloadLayout(program.PlanNodes, inputs, domainOptions: domainOptions, sizeReads: reads, refuseThrowingNodes: true);
        var lost = false;
        foreach (var node in program.PlanNodes)
        {
            if (node.Kind != MathBlockProgramNodeKind.Operation)
                continue;
            var needed = -1;
            if (!layout.AlwaysInvalid[node.Index])
            {
                try
                {
                    RecordScratchReads(program.PlanNodes, node, reads);
                    needed = ResolveScratchBytesOrMarkInvalid(
                        node, program.PlanNodes, layout, options, domainOptions, enforceWindowBudget: false);
                }
                catch (Exception exception) when (IsSizeRuleException(exception))
                {
                    needed = -1;
                }
            }
            if (plannedScratchOffsets[node.Index] < 0)
                continue;
            var fits = !layout.AlwaysInvalid[node.Index] && needed >= 0 && needed <= plannedScratchSizes[node.Index];
            lost |= !fits;
            var pointer = fits ? checked(deviceArena + (ulong)plannedScratchOffsets[node.Index]) : 0UL;
            WriteScratchPointer(uploadArena, slotOffsets[node.Index], pointer);
        }

        CopyBytes(reads, sizeReads);
        FillFacts(program, inputs, sizeReads, currentFacts);
        (checkedFacts, currentFacts) = (currentFacts, checkedFacts);
        // A value no size is recorded from can be what threw: with a node left without its scratch the next upload plans again.
        factsAreChecked = !lost;
    }

    // What a size rule throws for sizes and values outside what it can plan.
    private static bool IsSizeRuleException(Exception exception) =>
        exception is InvalidOperationException or ArgumentException or ArithmeticException or KeyNotFoundException
            or NotSupportedException or IndexOutOfRangeException;

    private static unsafe void WriteScratchPointer(IntPtr arena, int slotOffset, ulong pointer)
    {
        // UGG override: UGG4002
        // Why: the planner placed an 8-byte scratch pointer field at slotOffset + ScratchPointerOffset inside the arena it sized.
        *(ulong*)((byte*)arena + slotOffset + MathBlockCudaSlotLayout.ScratchPointerOffset) = pointer;
    }

    private static byte[] CloneBytes(byte[] source)
    {
        var copy = new byte[source.Length];
        CopyBytes(source, copy);
        return copy;
    }

    private static void CopyBytes(byte[] source, byte[] destination)
    {
        for (var index = 0; index < source.Length; index++)
            destination[index] = source[index];
    }

    private static bool FactsEqual(long[] left, long[] right)
    {
        for (var index = 0; index < left.Length; index++)
            if (left[index] != right[index])
                return false;
        return true;
    }

    // How a size reads a scalar input: its value, or only whether it is 0 or 1.
    private const byte ReadsValue = 1;
    private const byte ReadsEndpoint = 2;
    // UGG override: UGG7001
    // Why: each node stores 6 fixed long slots in facts (kind, count, rows, columns, and two value words for scalar, Boolean, or complex).
    private const int FactsPerNode = 6;

    // Records that the planner takes a size from the value of this node: the scalar inputs it comes from, through the scalar operations in between.
    private static void RecordSizeRead(IReadOnlyList<MathBlockProgramNode> nodes, int index, byte[]? reads, byte how)
    {
        // UGG override: UGG3105
        // Why: reads is null when dependency tracking is not requested, and MarkSizeRead returns false when the node is already recorded or invariant.
        if (reads is null || !MarkSizeRead(nodes, index, reads, how))
            return;
        // The nodes are walked with a stack of their own.
        var pending = new Stack<int>();
        pending.Push(index);
        while (pending.Count != 0)
        {
            var node = nodes[pending.Pop()];
            for (var input = 0; input < node.Inputs.Count; input++)
            {
                if (MarkSizeRead(nodes, node.Inputs[input], reads, ReadsValue))
                    pending.Push(node.Inputs[input]);
            }
        }
    }

    // Marks one node, and tells whether it is an operation marked now, whose inputs are then read too.
    private static bool MarkSizeRead(IReadOnlyList<MathBlockProgramNode> nodes, int index, byte[] reads, byte how)
    {
        if ((reads[index] & how) != 0)
            return false;
        var node = nodes[index];
        // UGG override: UGG3105
        // Why: a constant cannot change, and only a scalar, Boolean or complex input has a value that a size can come from.
        if (node.Kind == MathBlockProgramNodeKind.Constant ||
            (node.Kind == MathBlockProgramNodeKind.Input &&
             node.Type.Kind is not (MathBlockValueKind.Scalar or MathBlockValueKind.Boolean or MathBlockValueKind.Complex)))
        {
            return false;
        }
        reads[index] |= how;
        return node.Kind == MathBlockProgramNodeKind.Operation;
    }

    // Everything the planner reads of the inputs, one group of facts per input node: the kind, the element count, the rows and the columns, and the value of an
    // input a size comes from.
    private static void FillFacts(MathBlockProgram program, IReadOnlyDictionary<string, MathBlockValue> inputs, byte[] reads, long[] facts)
    {
        var nodes = program.PlanNodes;
        for (var index = 0; index < nodes.Count; index++)
        {
            var node = nodes[index];
            if (node.Kind != MathBlockProgramNodeKind.Input || !inputs.TryGetValue(node.RequiredName, out var value))
                continue;
            var at = index * FactsPerNode;
            facts[at] = (long)value.Type.Kind;
            facts[at + 1] = value.IsValid ? MathBlockCudaValueCodec.GetElementCount(value) : -1;
            facts[at + 2] = value.IsValid ? ValueShapeRows(value) : -1;
            facts[at + 3] = value.IsValid ? ValueShapeColumns(value) : -1;
            facts[at + 4] = 0;
            facts[at + 5] = 0;
            if (value.IsValid && reads[index] != 0)
                FillValueFacts(value, reads[index], facts, at + 4);
        }
    }

    private static void FillValueFacts(MathBlockValue value, byte how, long[] facts, int at)
    {
        // UGG override: UGG3105
        // Why: MarkSizeRead only marks scalar, Boolean, or complex inputs, and FillFacts already zeroes both value slots for all inputs.
        switch (value.Type.Kind)
        {
            case MathBlockValueKind.Scalar:
                var scalar = value.AsScalar();
                facts[at] = (how & ReadsValue) != 0 ? (uint)BitConverter.SingleToInt32Bits(scalar) : scalar is 0f or 1f ? 1 : 2;
                break;
            case MathBlockValueKind.Boolean:
                facts[at] = value.AsBoolean() ? 1 : 0;
                break;
            case MathBlockValueKind.Complex:
                var complex = value.AsComplex();
                facts[at] = BitConverter.DoubleToInt64Bits(complex.Real);
                facts[at + 1] = BitConverter.DoubleToInt64Bits(complex.Imaginary);
                break;
        }
    }

    // The exact values a size rule reads; reading one records where it comes from.
    private sealed class SizeValues(IReadOnlyList<MathBlockProgramNode> nodes, MathBlockProgramNode node, MathBlockValue?[] values, byte[]? reads)
        : IReadOnlyList<MathBlockValue?>
    {
        public int Count => values.Length;

        public MathBlockValue? this[int index]
        {
            get
            {
                RecordSizeRead(nodes, node.Inputs[index], reads, ReadsValue);
                return values[index];
            }
        }

        IEnumerator<MathBlockValue?> IEnumerable<MathBlockValue?>.GetEnumerator()
        {
            for (var index = 0; index < values.Length; index++)
                yield return this[index];
        }

        System.Collections.IEnumerator System.Collections.IEnumerable.GetEnumerator() => ((IEnumerable<MathBlockValue?>)this).GetEnumerator();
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
            runtimeModule.EnsureLimits(options.DeviceOrdinal, runtimeLimits);
            if (counterModule is not null)
            {
                MathBlocksCudaNative.ThrowIfFailed(
                    MathBlocksCudaNative.cuMemsetD8OnStream(counterModule.CountsPointer, byte.MinValue, new UIntPtr((uint)counterModule.CountsBytes), stream),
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
    public IReadOnlyDictionary<string, MathBlockValue> ReadOutputs()
    {
        lock (stateLock)
        {
            ThrowIfDisposed();
            if (executionInFlight)
                SynchronizeCore();
            var outputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
            foreach (var output in program.OutputNodeIndexes)
            {
                outputs.Add(
                    output.Key,
                    program.PlannedOutput(
                        output.Value,
                        MathBlockCudaValueCodec.ReadValue(
                            downloadArena,
                            checked(slotOffsets[output.Value] - downloadArenaOffset),
                            payloadOffsets[output.Value] < 0
                                ? -1
                                : checked(payloadOffsets[output.Value] - downloadArenaOffset),
                            resolvedTypes[output.Value])));
                HostOutputReadCount++;
            }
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
