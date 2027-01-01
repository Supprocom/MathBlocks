namespace Supprocom.MathBlocks.Cuda;

// Planning: program validation, payload capacity and shape resolution, and the arena plan.
public sealed partial class MathBlocksCUDAProgram
{
    // The planning of Create up to (not including) its first device call: it validates the program, resolves every node's payload
    // layout from the prototype inputs, and lays out the arena (payloads, input pointers, scratch). It throws what Create throws
    // before it touches the device, so a caller without a device can run it for any program.
#pragma warning disable MA0051
    internal static ArenaPlan PlanArena(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs) =>
        PlanArenaFor(program, prototypeInputs, MathBlocksCudaOptions.Default, MathBlockDomainOptions.Default, enforceWindowBudget: false);

    // The same planning for the given launch options. With enforceWindowBudget (CompileWithOptions) a window scratch budget below
    // one block of a window form is an error; without it (Compile) such a form runs on one block over the budget, as before.
    internal static ArenaPlan PlanArenaFor(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs,
        MathBlocksCudaOptions options,
        MathBlockDomainOptions domainOptions,
        bool enforceWindowBudget,
        byte[]? reads = null) =>
        PlanArenaForDeviceCore(program, prototypeInputs, options, domainOptions, enforceWindowBudget, multiprocessorCount: 0, reads);

    internal static ArenaPlan PlanArenaForDevice(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs,
        MathBlocksCudaOptions options,
        MathBlockDomainOptions domainOptions,
        bool enforceWindowBudget,
        int multiprocessorCount) =>
        PlanArenaForDeviceCore(program, prototypeInputs, options, domainOptions, enforceWindowBudget, multiprocessorCount, reads: null);

    private static ArenaPlan PlanArenaForDeviceCore(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs,
        MathBlocksCudaOptions options,
        MathBlockDomainOptions domainOptions,
        bool enforceWindowBudget,
        int multiprocessorCount,
        byte[]? reads)
    {
        ValidateProgram(program);
        reads ??= new byte[program.PlanNodes.Count];
        // A precision that an operation of the program does not support, or a value of another precision, fails here, before anything is planned.
        var precision = domainOptions.Precision;
        MathBlockPrecisionSupport.Require(program, precision);
        if (prototypeInputs is not null)
            MathBlockPrecisionSupport.RequireValues(prototypeInputs.Values, precision);

        var plannedSlotOffsets = new int[program.PlanNodes.Count];
        var plannedPayloadOffsets = CreateFilledIntArray(program.PlanNodes.Count, -1);
        var payloadLayout = ResolvePayloadLayout(program.PlanNodes, prototypeInputs, domainOptions: domainOptions, sizeReads: reads);
        var plannedPayloadCapacities = payloadLayout.Capacities;
        var plannedInputPointerOffsets = CreateFilledIntArray(program.PlanNodes.Count, -1);
        var scratchOffsets = CreateFilledIntArray(program.PlanNodes.Count, -1);
        var scratchSizes = new int[program.PlanNodes.Count];

        var outputNodeIndexes = new bool[program.PlanNodes.Count];
        foreach (var outputNodeIndex in program.OutputNodeIndexes.Values)
            outputNodeIndexes[outputNodeIndex] = true;
        var plannedArenaSize = 0L;
        void AllocateHeader(MathBlockProgramNode node)
        {
            var offset = AlignArenaOffset(plannedArenaSize);
            if (offset <= int.MaxValue)
                plannedSlotOffsets[node.Index] = (int)offset;
            plannedArenaSize = checked(offset + SlotSize);
        }
        void AllocatePayload(MathBlockProgramNode node)
        {
            var payloadBytes = ResolvePayloadBytesLong(
                payloadLayout.ResolvedTypes[node.Index].Kind,
                plannedPayloadCapacities[node.Index],
                precision);
            if (payloadBytes == 0)
                return;
            var offset = AlignArenaOffset(plannedArenaSize);
            if (offset <= int.MaxValue)
                plannedPayloadOffsets[node.Index] = (int)offset;
            plannedArenaSize = checked(offset + payloadBytes);
        }

        // The arena has three regions. The first is uploaded: what the host writes, which is every slot header, the input
        // pointer tables and the payloads of the input and constant nodes. The second holds the payloads of the operations and
        // is cleared on the device. The third is the scratch, neither uploaded nor cleared. The download is one range over the
        // end of the first region (the output headers and the output payloads the host wrote) and the start of the second (the
        // output payloads of the operations).
        foreach (var node in program.PlanNodes)
        {
            if (outputNodeIndexes[node.Index])
                continue;
            AllocateHeader(node);
            if (node.Kind != MathBlockProgramNodeKind.Operation)
                AllocatePayload(node);
        }
        foreach (var node in program.PlanNodes)
        {
            if (node.Kind != MathBlockProgramNodeKind.Operation)
                continue;
            var offset = AlignArenaOffset(plannedArenaSize);
            if (offset <= int.MaxValue)
                plannedInputPointerOffsets[node.Index] = (int)offset;
            // The input table holds one 64-bit device pointer per input, whatever the precision.
            plannedArenaSize = checked(offset + (long)node.Inputs.Count * sizeof(ulong));
        }
        var plannedDownloadArenaOffset = AlignArenaOffset(plannedArenaSize);
        plannedArenaSize = plannedDownloadArenaOffset;
        foreach (var node in program.PlanNodes)
            if (outputNodeIndexes[node.Index])
                AllocateHeader(node);
        foreach (var node in program.PlanNodes)
            if (outputNodeIndexes[node.Index] && node.Kind != MathBlockProgramNodeKind.Operation)
                AllocatePayload(node);
        var plannedUploadSize = AlignArenaOffset(plannedArenaSize);
        plannedArenaSize = plannedUploadSize;
        foreach (var node in program.PlanNodes)
            if (outputNodeIndexes[node.Index] && node.Kind == MathBlockProgramNodeKind.Operation)
                AllocatePayload(node);
        plannedArenaSize = AlignArenaOffset(plannedArenaSize);
        var plannedDownloadArenaSize = checked(plannedArenaSize - plannedDownloadArenaOffset);
        foreach (var node in program.PlanNodes)
            if (!outputNodeIndexes[node.Index] && node.Kind == MathBlockProgramNodeKind.Operation)
                AllocatePayload(node);
        plannedArenaSize = AlignArenaOffset(plannedArenaSize);
        var plannedClearedSize = checked(plannedArenaSize - plannedUploadSize);
        // The scratch: its content before a launch is not defined.
        foreach (var node in program.PlanNodes)
        {
            if (node.Kind != MathBlockProgramNodeKind.Operation || payloadLayout.AlwaysInvalid[node.Index])
                continue;
            RecordScratchReads(program.PlanNodes, node, reads);
            var scratchBytes = ResolveScratchBytesOrMarkInvalid(
                node, program.PlanNodes, payloadLayout, options, domainOptions, enforceWindowBudget, multiprocessorCount);
            scratchSizes[node.Index] = scratchBytes;
            if (scratchBytes == 0)
                continue;
            var offset = AlignArenaOffset(plannedArenaSize);
            if (offset <= int.MaxValue)
                scratchOffsets[node.Index] = (int)offset;
            plannedArenaSize = checked(offset + scratchBytes);
        }
        if (plannedArenaSize > int.MaxValue)
        {
            throw new InvalidOperationException(string.Create(
                System.Globalization.CultureInfo.InvariantCulture,
                $"The planned CUDA arena of {plannedArenaSize:N0} bytes exceeds the supported {int.MaxValue:N0}-byte limit."));
        }
        var plannedLaunches = ResolveLaunches(program, payloadLayout, scratchSizes, options, enforceWindowBudget, precision, multiprocessorCount);
        return new ArenaPlan(
            plannedSlotOffsets,
            plannedPayloadOffsets,
            payloadLayout,
            plannedInputPointerOffsets,
            scratchOffsets,
            scratchSizes,
            (int)plannedArenaSize,
            (int)plannedUploadSize,
            (int)plannedClearedSize,
            (int)plannedDownloadArenaOffset,
            (int)plannedDownloadArenaSize,
            plannedLaunches,
            reads);
    }
#pragma warning restore MA0051

    internal sealed record ArenaPlan(
        int[] SlotOffsets,
        int[] PayloadOffsets,
        MathBlockCudaPayloadLayout Layout,
        int[] InputPointerOffsets,
        int[] ScratchOffsets,
        int[] ScratchSizes,
        int ArenaSize,
        int UploadSize,
        int ClearedSize,
        int DownloadArenaOffset,
        int DownloadArenaSize,
        IReadOnlyList<MathBlockCudaLaunch> Launches,
        byte[] SizeReads);

    // The scalar inputs the scratch rules of this node read: the width of a window or rolling order statistic, and the ends of a rolling probability.
    private static void RecordScratchReads(IReadOnlyList<MathBlockProgramNode> nodes, MathBlockProgramNode node, byte[] reads)
    {
        var identity = node.RequiredOperationIdentity;
        if (WindowCudaBlockCatalog.IsWindowIdentity(identity))
            RecordSizeRead(nodes, node.Inputs[ResolveWindowWidthInput(node)], reads, ReadsValue);
        var rollingQuantile = string.Equals(identity, "sequence.rolling-quantile@1", StringComparison.Ordinal);
        if (rollingQuantile || string.Equals(identity, "sequence.rolling-median@1", StringComparison.Ordinal))
            RecordSizeRead(nodes, node.Inputs[1], reads, ReadsValue);
        if (rollingQuantile)
            RecordSizeRead(nodes, node.Inputs[2], reads, ReadsEndpoint);
    }

    // Resolve every node against one shared shape authority and publication pass.
#pragma warning disable MA0051
    internal static MathBlockCudaPayloadLayout ResolvePayloadLayout(
        IReadOnlyList<MathBlockProgramNode> nodes,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs,
        IReadOnlyDictionary<string, int>? inputCapacityOverrides = null,
        IReadOnlyDictionary<string, MathBlockCudaShapeAuthority>? inputShapeOverrides = null,
        IReadOnlyList<bool>? activeNodes = null,
        MathBlockDomainOptions? domainOptions = null,
        byte[]? sizeReads = null,
        bool refuseThrowingNodes = false)
    {
        domainOptions ??= MathBlockDomainOptions.Default;
        var capacities = new int[nodes.Count];
        var shapeRows = new int[nodes.Count];
        var shapeColumns = new int[nodes.Count];
        var shapeKnown = new bool[nodes.Count];
        var exactValues = new MathBlockValue?[nodes.Count];
        var candidateTypes = new MathBlockType[nodes.Count];
        var alwaysInvalid = new bool[nodes.Count];
        var published = new bool[nodes.Count];
        if (activeNodes is not null && activeNodes.Count != nodes.Count)
            throw new ArgumentException("The CUDA active-node count is inconsistent.", nameof(activeNodes));
        foreach (var node in nodes)
        {
            if ((uint)node.Index >= (uint)nodes.Count || published[node.Index])
                throw new InvalidOperationException($"CUDA payload node index {node.Index} is invalid.");

            if (activeNodes is not null && !activeNodes[node.Index])
            {
                candidateTypes[node.Index] = node.Type;
                published[node.Index] = true;
                continue;
            }

            var inputCapacities = new int[node.Inputs.Count];
            var inputShapeRows = new int[node.Inputs.Count];
            var inputShapeColumns = new int[node.Inputs.Count];
            var inputExactValues = new MathBlockValue?[node.Inputs.Count];
            var inputTypes = new MathBlockType[node.Inputs.Count];
            for (var inputIndex = 0; inputIndex < node.Inputs.Count; inputIndex++)
            {
                var producerIndex = node.Inputs[inputIndex];
                if ((uint)producerIndex >= (uint)nodes.Count || !published[producerIndex])
                {
                    throw new InvalidOperationException(
                        $"CUDA payload capacity for producer node {producerIndex} is unavailable for node {node.Index}.");
                }
                inputCapacities[inputIndex] = capacities[producerIndex];
                inputShapeRows[inputIndex] = ViewRows(candidateTypes[producerIndex].Kind, shapeRows[producerIndex], shapeKnown[producerIndex]);
                inputShapeColumns[inputIndex] = ViewColumns(candidateTypes[producerIndex].Kind, shapeColumns[producerIndex], shapeKnown[producerIndex]);
                inputExactValues[inputIndex] = exactValues[producerIndex];
                inputTypes[inputIndex] = candidateTypes[producerIndex];
            }

            var sizeValues = new SizeValues(nodes, node, inputExactValues, sizeReads);
            MathBlockType resolvedType;
            int capacity;
            MathBlockCudaShapeAuthority shape;
            MathBlockValue? exactValue;
            try
            {
                if (node.Kind == MathBlockProgramNodeKind.Operation)
                {
                    // An operation with an always-invalid input is always invalid.
                    for (var inputIndex = 0; inputIndex < node.Inputs.Count; inputIndex++)
                        if (alwaysInvalid[node.Inputs[inputIndex]])
                            throw new StaticDomainException($"CUDA node {node.Index} has an always-invalid input.");
                    var operation = ResolveOperation(node.RequiredOperationIdentity);
                    resolvedType = operation.ResolveOutputType(inputTypes);
                    ValidateStaticOperation(
                        node,
                        inputCapacities,
                        inputShapeRows,
                        sizeValues,
                        domainOptions);
                }
                else
                {
                    resolvedType = node.Type;
                }

                capacity = ResolvePayloadCapacity(
                    node,
                    nodes,
                    inputCapacities,
                    inputShapeRows,
                    inputShapeColumns,
                    prototypeInputs,
                    inputCapacityOverrides,
                    sizeValues,
                    domainOptions);
                if (capacity < 0)
                    throw new InvalidOperationException($"CUDA payload capacity for node {node.Index} is negative.");
                shape = ResolveShapeAuthority(
                    node,
                    capacity,
                    inputCapacities,
                    inputShapeRows,
                    inputShapeColumns,
                    prototypeInputs,
                    inputShapeOverrides,
                    sizeValues,
                    inputTypes);
                exactValue = ResolveExactValue(node, prototypeInputs, inputExactValues);
                if (node.Kind == MathBlockProgramNodeKind.Operation &&
                    ((WindowCudaBlockCatalog.IsWindowIdentity(node.OperationIdentity) &&
                        WindowSeriesLengthsDiffer(inputTypes, KnownOrZero(inputShapeRows))) ||
                     (ElementwiseCudaBlockCatalog.IsElementwiseIdentity(node.OperationIdentity) &&
                        ElementwiseCudaBlockCatalog.VectorLengthsDiffer(inputTypes, KnownOrZero(inputShapeRows)))))
                {
                    shape = default;
                }
                resolvedType = new MathBlockType(
                    resolvedType.Kind,
                    resolvedType.Unit,
                    shape.Rows,
                    shape.Columns);
                if (!node.Type.Accepts(resolvedType) &&
                    !(HasRuntimeShape(node.OperationIdentity) &&
                        node.Type.Kind == resolvedType.Kind &&
                        node.Type.Unit == resolvedType.Unit))
                {
                    throw new InvalidOperationException(
                        $"CUDA resolved type authority for node {node.Index} is incompatible with its declared type.");
                }
            }
            catch (Exception exception) when ((node.Kind == MathBlockProgramNodeKind.Operation &&
                (exception is StaticDomainException || (refuseThrowingNodes && IsSizeRuleException(exception)))) ||
                (node.Kind == MathBlockProgramNodeKind.Input && refuseThrowingNodes && IsSizeRuleException(exception)))
            {
                // No payload and no kernel: the slot header stays invalid on every execution, and the result has
                // the planned type.
                // The values that made the node refuse are read again when they change.
                for (var inputIndex = 0; inputIndex < node.Inputs.Count; inputIndex++)
                    RecordSizeRead(nodes, node.Inputs[inputIndex], sizeReads, ReadsValue);
                alwaysInvalid[node.Index] = true;
                candidateTypes[node.Index] = node.Type;
                published[node.Index] = true;
                continue;
            }
            capacities[node.Index] = capacity;
            shapeRows[node.Index] = shape.Rows;
            shapeColumns[node.Index] = shape.Columns;
            shapeKnown[node.Index] = shape.Known;
            candidateTypes[node.Index] = resolvedType;
            exactValues[node.Index] = exactValue;
            published[node.Index] = true;
        }

        for (var nodeIndex = 0; nodeIndex < published.Length; nodeIndex++)
            if (!published[nodeIndex])
                throw new InvalidOperationException($"CUDA payload capacity for node {nodeIndex} is unavailable.");
        return new MathBlockCudaPayloadLayout(
            capacities,
            shapeRows,
            shapeColumns,
            exactValues,
            candidateTypes,
            alwaysInvalid,
            shapeKnown);
    }

#pragma warning restore MA0051
    internal static void ValidateProgram(MathBlockProgram program) =>
        ValidateProgram(program.PlanNodes);

    internal static void ValidateProgram(IReadOnlyList<MathBlockProgramNode> nodes)
    {
        var unsupportedKindList = new List<MathBlockValueKind>();
        for (var nodeIndex = 0; nodeIndex < nodes.Count; nodeIndex++)
        {
            var kind = nodes[nodeIndex].Type.Kind;
            if (!IsSupportedKind(kind) && !ContainsKind(unsupportedKindList, kind))
                unsupportedKindList.Add(kind);
        }
        var unsupportedKinds = MathBlockCollectionPrimitives.Copy(unsupportedKindList);
        if (unsupportedKinds.Length != 0)
        {
            throw new NotSupportedException(
                $"The CUDA program does not support: {string.Join(", ", unsupportedKinds)}.");
        }

        var missingList = new List<string>();
        for (var nodeIndex = 0; nodeIndex < nodes.Count; nodeIndex++)
        {
            var node = nodes[nodeIndex];
            if (node.Kind != MathBlockProgramNodeKind.Operation)
                continue;
            var identity = node.RequiredOperationIdentity;
            if (!ContainsIdentity(MathBlocksCudaKernelModule.SupportedBlockIdentities, identity) &&
                !ContainsIdentity(missingList, identity))
            {
                missingList.Add(identity);
            }
        }
        var missing = MathBlockCollectionPrimitives.Copy(missingList);
        MathBlockCollectionPrimitives.StableMergeSort(
            missing,
            (left, right) => StringComparer.Ordinal.Compare(left, right));
        if (missing.Length != 0)
            throw new NotSupportedException($"CUDA implementations are missing: {string.Join(", ", missing)}.");
    }

    private static bool IsSupportedKind(MathBlockValueKind kind) =>
        kind is >= MathBlockValueKind.Scalar and <= MathBlockValueKind.BooleanVector;

    private static bool ContainsKind(System.Collections.Generic.List<Supprocom.MathBlocks.MathBlockValueKind> values, MathBlockValueKind value)
    {
        for (var index = 0; index < values.Count; index++)
            if (values[index] == value)
                return true;
        return false;
    }

    private static bool ContainsIdentity(IReadOnlyCollection<string> values, string value)
    {
        foreach (var candidate in values)
            if (string.Equals(candidate, value, StringComparison.Ordinal))
                return true;
        return false;
    }

    private static int CalculateMaximumParallelWidth(IReadOnlyList<MathBlockProgramNode> nodes)
    {
        var depths = new int[nodes.Count];
        var widths = new int[nodes.Count + 1];
        var maximumWidth = 0;
        foreach (var node in nodes)
        {
            if (node.Kind != MathBlockProgramNodeKind.Operation)
                continue;
            var depth = 1;
            for (var inputIndex = 0; inputIndex < node.Inputs.Count; inputIndex++)
            {
                var candidateDepth = depths[node.Inputs[inputIndex]] + 1;
                if (candidateDepth > depth)
                    depth = candidateDepth;
            }
            depths[node.Index] = depth;
            widths[depth]++;
            if (widths[depth] > maximumWidth)
                maximumWidth = widths[depth];
        }
        return maximumWidth;
    }

    private static MathBlockOperation ResolveOperation(string identity)
    {
        var separator = identity.LastIndexOf('@');
        if (separator <= 0 || separator == identity.Length - 1 ||
            !int.TryParse(
                identity.AsSpan(separator + 1),
                System.Globalization.NumberStyles.None,
                System.Globalization.CultureInfo.InvariantCulture,
                out var version))
        {
            throw new InvalidOperationException($"CUDA operation identity '{identity}' is invalid.");
        }
        return MathBlockCatalog.Standard.Get(identity[..separator], version);
    }

    // Keep all static-domain checks together to compare every family consistently.
#pragma warning disable MA0051
    private static void ValidateStaticOperation(
        MathBlockProgramNode node,
        int[] inputCapacities,
        IReadOnlyList<int> inputShapeRows,
        IReadOnlyList<MathBlockValue?> inputExactValues,
        MathBlockDomainOptions domainOptions)
    {
        var identity = node.RequiredOperationIdentity;
        if (string.Equals(identity, "sequence.difference@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 1, out var lag))
        {
            var count = RequireInputShapeRows(node, 0, inputShapeRows);
            RequireDomain(lag > 0 && lag < count, node, "lag");
        }
        if (IsRollingIdentity(identity) &&
            TryGetExactInteger(inputExactValues, 1, out var width))
        {
            var count = RequireInputShapeRows(node, 0, inputShapeRows);
            RequireDomain(width > 0 && width <= count, node, "rolling window");
        }
        if (WindowCudaBlockCatalog.IsWindowIdentity(identity) &&
            TryGetExactInteger(inputExactValues, ResolveWindowWidthInput(node), out var windowWidth))
        {
            var count = RequireInputShapeRows(node, 0, inputShapeRows);
            RequireDomain(windowWidth > 0 && windowWidth <= count, node, "window");
        }
        if (string.Equals(identity, "sequence.rolling-quantile@1", StringComparison.Ordinal) &&
            TryGetExactScalar(inputExactValues, 2, out var rollingProbability))
        {
            RequireDomain(
                rollingProbability is >= 0f and <= MathBlockBounds.UnitMaximum,
                node,
                "rolling probability");
        }
        if (string.Equals(identity, "sequence.exponential-moving-average@1", StringComparison.Ordinal) &&
            TryGetExactScalar(inputExactValues, 1, out var alpha))
        {
            RequireDomain(alpha is > 0f and <= MathBlockBounds.UnitMaximum, node, "smoothing input");
        }
        if (string.Equals(identity, "vector.quantile@1", StringComparison.Ordinal) &&
            TryGetExactScalar(inputExactValues, 1, out var probability))
        {
            RequireDomain(probability is >= 0f and <= MathBlockBounds.UnitMaximum, node, "probability");
            RequireDomain(inputCapacities[0] > 0, node, "vector length");
        }
        if ((string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal) || string.Equals(identity, "vector.linspace@1", StringComparison.Ordinal)))
        {
            var countInput = string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal) ? 1 : 2;
            if (TryGetExactScalar(inputExactValues, countInput, out _))
            {
                // A count that is not a whole number sizes no output: the node is always invalid, as on CoreCLR.
                var whole = TryGetExactNonnegativeInteger(inputExactValues, countInput, out var count);
                var minimum = string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal) ? 0 : 1;
                RequireDomain(whole && count >= minimum && count <= domainOptions.MaximumGeneratedVectorLength, node, "output length");
            }
        }
        // A slice length that is not a whole number sizes no output: the node is always invalid, as on CoreCLR.
        if (string.Equals(identity, "vector.slice@1", StringComparison.Ordinal) &&
            TryGetExactScalar(inputExactValues, 2, out _))
        {
            RequireDomain(TryGetExactNonnegativeInteger(inputExactValues, 2, out _), node, "slice length");
        }
        if (string.Equals(identity, "vector.slice@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 1, out var start) &&
            TryGetExactInteger(inputExactValues, 2, out var length))
        {
            var count = RequireInputShapeRows(node, 0, inputShapeRows);
            RequireDomain(start >= 0 && length >= 0 && start <= count && length <= count - start,
                node,
                "slice");
        }
        if (string.Equals(identity, "matrix.identity@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 0, out var matrixSize))
        {
            RequireDomain(matrixSize > 0 && matrixSize <= domainOptions.MaximumMatrixSize, node, "matrix size");
        }
        if (string.Equals(identity, "matrix.reshape@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 1, out var rows) &&
            TryGetExactInteger(inputExactValues, 2, out var columns))
        {
            RequireDomain(
                rows > 0 && columns > 0 && checked((long)rows * columns) == inputCapacities[0],
                node,
                "matrix shape");
        }
        if (string.Equals(identity, "matrix.schur-complement@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 1, out var retained))
        {
            var matrixRows = RequireInputShapeRows(node, 0, inputShapeRows);
            RequireDomain(retained > 0 && retained < matrixRows, node, "retained size");
        }
        if (string.Equals(identity, "statistics.autocorrelation@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 1, out var correlationLag))
        {
            RequireDomain(
                correlationLag > 0 && correlationLag < inputCapacities[0],
                node,
                "correlation lag");
        }
        if (string.Equals(identity, "state.transition-counts@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 1, out var stateCount))
        {
            RequireDomain(stateCount > 0, node, "state count");
        }
        if (string.Equals(identity, "information.conditional-mutual-information@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 1, out var firstStateCount) &&
            TryGetExactInteger(inputExactValues, 2, out var secondStateCount) &&
            TryGetExactInteger(inputExactValues, 3, out var conditionStateCount))
        {
            RequireDomain(
                firstStateCount > 0 &&
                secondStateCount > 0 &&
                conditionStateCount > 0 &&
                checked((long)firstStateCount * secondStateCount * conditionStateCount) == inputCapacities[0],
                node,
                "conditional information shape");
        }
        if (string.Equals(identity, "graph.undirected-shortest-paths@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 1, out var source))
        {
            RequireDomain(
                source >= 0 && source < RequireInputShapeRows(node, 0, inputShapeRows),
                node,
                "graph source");
        }
        if (string.Equals(identity, "path.recurrence-rate@1", StringComparison.Ordinal) &&
            TryGetExactScalar(inputExactValues, 1, out var threshold))
        {
            RequireDomain(inputCapacities[0] > 0 && threshold >= 0f, node, "recurrence threshold");
        }
        if (string.Equals(identity, "path.hysteresis@1", StringComparison.Ordinal) &&
            TryGetExactScalar(inputExactValues, 1, out var lower) &&
            TryGetExactScalar(inputExactValues, 2, out var upper))
        {
            RequireDomain(lower < upper, node, "hysteresis thresholds");
        }
        if (string.Equals(identity, "polynomial.bernstein-evaluate@1", StringComparison.Ordinal) &&
            TryGetExactScalar(inputExactValues, 1, out var bernsteinInput))
        {
            RequireDomain(
                inputCapacities[0] > 0 && bernsteinInput is >= 0f and <= MathBlockBounds.UnitMaximum,
                node,
                "Bernstein input");
        }
        if (string.Equals(identity, "polynomial.elementary-symmetric@1", StringComparison.Ordinal) &&
            TryGetExactInteger(inputExactValues, 1, out var order))
        {
            RequireDomain(order >= 0 && order <= inputCapacities[0], node, "polynomial order");
        }
        if (string.Equals(identity, "transport.uniform-wasserstein@1", StringComparison.Ordinal) &&
            TryGetExactScalar(inputExactValues, 2, out var transportOrder))
        {
            RequireDomain(inputCapacities[0] > 0 && transportOrder >= MathBlockBounds.UnitMinimum, node, "transport order");
        }
        if (string.Equals(identity, "special.regularized-incomplete-beta@1", StringComparison.Ordinal) &&
            TryGetExactScalar(inputExactValues, 0, out var betaInput) &&
            TryGetExactScalar(inputExactValues, 1, out var betaLeft) &&
            TryGetExactScalar(inputExactValues, 2, out var betaRight))
        {
            RequireDomain(
                betaInput is >= 0f and <= MathBlockBounds.UnitMaximum && betaLeft > 0f && betaRight > 0f,
                node,
                "beta inputs");
        }
    }

#pragma warning restore MA0051
    private static MathBlockValue? ResolveExactValue(
        MathBlockProgramNode node,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs,
        Supprocom.MathBlocks.MathBlockValue?[] inputExactValues)
    {
        if (node.Kind == MathBlockProgramNodeKind.Constant)
            return IsCompileTimeValue(node.Value) ? node.Value : null;
        if (node.Kind == MathBlockProgramNodeKind.Input &&
            prototypeInputs is not null &&
            prototypeInputs.TryGetValue(node.RequiredName, out var prototype))
        {
            return IsCompileTimeValue(prototype) ? prototype : null;
        }
        if (node.Kind != MathBlockProgramNodeKind.Operation ||
            node.Type.Kind is not (
                MathBlockValueKind.Scalar or
                MathBlockValueKind.Boolean or
                MathBlockValueKind.Complex))
        {
            return null;
        }
        var inputs = new MathBlockValue[inputExactValues.Length];
        for (var index = 0; index < inputs.Length; index++)
        {
            if (inputExactValues[index] is not { } exact)
                return null;
            inputs[index] = exact;
            if (!IsCompileTimeValue(inputs[index]))
                return null;
        }
        var result = ResolveOperation(node.RequiredOperationIdentity).Evaluate(inputs);
        if (!result.IsValid)
        {
            // CoreCLR returns an invalid value for these inputs, so the plan does too, never a throw. A scalar result can
            // size a consumer (a width, count or index), which then has no exact value to resolve from: the node becomes
            // an always-invalid node with the planned type, and so does everything that consumes it. A complex or Boolean
            // result sizes nothing, so it is not folded and the device computes (and reports) the invalid value.
            if (node.Type.Kind == MathBlockValueKind.Scalar)
                throw new StaticDomainException($"CUDA constant folding made node {node.Index} invalid: {result.InvalidReason}");
            return null;
        }
        return IsCompileTimeValue(result) ? result : null;
    }

    private static bool IsCompileTimeValue(MathBlockValue value) => value.Type.Kind is
        MathBlockValueKind.Scalar or MathBlockValueKind.Boolean or MathBlockValueKind.Complex;

    private static bool IsRollingIdentity(string identity) => (string.Equals(identity, "sequence.rolling-maximum@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-mean@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-median@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-minimum@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-quantile@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-standard-deviation@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-sum@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-variance@1", StringComparison.Ordinal));

    private static bool HasRuntimeShape(string? identity) => (string.Equals(identity, "sequence.difference@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-maximum@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-mean@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-median@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-minimum@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-quantile@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-standard-deviation@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-sum@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-variance@1", StringComparison.Ordinal) || string.Equals(identity, "vector.linspace@1", StringComparison.Ordinal) || string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal) || string.Equals(identity, "vector.slice@1", StringComparison.Ordinal) || string.Equals(identity, "vector.concatenate@1", StringComparison.Ordinal));

    private static bool TryGetExactScalar(
        IReadOnlyList<MathBlockValue?> values,
        int index,
        out float result)
    {
        if ((uint)index < (uint)values.Count &&
            values[index] is { } value &&
            value.Type.Kind == MathBlockValueKind.Scalar)
        {
            result = value.AsScalar();
            return true;
        }
        result = 0f;
        return false;
    }

    private static bool TryGetExactInteger(
        IReadOnlyList<MathBlockValue?> values,
        int index,
        out int result)
    {
        if (TryGetExactScalar(values, index, out var scalar) &&
            scalar >= int.MinValue && scalar <= int.MaxValue &&
            scalar == Math.Truncate(scalar))
        {
            result = (int)scalar;
            return true;
        }
        result = 0;
        return false;
    }

    private static bool TryGetExactNonnegativeInteger(
        IReadOnlyList<MathBlockValue?> values,
        int index,
        out int result) =>
        TryGetExactInteger(values, index, out result) && result >= 0;

    private static int ResolveExactCount(
        MathBlockProgramNode node,
        int inputIndex,
        IReadOnlyList<MathBlockValue?> inputExactValues,
        IReadOnlyList<MathBlockProgramNode> nodes,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs)
    {
        if (TryGetExactNonnegativeInteger(inputExactValues, inputIndex, out var count))
            return count;
        return ResolvePrototypeCount(nodes[node.Inputs[inputIndex]], prototypeInputs);
    }

    private static void RequireDomain(bool condition, MathBlockProgramNode node, string domain)
    {
        if (!condition)
            throw new StaticDomainException($"CUDA static {domain} authority rejected node {node.Index}.");
    }

    // A node whose inputs are outside the operation domain for every execution of the compiled program. It compiles
    // to an always-invalid node, as CoreCLR returns an invalid value for those inputs at run time.
    private sealed class StaticDomainException : InvalidOperationException
    {
        public StaticDomainException()
        {
        }

        public StaticDomainException(string message)
            : base(message)
        {
        }

        public StaticDomainException(string message, Exception innerException)
            : base(message, innerException)
        {
        }
    }

    // The capacity decision table is intentionally exhaustive and contiguous.
#pragma warning disable MA0051
    private static int ResolvePayloadCapacity(
        MathBlockProgramNode node,
        IReadOnlyList<MathBlockProgramNode> nodes,
        int[] inputCapacities,
        IReadOnlyList<int> inputShapeRows,
        IReadOnlyList<int> inputShapeColumns,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs,
        IReadOnlyDictionary<string, int>? inputCapacityOverrides,
        IReadOnlyList<MathBlockValue?> inputExactValues,
        MathBlockDomainOptions domainOptions)
    {
        if (node.Type.Kind is MathBlockValueKind.Scalar or MathBlockValueKind.Boolean)
            return 0;
        if (node.Type.Kind == MathBlockValueKind.Complex)
            return 1;
        if (node.Kind == MathBlockProgramNodeKind.Constant)
            return MathBlockCudaValueCodec.GetElementCount(node.Value);
        if (node.Kind == MathBlockProgramNodeKind.Input &&
            inputCapacityOverrides is not null &&
            inputCapacityOverrides.TryGetValue(node.RequiredName, out var overrideCapacity))
        {
            if (overrideCapacity < 0)
                throw new InvalidOperationException($"CUDA payload capacity override for node {node.Index} is negative.");
            return overrideCapacity;
        }
        if (node.Kind == MathBlockProgramNodeKind.Input &&
            prototypeInputs is not null &&
            prototypeInputs.TryGetValue(node.RequiredName, out var prototype))
        {
            return MathBlockCudaValueCodec.GetElementCount(prototype);
        }
        if (node.Type.Kind is MathBlockValueKind.Matrix or MathBlockValueKind.ComplexMatrix &&
            node.Type.Rows > 0 &&
            node.Type.Columns > 0)
            return checked(node.Type.Rows * node.Type.Columns);
        if (node.Type.Kind is not (
                MathBlockValueKind.Matrix or MathBlockValueKind.ComplexMatrix or MathBlockValueKind.Graph) &&
            node.Type.Rows > 0)
            return node.Type.Rows;
        if (node.Kind == MathBlockProgramNodeKind.Operation)
        {
            var identity = node.RequiredOperationIdentity;
            if (string.Equals(identity, "matrix.identity@1", StringComparison.Ordinal))
            {
                // Reading the exact value records where the size comes from.
                _ = inputExactValues[0];
                var size = ResolvePrototypeCount(nodes[node.Inputs[0]], prototypeInputs);
                return checked(size * size);
            }
            if (string.Equals(identity, "matrix.append-row@1", StringComparison.Ordinal))
            {
                return checked(
                    inputCapacities[0] +
                    inputCapacities[1]);
            }
            if (string.Equals(identity, "matrix.diagonal-from-vector@1", StringComparison.Ordinal))
            {
                var size = inputCapacities[0];
                return checked(size * size);
            }
            if (string.Equals(identity, "matrix.gram@1", StringComparison.Ordinal))
            {
                var columns = RequireInputShapeColumns(node, 0, inputShapeColumns);
                return checked(columns * columns);
            }
            if ((string.Equals(identity, "matrix.hankel@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.toeplitz@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.outer-product@1", StringComparison.Ordinal)))
            {
                return checked(
                    inputCapacities[0] *
                    inputCapacities[1]);
            }
            if (string.Equals(identity, "matrix.stack-rows@1", StringComparison.Ordinal))
                return checked(inputCapacities[0] + inputCapacities[1]);
            if (string.Equals(identity, "complex-matrix.pick@1", StringComparison.Ordinal))
                return checked(inputCapacities[0] * inputCapacities[1]);
            if (string.Equals(identity, "matrix.kronecker-product@1", StringComparison.Ordinal))
            {
                return checked(
                    inputCapacities[0] *
                    inputCapacities[1]);
            }
            if ((string.Equals(identity, "matrix.multiply@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.commutator@1", StringComparison.Ordinal)))
            {
                return checked(
                    RequireInputShapeRows(node, 0, inputShapeRows) *
                    RequireInputShapeColumns(node, 1, inputShapeColumns));
            }
            if (string.Equals(identity, "matrix.reshape@1", StringComparison.Ordinal))
                return inputCapacities[0];
            if (string.Equals(identity, "matrix.principal-minors@1", StringComparison.Ordinal))
            {
                var rows = RequireInputShapeRows(node, 0, inputShapeRows);
                if (rows > domainOptions.MaximumExplicitSubsetSize)
                    throw new StaticDomainException("CUDA principal-minor shape is outside the operation domain.");
                return checked((1 << rows) - 1);
            }
            if (string.Equals(identity, "matrix.maximal-minors@1", StringComparison.Ordinal))
            {
                var rows = RequireInputShapeRows(node, 0, inputShapeRows);
                var columns = RequireInputShapeColumns(node, 0, inputShapeColumns);
                return MathBlockProbability.BinomialCount(columns, Math.Min(rows, columns / 2));
            }
            if (string.Equals(identity, "matrix.schur-complement@1", StringComparison.Ordinal))
            {
                // Reading the exact value records where the size comes from.
                _ = inputExactValues[1];
                var retained = ResolvePrototypeCount(nodes[node.Inputs[1]], prototypeInputs);
                return checked(retained * retained);
            }
            if (string.Equals(identity, "combinatorics.nonempty-subset-sums@1", StringComparison.Ordinal))
            {
                var count = inputCapacities[0];
                if (count < 0 || count > domainOptions.MaximumExplicitSubsetSize)
                    throw new StaticDomainException("CUDA subset-sum shape is outside the operation domain.");
                return checked((1 << count) - 1);
            }
            if (string.Equals(identity, "sequence.convolution@1", StringComparison.Ordinal))
            {
                var left = inputCapacities[0];
                var right = inputCapacities[1];
                return left == 0 || right == 0 ? 0 : checked(left + right - 1);
            }
            if ((string.Equals(identity, "sequence.difference@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-maximum@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-mean@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-median@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-minimum@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-quantile@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-standard-deviation@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-sum@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-variance@1", StringComparison.Ordinal)))
            {
                if (TryGetExactNonnegativeInteger(inputExactValues, 1, out var parameter))
                {
                    var inputCount = RequireInputShapeRows(node, 0, inputShapeRows);
                    return string.Equals(identity, "sequence.difference@1"
, StringComparison.Ordinal) ? checked(inputCount - parameter)
                        : checked(inputCount - parameter + 1);
                }
                return inputCapacities[0];
            }
            if (string.Equals(identity, "path.lead-lag-transform@1", StringComparison.Ordinal))
            {
                var count = inputCapacities[0];
                return count == 0 ? 0 : checked((2 * count - 1) * 2);
            }
            if (string.Equals(identity, "path.run-length-encode@1", StringComparison.Ordinal))
                return inputCapacities[0];
            if (string.Equals(identity, "path.signature-level-one@1", StringComparison.Ordinal))
                return RequireInputShapeColumns(node, 0, inputShapeColumns);
            if (string.Equals(identity, "path.signature-level-two@1", StringComparison.Ordinal))
            {
                var dimension = RequireInputShapeColumns(node, 0, inputShapeColumns);
                return checked(dimension * dimension);
            }
            if (string.Equals(identity, "path.signature-level-three@1", StringComparison.Ordinal))
            {
                var dimension = RequireInputShapeColumns(node, 0, inputShapeColumns);
                return checked(dimension * dimension * dimension);
            }
            if (string.Equals(identity, "state.transition-counts@1", StringComparison.Ordinal))
            {
                // Reading the exact value records where the size comes from.
                _ = inputExactValues[1];
                var count = ResolvePrototypeCount(nodes[node.Inputs[1]], prototypeInputs);
                return checked(count * count);
            }
            if (string.Equals(identity, "statistics.covariance-matrix@1", StringComparison.Ordinal))
            {
                var columns = RequireInputShapeColumns(node, 0, inputShapeColumns);
                return checked(columns * columns);
            }
            if (string.Equals(identity, "statistics.histogram@1", StringComparison.Ordinal))
                return checked(inputCapacities[1] + 1);
            if (string.Equals(identity, "geometry.barycentric-coordinates@1", StringComparison.Ordinal))
                return 3;
            if (string.Equals(identity, "geometry.centroid@1", StringComparison.Ordinal))
                return 1;
            if (string.Equals(identity, "geometry.convex-hull@1", StringComparison.Ordinal))
                return inputCapacities[0];
            if ((string.Equals(identity, "geometry.delaunay-graph@1", StringComparison.Ordinal) || string.Equals(identity, "geometry.gabriel-graph@1", StringComparison.Ordinal)))
            {
                var count = inputCapacities[0];
                return checked(count * (count - 1) / 2);
            }
            if (string.Equals(identity, "topology.zero-dimensional-persistence@1", StringComparison.Ordinal))
            {
                var count = inputCapacities[0];
                return count == 0 ? 0 : count - 1;
            }
            if (string.Equals(identity, "point-set.from-matrix@1", StringComparison.Ordinal))
                return RequireInputShapeRows(node, 0, inputShapeRows);
            if (string.Equals(identity, "point-set.to-matrix@1", StringComparison.Ordinal))
                return checked(inputCapacities[0] * 2);
            if (string.Equals(identity, "graph.from-directed-adjacency@1", StringComparison.Ordinal))
            {
                var rows = RequireInputShapeRows(node, 0, inputShapeRows);
                return checked(rows * (rows - 1));
            }
            if (string.Equals(identity, "graph.minimum-spanning-forest@1", StringComparison.Ordinal))
                return inputCapacities[0];
            if ((string.Equals(identity, "graph.degree@1", StringComparison.Ordinal) || string.Equals(identity, "graph.hodge-potential@1", StringComparison.Ordinal) || string.Equals(identity, "graph.page-rank@1", StringComparison.Ordinal) || string.Equals(identity, "graph.undirected-shortest-paths@1", StringComparison.Ordinal) || string.Equals(identity, "graph.weighted-degree@1", StringComparison.Ordinal)))
            {
                return RequireInputShapeRows(node, 0, inputShapeRows);
            }
            if ((string.Equals(identity, "graph.to-directed-adjacency@1", StringComparison.Ordinal) || string.Equals(identity, "graph.undirected-adjacency-matrix@1", StringComparison.Ordinal) || string.Equals(identity, "graph.undirected-laplacian@1", StringComparison.Ordinal)))
            {
                var rows = RequireInputShapeRows(node, 0, inputShapeRows);
                return checked(rows * rows);
            }
            if (string.Equals(identity, "cooperative.shapley-values@1", StringComparison.Ordinal))
            {
                var count = inputCapacities[0];
                if (count <= 0 || (count & (count - 1)) != 0)
                    throw new StaticDomainException("CUDA Shapley shape is outside the operation domain.");
                var players = 0;
                while (count > MathBlockSampleSizes.Single)
                {
                    count >>= MathBlockSampleSizes.Single;
                    players++;
                }
                return players;
            }
            if ((string.Equals(identity, "extension.mcshane@1", StringComparison.Ordinal) || string.Equals(identity, "extension.whitney@1", StringComparison.Ordinal)))
                return inputCapacities[2];
            if (string.Equals(identity, "inequality.lorenz-curve@1", StringComparison.Ordinal))
                return checked(inputCapacities[0] + 1);
            if (string.Equals(identity, "markov.stationary-distribution@1", StringComparison.Ordinal))
                return RequireInputShapeRows(node, 0, inputShapeRows);
            if (string.Equals(identity, "transport.minimum-assignment@1", StringComparison.Ordinal))
                return RequireInputShapeRows(node, 0, inputShapeRows);
            if (string.Equals(identity, "transport.monotone-coupling@1", StringComparison.Ordinal))
            {
                return checked(
                    inputCapacities[0] *
                    inputCapacities[1]);
            }
            if (string.Equals(identity, "transport.sinkhorn-coupling@1", StringComparison.Ordinal))
                return inputCapacities[0];
            if ((string.Equals(identity, "tropical.max-plus-multiply@1", StringComparison.Ordinal) || string.Equals(identity, "tropical.min-plus-multiply@1", StringComparison.Ordinal)))
            {
                return checked(
                    RequireInputShapeRows(node, 0, inputShapeRows) *
                    RequireInputShapeColumns(node, 1, inputShapeColumns));
            }
            if (string.Equals(identity, "vector.pair@1", StringComparison.Ordinal))
                return 2;
            if ((string.Equals(identity, "vector.append@1", StringComparison.Ordinal) || string.Equals(identity, "vector.prepend@1", StringComparison.Ordinal)))
                return checked(inputCapacities[0] + 1);
            if (string.Equals(identity, "vector.concatenate@1", StringComparison.Ordinal))
            {
                return checked(
                    inputCapacities[0] +
                    inputCapacities[1]);
            }
            if (string.Equals(identity, "vector.linspace@1", StringComparison.Ordinal))
                return ResolveExactCount(node, 2, inputExactValues, nodes, prototypeInputs);
            if (string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal))
                return ResolveExactCount(node, 1, inputExactValues, nodes, prototypeInputs);
            if (string.Equals(identity, "vector.slice@1", StringComparison.Ordinal))
                return ResolveExactCount(node, 2, inputExactValues, nodes, prototypeInputs);
            if (string.Equals(identity, "vector.gather@1", StringComparison.Ordinal))
                return inputCapacities[1];
            if (WindowCudaBlockCatalog.IsWindowIdentity(identity))
            {
                var rows = 0;
                for (var inputIndex = 0; inputIndex < inputCapacities.Length; inputIndex++)
                    if (inputCapacities[inputIndex] > rows)
                        rows = inputCapacities[inputIndex];
                return rows;
            }
            if (node.Inputs.Count != 0)
            {
                var maximum = 0;
                for (var inputIndex = 0; inputIndex < node.Inputs.Count; inputIndex++)
                {
                    var capacity = inputCapacities[inputIndex];
                    if (capacity > maximum)
                        maximum = capacity;
                }
                return maximum;
            }
        }
        throw new InvalidOperationException($"CUDA payload capacity is unknown for node {node.Index}.");
    }

#pragma warning restore MA0051
    private static MathBlockCudaShapeAuthority ResolveShapeAuthority(
        MathBlockProgramNode node,
        int capacity,
        IReadOnlyList<int> inputCapacities,
        IReadOnlyList<int> inputShapeRows,
        IReadOnlyList<int> inputShapeColumns,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs,
        IReadOnlyDictionary<string, MathBlockCudaShapeAuthority>? inputShapeOverrides,
        IReadOnlyList<MathBlockValue?> inputExactValues,
        IReadOnlyList<MathBlockType> inputTypes)
    {
        if (node.Kind == MathBlockProgramNodeKind.Constant)
        {
            return CompleteShapeAuthority(
                node,
                capacity,
                ValueShapeRows(node.Value),
                ValueShapeColumns(node.Value));
        }
        if (node.Kind == MathBlockProgramNodeKind.Input &&
            inputShapeOverrides is not null &&
            inputShapeOverrides.TryGetValue(node.RequiredName, out var inputShape))
        {
            return CompleteShapeAuthority(node, capacity, inputShape.Rows, inputShape.Columns);
        }
        if (node.Kind == MathBlockProgramNodeKind.Input &&
            prototypeInputs is not null &&
            prototypeInputs.TryGetValue(node.RequiredName, out var prototype))
        {
            return CompleteShapeAuthority(
                node,
                capacity,
                ValueShapeRows(prototype),
                ValueShapeColumns(prototype));
        }

        var rows = node.Type.Rows;
        var columns = node.Type.Columns;
        if (node.Kind == MathBlockProgramNodeKind.Operation && (rows == 0 || columns == 0))
        {
            var inferred = ResolveOperationShapeAuthority(
                node,
                inputCapacities,
                inputShapeRows,
                inputShapeColumns,
                inputExactValues);
            if (rows == 0)
                rows = inferred.Rows;
            if (columns == 0)
                columns = inferred.Columns;
        }
        var authority = CompleteShapeAuthority(node, capacity, rows, columns);
        // A size that no value gave is known only through an operation whose inputs are known and whose result does not take its size at run time;
        // an input without a prototype or an override is known only when its type fixes the size.
        return node.Kind switch
        {
            MathBlockProgramNodeKind.Operation => authority with
            {
                Known = IsSizeKnown(node.RequiredOperationIdentity, inputTypes, inputShapeRows, inputExactValues)
            },
            MathBlockProgramNodeKind.Input => authority with { Known = node.Type.Rows > 0 },
            _ => authority
        };
    }

    // A slice, a repetition and a linear space have the size their count argument gives, when a value gives it. A concatenation and an
    // operation whose result does not take its size at run time have a known size when every input with a size has one.
    private static bool IsSizeKnown(
        string identity,
        IReadOnlyList<MathBlockType> inputTypes,
        IReadOnlyList<int> inputShapeRows,
        IReadOnlyList<MathBlockValue?> inputExactValues)
    {
        if (string.Equals(identity, "vector.slice@1", StringComparison.Ordinal) || string.Equals(identity, "vector.linspace@1", StringComparison.Ordinal))
            return TryGetExactNonnegativeInteger(inputExactValues, 2, out _);
        if (string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal))
            return TryGetExactNonnegativeInteger(inputExactValues, 1, out _);
        if (HasRuntimeShape(identity) && !string.Equals(identity, "vector.concatenate@1", StringComparison.Ordinal))
            return false;
        for (var index = 0; index < inputTypes.Count; index++)
            if (HasSize(inputTypes[index].Kind) && inputShapeRows[index] < 0)
                return false;
        return true;
    }

    // The size of an input as the planner reads it: a size above 0 is used as it always was, wherever it comes from; a size of 0 is a size only
    // when it is known (an empty value), else it is unknown (-1) and refused where a size is needed. Scalars, Booleans and complex numbers have no size.
    private const int UnknownShape = -1;

    private static bool HasSize(MathBlockValueKind kind) => kind is not (MathBlockValueKind.Scalar or MathBlockValueKind.Boolean or MathBlockValueKind.Complex);

    private static int ViewRows(MathBlockValueKind kind, int rows, bool known) => rows > 0 || (known && HasSize(kind)) ? rows : UnknownShape;

    private static int ViewColumns(MathBlockValueKind kind, int columns, bool known) =>
        columns > 0 || (known && kind is MathBlockValueKind.Matrix or MathBlockValueKind.ComplexMatrix) ? columns : UnknownShape;

    private static int[] KnownOrZero(int[] shape)
    {
        var known = new int[shape.Length];
        for (var index = 0; index < shape.Length; index++)
            known[index] = Math.Max(shape[index], 0);
        return known;
    }

    private static MathBlockCudaShapeAuthority ResolveOperationShapeAuthority(
        MathBlockProgramNode node,
        IReadOnlyList<int> inputCapacities,
        IReadOnlyList<int> inputShapeRows,
        IReadOnlyList<int> inputShapeColumns,
        IReadOnlyList<MathBlockValue?> inputExactValues)
    {
        var identity = node.RequiredOperationIdentity;
        if ((string.Equals(identity, "matrix.gram@1", StringComparison.Ordinal) || string.Equals(identity, "statistics.covariance-matrix@1", StringComparison.Ordinal)))
        {
            var columns = RequireInputShapeColumns(node, 0, inputShapeColumns);
            return new MathBlockCudaShapeAuthority(columns, columns);
        }
        if (string.Equals(identity, "matrix.transpose@1", StringComparison.Ordinal))
        {
            return new MathBlockCudaShapeAuthority(
                RequireInputShapeColumns(node, 0, inputShapeColumns),
                RequireInputShapeRows(node, 0, inputShapeRows));
        }
        if ((string.Equals(identity, "matrix.multiply@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.commutator@1", StringComparison.Ordinal) || string.Equals(identity, "tropical.max-plus-multiply@1", StringComparison.Ordinal) || string.Equals(identity, "tropical.min-plus-multiply@1", StringComparison.Ordinal)))
        {
            return new MathBlockCudaShapeAuthority(
                RequireInputShapeRows(node, 0, inputShapeRows),
                RequireInputShapeColumns(node, 1, inputShapeColumns));
        }
        if (string.Equals(identity, "matrix.append-row@1", StringComparison.Ordinal))
        {
            return new MathBlockCudaShapeAuthority(
                checked(RequireInputShapeRows(node, 0, inputShapeRows) + 1),
                RequireInputShapeColumns(node, 0, inputShapeColumns));
        }
        if (string.Equals(identity, "matrix.diagonal-from-vector@1", StringComparison.Ordinal))
            return new MathBlockCudaShapeAuthority(inputCapacities[0], inputCapacities[0]);
        if (string.Equals(identity, "matrix.reshape@1", StringComparison.Ordinal))
        {
            // A count that no value gives stays 0 and is derived from the capacity and the other count.
            return new MathBlockCudaShapeAuthority(
                TryGetExactNonnegativeInteger(inputExactValues, 1, out var rowCount) ? rowCount : 0,
                TryGetExactNonnegativeInteger(inputExactValues, 2, out var columnCount) ? columnCount : 0);
        }
        if ((string.Equals(identity, "matrix.hankel@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.toeplitz@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.outer-product@1", StringComparison.Ordinal)))
            return new MathBlockCudaShapeAuthority(inputCapacities[0], inputCapacities[1]);
        if (string.Equals(identity, "matrix.stack-rows@1", StringComparison.Ordinal))
            return new MathBlockCudaShapeAuthority(2, Math.Max(inputCapacities[0], inputCapacities[1]));
        if (string.Equals(identity, "complex-matrix.pick@1", StringComparison.Ordinal))
        {
            var dimension = Math.Min(inputCapacities[0], inputCapacities[1]);
            return new MathBlockCudaShapeAuthority(dimension, dimension);
        }
        if (string.Equals(identity, "matrix.kronecker-product@1", StringComparison.Ordinal))
        {
            return new MathBlockCudaShapeAuthority(
                checked(
                    RequireInputShapeRows(node, 0, inputShapeRows) *
                    RequireInputShapeRows(node, 1, inputShapeRows)),
                checked(
                    RequireInputShapeColumns(node, 0, inputShapeColumns) *
                    RequireInputShapeColumns(node, 1, inputShapeColumns)));
        }
        if (string.Equals(identity, "path.lead-lag-transform@1", StringComparison.Ordinal))
        {
            var count = inputCapacities[0];
            return new MathBlockCudaShapeAuthority(count == 0 ? 0 : checked(2 * count - 1), 2);
        }
        if (string.Equals(identity, "sequence.difference@1", StringComparison.Ordinal) &&
            TryGetExactNonnegativeInteger(inputExactValues, 1, out var lag))
        {
            return new MathBlockCudaShapeAuthority(
                checked(RequireInputShapeRows(node, 0, inputShapeRows) - lag),
                0);
        }
        if (IsRollingIdentity(identity) &&
            TryGetExactNonnegativeInteger(inputExactValues, 1, out var width))
        {
            return new MathBlockCudaShapeAuthority(
                checked(RequireInputShapeRows(node, 0, inputShapeRows) - width + 1),
                0);
        }
        if (string.Equals(identity, "vector.concatenate@1", StringComparison.Ordinal))
        {
            return new MathBlockCudaShapeAuthority(
                checked(
                    RequireInputShapeRows(node, 0, inputShapeRows) +
                    RequireInputShapeRows(node, 1, inputShapeRows)),
                0);
        }
        if ((string.Equals(identity, "vector.linspace@1", StringComparison.Ordinal) || string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal)))
        {
            var countInput = string.Equals(identity, "vector.linspace@1", StringComparison.Ordinal) ? 2 : 1;
            if (TryGetExactNonnegativeInteger(inputExactValues, countInput, out var count))
                return new MathBlockCudaShapeAuthority(count, 0);
        }
        if (string.Equals(identity, "vector.slice@1", StringComparison.Ordinal) &&
            TryGetExactNonnegativeInteger(inputExactValues, 2, out var length))
        {
            return new MathBlockCudaShapeAuthority(length, 0);
        }
        if (string.Equals(identity, "point-set.to-matrix@1", StringComparison.Ordinal))
            return new MathBlockCudaShapeAuthority(inputCapacities[0], 2);
        if ((string.Equals(identity, "graph.to-directed-adjacency@1", StringComparison.Ordinal) || string.Equals(identity, "graph.undirected-adjacency-matrix@1", StringComparison.Ordinal) || string.Equals(identity, "graph.undirected-laplacian@1", StringComparison.Ordinal)))
        {
            var rows = RequireInputShapeRows(node, 0, inputShapeRows);
            return new MathBlockCudaShapeAuthority(rows, rows);
        }
        return default;
    }

    private static MathBlockCudaShapeAuthority CompleteShapeAuthority(
        MathBlockProgramNode node,
        int capacity,
        int rows,
        int columns)
    {
        if (rows < 0 || columns < 0)
            throw new InvalidOperationException($"CUDA shape authority for node {node.Index} is negative.");
        switch (node.Type.Kind)
        {
            case MathBlockValueKind.Vector:
            case MathBlockValueKind.ComplexVector:
            case MathBlockValueKind.BooleanVector:
            case MathBlockValueKind.PointSet:
            case MathBlockValueKind.RunSet:
                return new MathBlockCudaShapeAuthority(rows == 0 ? capacity : rows, columns);
            case MathBlockValueKind.Matrix:
            case MathBlockValueKind.ComplexMatrix:
                if (rows == 0 && columns == 0)
                    return new MathBlockCudaShapeAuthority(capacity, capacity);
                if (rows == 0)
                    rows = DivideRoundUp(capacity, columns);
                if (columns == 0)
                    columns = DivideRoundUp(capacity, rows);
                return new MathBlockCudaShapeAuthority(rows, columns);
            default:
                return new MathBlockCudaShapeAuthority(rows, columns);
        }
    }

    private static int DivideRoundUp(int value, int divisor)
    {
        if (value == 0)
            return 0;
        if (divisor <= 0)
            throw new InvalidOperationException("CUDA shape authority is unavailable.");
        return checked(1 + (value - 1) / divisor);
    }

    private static int RequireInputShapeRows(
        MathBlockProgramNode node,
        int inputIndex,
        IReadOnlyList<int> inputShapeRows)
    {
        var rows = inputShapeRows[inputIndex];
        if (rows < 0)
        {
            throw new InvalidOperationException(
                $"CUDA row authority for input {inputIndex} of node {node.Index} is unavailable.");
        }
        return rows;
    }

    private static int RequireInputShapeColumns(
        MathBlockProgramNode node,
        int inputIndex,
        IReadOnlyList<int> inputShapeColumns)
    {
        var columns = inputShapeColumns[inputIndex];
        if (columns < 0)
        {
            throw new InvalidOperationException(
                $"CUDA column authority for input {inputIndex} of node {node.Index} is unavailable.");
        }
        return columns;
    }

    private static int ValueShapeRows(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Matrix => value.AsMatrix().Rows,
        MathBlockValueKind.ComplexMatrix => value.AsComplexMatrix().Rows,
        MathBlockValueKind.Graph => value.AsGraph().VertexCount,
        _ => value.Type.Rows
    };

    private static int ValueShapeColumns(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Matrix => value.AsMatrix().Columns,
        MathBlockValueKind.ComplexMatrix => value.AsComplexMatrix().Columns,
        _ => value.Type.Columns
    };

    private static int ResolvePrototypeCount(
        MathBlockProgramNode node,
        IReadOnlyDictionary<string, MathBlockValue>? prototypeInputs)
    {
        MathBlockValue value;
        if (node.Kind == MathBlockProgramNodeKind.Constant)
            value = node.Value;
        else if (node.Kind == MathBlockProgramNodeKind.Input &&
                 prototypeInputs is not null &&
                 prototypeInputs.TryGetValue(node.RequiredName, out var prototype))
            value = prototype;
        else
            throw new InvalidOperationException($"CUDA shape input for node {node.Index} is unavailable.");

        var scalar = value.AsScalar();
        if (scalar < 0f || scalar > int.MaxValue || scalar != Math.Truncate(scalar))
            throw new InvalidOperationException($"CUDA shape input for node {node.Index} is not a nonnegative integer.");
        return (int)scalar;
    }

    private static long ResolvePayloadBytesLong(MathBlockValueKind kind, int capacity, MathBlockPrecision precision) =>
        MathBlockCudaValueCodec.GetPayloadByteCountLong(kind, capacity, precision);
}
