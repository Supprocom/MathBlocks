namespace Supprocom.MathBlocks.Cuda;

// Scratch sizing: the device scratch every operation node needs.
public sealed partial class MathBlocksCUDAProgram
{
    // UGG override: UGG7001
    // Why: a rolling quantile takes its values, its width and its probability.
    private const int QuantileInputCount = 3;

    // The scratch an operation node needs, or 0 for an always-invalid node, which a scratch rule outside the
    // operation domain also makes (its consumers read the invalid slot at run time).
    internal static int ResolveScratchBytesOrMarkInvalid(
        MathBlockProgramNode node,
        IReadOnlyList<MathBlockProgramNode> nodes,
        MathBlockCudaPayloadLayout payloadLayout) =>
        ResolveScratchBytesOrMarkInvalid(node, nodes, payloadLayout, MathBlocksCudaOptions.Default, MathBlockDomainOptions.Default, enforceWindowBudget: false);

    internal static int ResolveScratchBytesOrMarkInvalid(
        MathBlockProgramNode node,
        IReadOnlyList<MathBlockProgramNode> nodes,
        MathBlockCudaPayloadLayout payloadLayout,
        MathBlocksCudaOptions options,
        MathBlockDomainOptions domainOptions,
        bool enforceWindowBudget)
    {
        if (payloadLayout.AlwaysInvalid[node.Index])
            return 0;
        try
        {
            return ResolveScratchBytes(node, nodes, payloadLayout, options, domainOptions, enforceWindowBudget);
        }
        catch (StaticDomainException)
        {
            payloadLayout.AlwaysInvalid[node.Index] = true;
            return 0;
        }
    }

    internal static int ResolveScratchBytes(
        MathBlockProgramNode node,
        IReadOnlyList<MathBlockProgramNode> nodes,
        MathBlockCudaPayloadLayout payloadLayout) =>
        ResolveScratchBytes(node, nodes, payloadLayout, MathBlocksCudaOptions.Default, MathBlockDomainOptions.Default, enforceWindowBudget: false);

    internal static int ResolveScratchBytes(
        MathBlockProgramNode node,
        IReadOnlyList<MathBlockProgramNode> nodes,
        MathBlockCudaPayloadLayout payloadLayout,
        MathBlocksCudaOptions options,
        MathBlockDomainOptions domainOptions,
        bool enforceWindowBudget)
    {
        if (node.Kind != MathBlockProgramNodeKind.Operation)
            return 0;
        if (WindowCudaBlockCatalog.IsWindowIdentity(node.OperationIdentity))
            return ResolveWindowLaunch(node, payloadLayout, options, enforceWindowBudget, domainOptions.Precision).Launch.ScratchBytes;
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
            node.RequiredOperationIdentity,
            node.Type,
            inputTypes,
            inputCapacities,
            inputShapeRows,
            inputShapeColumns,
            domainOptions);
    }

    internal static int ResolveScratchBytes(
        string identity,
        MathBlockType outputType,
        Supprocom.MathBlocks.MathBlockType[] inputTypes,
        int[] inputCapacities,
        int[] inputShapeRows,
        int[] inputShapeColumns) =>
        ResolveScratchBytes(identity, outputType, inputTypes, inputCapacities, inputShapeRows, inputShapeColumns, MathBlockDomainOptions.Default);

    internal static int ResolveScratchBytes(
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
            var doubleCount = ResolveScratchDoubles(identity, firstCount, Math.Max(rows, 0L), Math.Max(columns, 0L), inputCapacities, domainOptions);
            if (doubleCount != 0)
                return ToScratchBytes(identity, doubleCount, firstCount);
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
    // UGG override: UGG7001
    // Why: the byte size of a 64-bit key or descriptor.
    private const int ScratchUnitBytes = 8;

    private static int ToScratchBytes(string identity, long doubleCount, long rows)
    {
        var bytes = checked(doubleCount * ScratchUnitBytes);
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

    private static long ResolveScratchDoubles(string identity, long firstCount, long rows, long columns, int[] inputCapacities, MathBlockDomainOptions domainOptions)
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
            "graph.triangle-count@1" => checked(firstCount * MathBlockSampleSizes.Triangle + MathBlockSampleSizes.Single),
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
        if (selected < 0 || selected > count)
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
}
