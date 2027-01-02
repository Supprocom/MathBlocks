namespace Supprocom.MathBlocks;

// The working memory an operation needs, written once for both sides: the planner sizes a slot's scratch with it and the device dispatcher
// compares it with the size the slot holds. Plain static methods over integers, with no allocation, no collections and no generics, so one
// source serves CoreCLR and the device (the generator translates this file with the dispatcher).
//
// The unit is eight bytes, whatever the precision: the kernels keep 64-bit keys, edge descriptors, integers and values in the scratch, and none
// of these is larger than the unit its count is written for. The result is monotone in every size up to the largest subset size, so a
// plan made from capacities covers every run whose counts are within them. Above it the operations that work through the subsets of their rows
// refuse their input before they touch the scratch, and need none.
//
// Family and opcode are those of MathBlockCudaDeviceModule.GetOperation. firstCount, secondCount and thirdCount are the element counts of the
// first three inputs; rows and columns are those of the first input; largestSubsetSize is that of the domain options. An operation that is not
// listed needs none. The comment above a case names the operation of each of its opcodes, and a test compares them with the device module.
internal static class MathBlockScratchRequirement
{
    internal static long Units(int family, int opcode, long firstCount, long secondCount, long thirdCount, long rows, long columns,
        long largestSubsetSize)
    {
        return AdvancedUnits(family, opcode, firstCount, rows)
            + GeometryUnits(family, opcode, firstCount, secondCount)
            + GraphUnits(family, opcode, firstCount, rows)
            + MatrixUnits(family, opcode, firstCount, rows, columns, largestSubsetSize)
            + ProbabilityUnits(family, opcode, firstCount, rows, columns)
            + SequencePathUnits(family, opcode, firstCount, secondCount, columns)
            + StatisticsUnits(family, opcode, firstCount, columns)
            + TransportUnits(family, opcode, firstCount, secondCount, thirdCount, rows, columns)
            + VectorUnits(family, opcode, firstCount);
    }

    // Advanced
    private static long AdvancedUnits(int family, int opcode, long firstCount, long rows)
    {
        if (family == 0)
        {
            // 0 capacity.choquet-integral@1
            // 6 inequality.gini-coefficient@1
            // 7 inequality.lorenz-curve@1
            // 13 shape.greatest-convex-minorant@1
            // 14 shape.is-completely-monotone@1
            // 16 shape.least-concave-majorant@1
            if (opcode == 0 || opcode == 6 || opcode == 7 || opcode == 13 || opcode == 14 || opcode == 16)
                return firstCount;
            // 9 markov.stationary-distribution@1
            if (opcode == 9)
                return rows;
            // 10 order.isotonic-regression@1
            // 11 order.majorizes@1
            if (opcode == 10 || opcode == 11)
                return firstCount * 3L;
        }

        return 0L;
    }

    // Geometry
    private static long GeometryUnits(int family, int opcode, long firstCount, long secondCount)
    {
        if (family == 2)
        {
            // 4 geometry.convex-hull@1
            if (opcode == 4)
                return firstCount * 8L;
            // 5 geometry.delaunay-graph@1
            if (opcode == 5)
                return firstCount * firstCount + firstCount;
            // 7 geometry.discrete-frechet-distance@1
            if (opcode == 7)
                return firstCount * secondCount;
            // 21 topology.zero-dimensional-persistence@1
            if (opcode == 21)
                return firstCount * (firstCount - 1L) * 2L + firstCount * 2L;
        }

        return 0L;
    }

    // Graph: rows is the vertex count and firstCount the edge count.
    private static long GraphUnits(int family, int opcode, long firstCount, long rows)
    {
        if (family == 3)
        {
            // 0 graph.algebraic-connectivity@1
            if (opcode == 0)
                return rows > 1L ? rows * rows * 2L + rows * 2L : 0L;
            // 2 graph.connected-component-count@1
            // 7 graph.is-connected@1
            // 9 graph.page-rank@1
            if (opcode == 2 || opcode == 7 || opcode == 9)
                return rows * 2L;
            // 5 graph.hodge-potential@1
            if (opcode == 5)
                return rows > 1L ? 2L * (rows - 1L) * (rows - 1L) + 2L * (rows - 1L) : 0L;
            // 8 graph.minimum-spanning-forest@1
            if (opcode == 8)
                return firstCount * 4L + rows * 2L;
            // 11 graph.triangle-count@1
            if (opcode == 11)
                return firstCount * 3L + 1L;
            // 14 graph.undirected-shortest-paths@1
            if (opcode == 14)
                return rows;
        }

        return 0L;
    }

    // Matrix
    private static long MatrixUnits(int family, int opcode, long firstCount, long rows, long columns, long largestSubsetSize)
    {
        if (family == 4)
        {
            // 26 matrix.determinant@1
            // 30 matrix.is-positive-definite@1
            // 38 matrix.rank@1
            if (opcode == 26 || opcode == 30 || opcode == 38)
                return firstCount;
            // 29 matrix.inverse@1
            // 33 matrix.largest-symmetric-eigenvalue@1
            // 40 matrix.smallest-symmetric-eigenvalue@1
            // 41 matrix.solve@1
            // 43 matrix.symmetric-eigenvalues@1
            if (opcode == 29 || opcode == 33 || opcode == 40 || opcode == 41 || opcode == 43)
                return firstCount + rows * 2L;
            // 28 matrix.integer-power@1
            // 32 matrix.is-totally-nonnegative@1
            if (opcode == 28 || opcode == 32)
                return firstCount * 2L;
            // 37 matrix.principal-minors@1
            if (opcode == 37)
                return rows > largestSubsetSize ? 0L : firstCount * 2L;
            // 27 matrix.exponential@1
            // 34 matrix.maximal-minors@1
            if (opcode == 27 || opcode == 34)
                return firstCount * 3L;
            // 35 matrix.perron-value@1
            // 36 matrix.perron-vector@1
            if (opcode == 35 || opcode == 36)
                return rows * 3L;
            // 39 matrix.schur-complement@1
            if (opcode == 39)
                return firstCount * 10L;
            // 42 matrix.spectral-norm@1
            if (opcode == 42)
                return columns * columns * 2L + columns * 2L;
        }

        return 0L;
    }

    // Probability
    private static long ProbabilityUnits(int family, int opcode, long firstCount, long rows, long columns)
    {
        if (family == 5)
        {
            // 6 information.conditional-mutual-information@1
            if (opcode == 6)
                return firstCount * 3L;
            // 10 information.jensen-shannon@1
            if (opcode == 10)
                return firstCount;
            // 12 information.mutual-information@1
            if (opcode == 12)
                return rows + columns;
            // 20 polynomial.elementary-symmetric@1
            if (opcode == 20)
                return firstCount + 1L;
        }

        return 0L;
    }

    // SequencePath
    private static long SequencePathUnits(int family, int opcode, long firstCount, long secondCount, long columns)
    {
        if (family == 7)
        {
            // 3 sequence.rolling-maximum@1
            // 6 sequence.rolling-minimum@1
            if (opcode == 3 || opcode == 6)
                return firstCount;
            // 11 transform.haar@1
            if (opcode == 11)
                return firstCount;
            // 14 path.dynamic-time-warping@1
            if (opcode == 14)
                return 2L * (secondCount + 1L);
            // 27 path.signature-level-three@1
            if (opcode == 27)
                return columns * columns + columns * 2L;
            // 28 path.signature-level-two@1
            if (opcode == 28)
                return columns * 2L;
            // 45 sequence.exponential-moving-average-masked@1
            // 46 sequence.exponential-moving-average-masked-valid@1
            if (opcode == 45 || opcode == 46)
                return firstCount + 1L;
        }

        return 0L;
    }

    // Statistics
    private static long StatisticsUnits(int family, int opcode, long firstCount, long columns)
    {
        if (family == 8)
        {
            // 2 statistics.covariance-matrix@1
            if (opcode == 2)
                return columns;
            // The 8 four-byte values per row of MathBlockColumnDistance.Correlation (4 eight-byte units per row).
            // 3 statistics.distance-correlation@1
            if (opcode == 3)
                return firstCount * 4L;
            // A copy of the values and the merge sort's second array.
            // 5 statistics.interquartile-range@1
            // 10 statistics.median-absolute-deviation@1
            // 17 statistics.pseudomedian@2
            if (opcode == 5 || opcode == 10 || opcode == 17)
                return firstCount * 2L;
            // 6 statistics.kendall-tau-b@1
            if (opcode == 6)
                return firstCount;
            // Two rank vectors and the two index arrays of their sort, in units that hold a Double rank.
            // 23 statistics.spearman-correlation@1
            if (opcode == 23)
                return firstCount * 3L;
            // The pair slopes and the merge sort's second array.
            // 24 statistics.theil-sen-slope@1
            if (opcode == 24)
                return firstCount * (firstCount - 1L);
        }

        return 0L;
    }

    // Transport
    private static long TransportUnits(int family, int opcode, long firstCount, long secondCount, long thirdCount, long rows, long columns)
    {
        if (family == 9)
        {
            // Both sorted columns, each with the other array of its merge.
            // 2 transport.energy-distance@1
            if (opcode == 2)
                return firstCount + secondCount;
            // Hungarian algorithm scratch: MathBlockAssignment.ScratchUnitsPerRow (3) units per (rows + 1).
            // 3 transport.minimum-assignment@2
            if (opcode == 3)
                return 3L * (rows + 1L);
            // 6 transport.sinkhorn-coupling@1
            if (opcode == 6)
                return firstCount + rows + columns;
            // 7 transport.uniform-wasserstein@1
            if (opcode == 7)
                return firstCount * 3L;
            // 8 transport.weighted-wasserstein-1@1
            if (opcode == 8)
                return firstCount + thirdCount;
        }

        return 0L;
    }

    // Vector
    private static long VectorUnits(int family, int opcode, long firstCount)
    {
        if (family == 10)
        {
            // 14 vector.geometric-mean@1
            if (opcode == 14)
                return firstCount;
            // 24 vector.median@1
            // 35 vector.quantile@1
            // 43 vector.sort@1
            if (opcode == 24 || opcode == 35 || opcode == 43)
                return firstCount * 2L;
        }

        return 0L;
    }
}
