namespace Supprocom.MathBlocks.Cuda;

// Scratch sizing: the device scratch every operation node needs.
internal static partial class MathBlockCudaPlanner
{
    // UGG override: UGG7001
    // Why: a rolling quantile takes its values, its width and its probability.
    private const int QuantileInputCount = 3;

    // The bounds of a window form's scratch: it is sized for at most this many blocks (one per block of rows) and for as many whole blocks as
    // fit this many bytes, and always for at least one block.
    private const int MaximumWindowScratchBlocks = 65_535;
    private const long WindowScratchBytes = 256L * 1024 * 1024;

    // The scratch an operation node needs, or 0 for an always-invalid node, which a scratch rule outside the
    // operation domain also makes.
    internal static int ResolveScratchBytesOrMarkInvalid(
        MathBlockProgramNode node,
        IReadOnlyList<MathBlockProgramNode> nodes,
        MathBlockCudaPayloadLayout payloadLayout,
        int blockSize,
        MathBlockDomainOptions domainOptions)
    {
        if (payloadLayout.AlwaysInvalid[node.Index])
            return 0;
        try
        {
            return ResolveScratchBytes(node, nodes, payloadLayout, blockSize, domainOptions);
        }
        catch (StaticDomainException)
        {
            payloadLayout.AlwaysInvalid[node.Index] = true;
            return 0;
        }
    }

    private static int ResolveScratchBytes(
        MathBlockProgramNode node,
        IReadOnlyList<MathBlockProgramNode> nodes,
        MathBlockCudaPayloadLayout payloadLayout,
        int blockSize,
        MathBlockDomainOptions domainOptions)
    {
        if (node.Kind != MathBlockProgramNodeKind.Operation)
            return 0;
        if (WindowCudaBlockCatalog.IsWindowIdentity(node.OperationIdentity))
            return ResolveWindowScratchBytes(node, payloadLayout, blockSize, domainOptions.Precision);
        var inputTypes = new MathBlockType[node.Inputs.Count];
        var inputCapacities = new int[node.Inputs.Count];
        var inputShapeRows = new int[node.Inputs.Count];
        var inputShapeColumns = new int[node.Inputs.Count];
        for (var index = 0; index < node.Inputs.Count; index++)
        {
            var input = node.Inputs[index];
            inputTypes[index] = nodes[input].Type;
            inputCapacities[index] = payloadLayout.Capacities[input];
            inputShapeRows[index] = ViewRows(payloadLayout.ResolvedTypes[input].Kind, payloadLayout.ShapeRows[input], payloadLayout.ShapeKnown[input]);
            inputShapeColumns[index] = ViewColumns(payloadLayout.ResolvedTypes[input].Kind, payloadLayout.ShapeColumns[input], payloadLayout.ShapeKnown[input]);
        }
        if (((string.Equals(node.OperationIdentity, "sequence.rolling-median@1", StringComparison.Ordinal) || string.Equals(node.OperationIdentity, "sequence.rolling-quantile@1", StringComparison.Ordinal))) &&
            node.Inputs.Count is >= MathBlockSampleSizes.Pair &&
            payloadLayout.ExactValues[node.Inputs[1]] is { } widthValue &&
            widthValue.Type.Kind == MathBlockValueKind.Scalar)
        {
            var width = widthValue.AsScalar();
            if (width > 0f && width <= int.MaxValue && width == Math.Truncate(width))
            {
                var inputCount = payloadLayout.Capacities[node.Inputs[0]];
                if ((int)width == MathBlockSampleSizes.Single)
                    return 0;
                if (string.Equals(node.OperationIdentity, "sequence.rolling-quantile@1", StringComparison.Ordinal) &&
                    node.Inputs.Count is >= QuantileInputCount &&
                    payloadLayout.ExactValues[node.Inputs[2]] is { } probabilityValue &&
                    probabilityValue.Type.Kind == MathBlockValueKind.Scalar &&
                    probabilityValue.AsScalar() is 0f or 1f)
                {
                    // One int32 index per input row, whatever the precision.
                    return checked(inputCount * sizeof(int));
                }
                return ResolveRollingOrderStatisticScratchBytes(inputCount, (int)width);
            }
        }
        return ResolveScratchBytes(
            node.OperationIdentity!,
            node.Type,
            inputTypes,
            inputCapacities,
            inputShapeRows,
            inputShapeColumns,
            domainOptions);
    }

    private static int ResolveScratchBytes(
        string identity,
        MathBlockType outputType,
        Supprocom.MathBlocks.MathBlockType[] inputTypes,
        int[] inputCapacities,
        int[] inputShapeRows,
        int[] inputShapeColumns,
        MathBlockDomainOptions domainOptions)
    {
        if (inputTypes.Length != inputCapacities.Length ||
            inputTypes.Length != inputShapeRows.Length ||
            inputTypes.Length != inputShapeColumns.Length)
        {
            throw new ArgumentException("CUDA scratch input metadata is inconsistent.");
        }
        if ((string.Equals(identity, "sequence.rolling-median@1", StringComparison.Ordinal) || string.Equals(identity, "sequence.rolling-quantile@1", StringComparison.Ordinal)))
        {
            return inputCapacities.Length == 0
                ? 0
                : ResolveRollingOrderStatisticScratchBytes(
                    inputCapacities[0],
                    inputCapacities[0]);
        }
        if (inputTypes.Length != 0)
        {
            long firstCount = inputCapacities[0];
            long rows = inputShapeRows[0];
            long columns = inputShapeColumns[0];
            if (RequiresScratchRows(identity) && rows < 0)
                throw new InvalidOperationException($"CUDA scratch row authority is unavailable for '{identity}'.");
            if (RequiresScratchColumns(identity) && columns < 0)
                throw new InvalidOperationException($"CUDA scratch column authority is unavailable for '{identity}'.");
            var unitCount = ResolveScratchUnits(identity, firstCount, Math.Max(rows, 0L), Math.Max(columns, 0L), inputCapacities, domainOptions);
            if (unitCount != 0)
                return ToScratchBytes(identity, unitCount, firstCount);
        }
        if (outputType.Kind is not MathBlockValueKind.Scalar and not MathBlockValueKind.Boolean)
            return 0;
        var bytes = 0;
        for (var index = 0; index < inputTypes.Length; index++)
        {
            // Twice the payload: a reduction's scratch holds one unit of ScratchUnitBytes per element (an order key of 64 bits, for one), not one value.
            var inputBytes = checked(ResolvePayloadBytes(inputTypes[index].Kind, inputCapacities[index], domainOptions.Precision) * 2);
            if (inputBytes > bytes)
                bytes = inputBytes;
        }
        return bytes;
    }

    // Scratch units that depend on the first input's row count alone: the merge sorts hold the data and the other array
    // of the merge (the pair forms sort n(n+1)/2 or n(n-1)/2 elements, twice that with the other array).
    private static long? ScratchDoublesOfRows(string identity, long n) => identity switch
    {
        "statistics.pseudomedian@1" => checked(n * (n + 1)),
        "statistics.theil-sen-slope@1" => checked(n * (n - 1)),
        "statistics.interquartile-range@1" or "statistics.median-absolute-deviation@1" or "vector.median@1" or
            "vector.quantile@1" or "vector.sort@1" => checked(n * 2),
        "inequality.lorenz-curve@1" or "statistics.kendall-tau-b@1" => n,
        "order.majorizes@1" or "transport.uniform-wasserstein@1" => checked(n * 3),
        // A count of scratch units (ScratchUnitBytes each), not bytes: 8 units per row for the hull's keys and indices.
        "geometry.convex-hull@1" => checked(n * 8),
        "topology.zero-dimensional-persistence@1" => checked(n * (n - 1) * 2 + n * 2),
        _ => null
    };

    // The largest row count whose scratch fits the int byte count of the plan, or null when the rule is not a function of the rows.
    private static long? MaximumScratchRows(string identity)
    {
        if (ScratchDoublesOfRows(identity, 1) is null)
            return null;
        long low = 1;
        long high = int.MaxValue;
        while (low < high)
        {
            var middle = low + ((high - low + 1) / 2);
            if (ScratchDoublesOfRows(identity, middle) is { } doubles && doubles <= int.MaxValue / ScratchUnitBytes)
                low = middle;
            else
                high = middle - 1;
        }

        return low;
    }

    // The scratch of a family kernel is counted in units of eight bytes, whatever the size of a value: the kernels keep 64-bit order keys, edge and
    // run descriptors, integers and values in it, and none of these is larger than the unit its count was written for.
    // It is the size of a 64-bit key or descriptor, not of a value, so it is the same in Single and Double (a Double value fits the unit too).
    private const int ScratchUnitBytes = 8;

    private static int ToScratchBytes(string identity, long unitCount, long rows)
    {
        var bytes = checked(unitCount * ScratchUnitBytes);
        if (bytes <= int.MaxValue)
            return (int)bytes;
        throw MaximumScratchRows(identity) is { } maximum
            ? new InvalidOperationException(string.Create(
                System.Globalization.CultureInfo.InvariantCulture,
                $"{identity}: CUDA supports at most {maximum:N0} rows (scratch byte count); got {rows:N0}."))
            : new InvalidOperationException(string.Create(
                System.Globalization.CultureInfo.InvariantCulture,
                $"{identity}: the CUDA scratch of {bytes:N0} bytes for this shape exceeds the supported {int.MaxValue:N0} bytes."));
    }

    private static long ResolveScratchUnits(string identity, long firstCount, long rows, long columns, int[] inputCapacities, MathBlockDomainOptions domainOptions)
    {
        if (ScratchDoublesOfRows(identity, firstCount) is { } byRows)
            return byRows;
        return identity switch
        {
            "matrix.determinant@1" or "matrix.rank@1" or
                "matrix.is-positive-definite@1" => firstCount,
            "matrix.solve@1" or "matrix.inverse@1" => checked(firstCount + rows * 2),
            "matrix.symmetric-eigenvalues@1" or
                "matrix.smallest-symmetric-eigenvalue@1" or
                "matrix.largest-symmetric-eigenvalue@1" => checked(firstCount + rows * 2),
            "matrix.integer-power@1" => checked(firstCount * 2),
            "matrix.exponential@1" => checked(firstCount * 3),
            "matrix.is-totally-nonnegative@1" or
                "matrix.principal-minors@1" => checked(firstCount * 2),
            "matrix.maximal-minors@1" => checked(firstCount * 3),
            "matrix.perron-vector@1" or "matrix.perron-value@1" => checked(rows * 3),
            "matrix.spectral-norm@1" => checked(columns * columns * 2 + columns * 2),
            "matrix.schur-complement@1" => checked(firstCount * 10),
            "polynomial.elementary-symmetric@1" => checked(firstCount + 1),
            // The decay table of the masked EMA holds maximum missing + 2 floats, and the maximum missing is limited to the row count.
            "sequence.exponential-moving-average-masked@1" or "sequence.exponential-moving-average-masked-valid@1" => checked(firstCount + 1),
            "information.jensen-shannon@1" => firstCount,
            "information.mutual-information@1" => checked(rows + columns),
            "information.conditional-mutual-information@1" => checked(firstCount * 3),
            "sequence.rolling-maximum@1" or
                "sequence.rolling-minimum@1" or
                "transform.haar@1" => firstCount,
            "path.dynamic-time-warping@1" => checked(
                2 * (inputCapacities[1] + 1)),
            "path.signature-level-two@1" => checked(columns * 2),
            "path.signature-level-three@1" => checked(columns * columns + columns * 2),
            "statistics.covariance-matrix@1" => columns,
            "statistics.distance-correlation@1" => checked(firstCount * firstCount * 2 + firstCount),
            "statistics.spearman-correlation@1" => checked(firstCount * 2),
            "geometry.delaunay-graph@1" => checked(firstCount * firstCount + firstCount),
            "geometry.discrete-frechet-distance@1" => checked(
                firstCount * inputCapacities[1]),
            "graph.algebraic-connectivity@1" => checked(rows * rows * 2 + rows * 2),
            "graph.connected-component-count@1" or "graph.is-connected@1" => checked(rows * 2),
            "graph.hodge-potential@1" => checked(
                2 * (rows - 1) * (rows - 1) + 2 * (rows - 1)),
            // A count of scratch units (ScratchUnitBytes each) for the edge descriptors and the union-find arrays, not bytes of values.
            "graph.minimum-spanning-forest@1" => checked(firstCount * 4 + rows * 2),
            "graph.page-rank@1" => checked(rows * 2),
            "graph.triangle-count@1" => checked(firstCount * 3 + 1),
            "graph.undirected-shortest-paths@1" => rows,
            "capacity.choquet-integral@1" => firstCount,
            "markov.stationary-distribution@1" => rows,
            "order.isotonic-regression@1" => checked(firstCount * 3),
            "shape.greatest-convex-minorant@1" or
                "shape.is-completely-monotone@1" or
                "shape.least-concave-majorant@1" => firstCount,
            "transport.minimum-assignment@1" => ResolveAssignmentScratch(checked((int)rows), domainOptions),
            "transport.sinkhorn-coupling@1" => checked(firstCount + rows + columns),
            "transport.weighted-wasserstein-1@1" => checked(
                firstCount + inputCapacities[2]),
            _ => 0
        };
    }

    private static bool RequiresScratchRows(string identity) => (string.Equals(identity, "matrix.solve@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.inverse@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.symmetric-eigenvalues@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.smallest-symmetric-eigenvalue@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.largest-symmetric-eigenvalue@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.perron-vector@1", StringComparison.Ordinal) || string.Equals(identity, "matrix.perron-value@1", StringComparison.Ordinal) || string.Equals(identity, "information.mutual-information@1", StringComparison.Ordinal) || string.Equals(identity, "graph.algebraic-connectivity@1", StringComparison.Ordinal) || string.Equals(identity, "graph.connected-component-count@1", StringComparison.Ordinal) || string.Equals(identity, "graph.is-connected@1", StringComparison.Ordinal) || string.Equals(identity, "graph.hodge-potential@1", StringComparison.Ordinal) || string.Equals(identity, "graph.minimum-spanning-forest@1", StringComparison.Ordinal) || string.Equals(identity, "graph.page-rank@1", StringComparison.Ordinal) || string.Equals(identity, "graph.undirected-shortest-paths@1", StringComparison.Ordinal) || string.Equals(identity, "markov.stationary-distribution@1", StringComparison.Ordinal) || string.Equals(identity, "transport.minimum-assignment@1", StringComparison.Ordinal) || string.Equals(identity, "transport.sinkhorn-coupling@1", StringComparison.Ordinal));

    private static bool RequiresScratchColumns(string identity) => (string.Equals(identity, "matrix.spectral-norm@1", StringComparison.Ordinal) || string.Equals(identity, "information.mutual-information@1", StringComparison.Ordinal) || string.Equals(identity, "path.signature-level-two@1", StringComparison.Ordinal) || string.Equals(identity, "path.signature-level-three@1", StringComparison.Ordinal) || string.Equals(identity, "statistics.covariance-matrix@1", StringComparison.Ordinal) || string.Equals(identity, "transport.sinkhorn-coupling@1", StringComparison.Ordinal));

    private static int BinomialCoefficient(int count, int selected)
    {
        if (selected < 0 || count < 0 || selected > count)
            return 0;
        if (selected > count - selected)
            selected = count - selected;
        var result = 1L;
        for (var index = 1; index <= selected; index++)
            result = checked(result * (count - selected + index) / index);
        return checked((int)result);
    }

    private static int ResolveAssignmentScratch(int size, MathBlockDomainOptions domainOptions)
    {
        if (size < 0 || size > domainOptions.MaximumExplicitSubsetSize)
            throw new StaticDomainException("CUDA assignment shape is outside the operation domain.");
        return checked(2 * (1 << size));
    }

    // A window kernel runs one row or one block of rows per thread (WindowCudaBlockCatalog.RowsPerThread). Each thread owns the scratch values
    // of the planned width, so a block takes those values x the bytes of one number of the precision x the block size. The width is the exact
    // width input (a prototype); without one, the series length bounds the width of the O(w) sources. The scratch is for the blocks the rows
    // need, within MaximumWindowScratchBlocks and WindowScratchBytes, and for at least one block.
    private static int ResolveWindowScratchBytes(
        MathBlockProgramNode node,
        MathBlockCudaPayloadLayout payloadLayout,
        int blockSize,
        MathBlockPrecision precision)
    {
        var identity = node.OperationIdentity!;
        // One window scratch element is one number of the precision.
        var elementBytes = MathBlockElementLayout.For(precision).ElementBytes;
        var source = WindowCudaBlockCatalog.Resolve(identity).Opcode / 2;
        var rows = (long)payloadLayout.Capacities[node.Index];
        long width;
        long? plannedWidth = null;
        if (payloadLayout.ExactValues[node.Inputs[ResolveWindowWidthInput(node)]] is { } widthValue &&
            widthValue.Type.Kind == MathBlockValueKind.Scalar)
        {
            var exact = widthValue.AsScalar();
            width = exact >= MathBlockBounds.UnitMinimum && exact <= int.MaxValue && exact == Math.Truncate(exact) ? (long)exact : 0L;
            plannedWidth = width;
        }
        else if (WindowCudaBlockCatalog.RequiresPlanTimeWidth(source))
        {
            throw new InvalidOperationException($"CUDA window scratch for {identity} needs a plan-time width.");
        }
        else
        {
            width = rows;
        }
        var rowsPerThread = WindowCudaBlockCatalog.RowsPerThread(source, plannedWidth);
        var threads = (rows + rowsPerThread - 1L) / rowsPerThread;
        var wantedBlocks = threads <= blockSize ? 1L : (threads + blockSize - 1L) / blockSize;
        var rowBlocks = Math.Min(wantedBlocks, MaximumWindowScratchBlocks);
        var perThread = WindowCudaBlockCatalog.ScratchDoubles(source, width);
        if (perThread == 0L)
            return 0;
        if (perThread > int.MaxValue / (elementBytes * (long)blockSize))
        {
            throw new InvalidOperationException(string.Create(
                System.Globalization.CultureInfo.InvariantCulture,
                $"{identity}: CUDA supports widths of at most {WindowCudaBlockCatalog.MaximumWidth(source, blockSize, precision):N0} for this operation (scratch byte count); got {width:N0}."));
        }
        var blockBytes = perThread * elementBytes * blockSize;
        var budgetBlocks = WindowScratchBytes / blockBytes;
        var blocks = Math.Max(1L, Math.Min(budgetBlocks, rowBlocks));
        return (int)(blockBytes * blocks);
    }

    // The width follows the source inputs: second to last for a form (fill is last), last for a sibling. A masked form has the
    // maximum missing between the width and the fill, so its width is third to last (a masked sibling: second to last).
    private static int ResolveWindowWidthInput(MathBlockProgramNode node)
    {
        var opcode = WindowCudaBlockCatalog.Resolve(node.OperationIdentity!).Opcode;
        var sibling = opcode % 2 != 0;
        if (opcode >= WindowCudaBlockCatalog.MaskedFirstOpcode)
            return node.Inputs.Count - (sibling ? 2 : 3);
        return node.Inputs.Count - (sibling ? 1 : 2);
    }

    private static bool WindowSeriesLengthsDiffer(
        MathBlockType[] inputTypes,
        int[] inputShapeRows)
    {
        var rows = -1;
        for (var index = 0; index < inputTypes.Length; index++)
        {
            if (inputTypes[index].Kind is not (MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector))
                continue;
            if (rows < 0)
                rows = inputShapeRows[index];
            else if (rows != inputShapeRows[index])
                return true;
        }
        return false;
    }

    private static int ResolveRollingOrderStatisticScratchBytes(int inputCount, int windowWidth)
    {
        if (inputCount <= 0 || windowWidth <= MathBlockSampleSizes.Single)
            return 0;
        if (windowWidth > inputCount)
        {
            throw new InvalidOperationException(
                "CUDA rolling window shape exceeds its input.");
        }
        // The 36 bytes per input row and the 8 bytes per window row are the 64-bit keys and the int32 and 64-bit work arrays of the rolling
        // order-statistic kernel, not values, so they do not depend on the precision.
        var bytes = checked(
            checked((long)inputCount * 36) +
            checked((long)windowWidth * 8) +
            checked((long)MathBlockCudaDeviceModule.VirtualLaneCount * sizeof(int) * 2));
        if (bytes > int.MaxValue)
        {
            throw new InvalidOperationException(
                "CUDA rolling order-statistic scratch exceeds the supported resource range.");
        }
        return (int)bytes;
    }
}
