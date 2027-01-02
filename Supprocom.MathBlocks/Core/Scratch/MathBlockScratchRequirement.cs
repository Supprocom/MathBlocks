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
    private enum Family
    {
        Advanced = 0,
        Geometry = 2,
        Graph = 3,
        Matrix = 4,
        Probability = 5,
        SequencePath = 7,
        Statistics = 8,
        Transport = 9,
        Vector = 10
    }

    private enum AdvancedOpcode
    {
        ChoquetIntegral = 0,
        GiniCoefficient = 6,
        LorenzCurve = 7,
        MarkovStationaryDistribution = 9,
        IsotonicRegression = 10,
        Majorizes = 11,
        GreatestConvexMinorant = 13,
        IsCompletelyMonotone = 14,
        LeastConcaveMajorant = 16
    }

    private enum GeometryOpcode
    {
        ConvexHull = 4,
        DelaunayGraph = 5,
        DiscreteFrechetDistance = 7,
        ZeroDimensionalPersistence = 21
    }

    private enum GraphOpcode
    {
        AlgebraicConnectivity = 0,
        ConnectedComponentCount = 2,
        HodgePotential = 5,
        IsConnected = 7,
        MinimumSpanningForest = 8,
        PageRank = 9,
        TriangleCount = 11,
        UndirectedShortestPaths = 14
    }

    private enum MatrixOpcode
    {
        Determinant = 26,
        Exponential = 27,
        IntegerPower = 28,
        Inverse = 29,
        IsPositiveDefinite = 30,
        IsTotallyNonnegative = 32,
        LargestSymmetricEigenvalue = 33,
        MaximalMinors = 34,
        PerronValue = 35,
        PerronVector = 36,
        PrincipalMinors = 37,
        Rank = 38,
        SchurComplement = 39,
        SmallestSymmetricEigenvalue = 40,
        Solve = 41,
        SpectralNorm = 42,
        SymmetricEigenvalues = 43
    }

    private enum ProbabilityOpcode
    {
        ConditionalMutualInformation = 6,
        JensenShannon = 10,
        MutualInformation = 12,
        ElementarySymmetric = 20
    }

    private enum SequencePathOpcode
    {
        RollingMaximum = 3,
        RollingMinimum = 6,
        Haar = 11,
        DynamicTimeWarping = 14,
        SignatureLevelThree = 27,
        SignatureLevelTwo = 28,
        ExponentialMovingAverageMasked = 45,
        ExponentialMovingAverageMaskedValid = 46
    }

    private enum StatisticsOpcode
    {
        CovarianceMatrix = 2,
        DistanceCorrelation = 3,
        InterquartileRange = 5,
        KendallTauB = 6,
        MedianAbsoluteDeviation = 10,
        Pseudomedian = 17,
        SpearmanCorrelation = 23,
        TheilSenSlope = 24
    }

    private enum TransportOpcode
    {
        EnergyDistance = 2,
        MinimumAssignment = 3,
        SinkhornCoupling = 6,
        UniformWasserstein = 7,
        WeightedWasserstein1 = 8
    }

    private enum VectorOpcode
    {
        GeometricMean = 14,
        Median = 24,
        Quantile = 35,
        Sort = 43
    }

    internal static long Units(int family, int opcode, long firstCount, long secondCount, long thirdCount, long rows, long columns,
        long largestSubsetSize)
    {
        switch ((Family)family)
        {
            case Family.Advanced:
                return AdvancedUnits(opcode, firstCount, rows);
            case Family.Geometry:
                return GeometryUnits(opcode, firstCount, secondCount);
            case Family.Graph:
                return GraphUnits(opcode, firstCount, rows);
            case Family.Matrix:
                return MatrixUnits(opcode, firstCount, rows, columns, largestSubsetSize);
            case Family.Probability:
                return ProbabilityUnits(opcode, firstCount, rows, columns);
            case Family.SequencePath:
                return SequencePathUnits(opcode, firstCount, secondCount, columns);
            case Family.Statistics:
                return StatisticsUnits(opcode, firstCount, columns);
            case Family.Transport:
                return TransportUnits(opcode, firstCount, secondCount, thirdCount, rows, columns);
            case Family.Vector:
                return VectorUnits(opcode, firstCount);
            default:
                return 0L;
        }
    }

    // Advanced
    private static long AdvancedUnits(int opcode, long firstCount, long rows)
    {
        switch ((AdvancedOpcode)opcode)
        {
            // 0 capacity.choquet-integral@1
            // 6 inequality.gini-coefficient@1
            // 7 inequality.lorenz-curve@1
            // 13 shape.greatest-convex-minorant@1
            // 14 shape.is-completely-monotone@1
            // 16 shape.least-concave-majorant@1
            case AdvancedOpcode.ChoquetIntegral:
            case AdvancedOpcode.GiniCoefficient:
            case AdvancedOpcode.LorenzCurve:
            case AdvancedOpcode.GreatestConvexMinorant:
            case AdvancedOpcode.IsCompletelyMonotone:
            case AdvancedOpcode.LeastConcaveMajorant:
                return firstCount;
            // 9 markov.stationary-distribution@1
            case AdvancedOpcode.MarkovStationaryDistribution:
                return rows;
            // 10 order.isotonic-regression@1
            // 11 order.majorizes@1
            case AdvancedOpcode.IsotonicRegression:
            case AdvancedOpcode.Majorizes:
                return firstCount * 3L;
            default:
                return 0L;
        }
    }

    // Geometry
    private static long GeometryUnits(int opcode, long firstCount, long secondCount)
    {
        switch ((GeometryOpcode)opcode)
        {
            // 4 geometry.convex-hull@1
            case GeometryOpcode.ConvexHull:
                return firstCount * 8L;
            // 5 geometry.delaunay-graph@1
            case GeometryOpcode.DelaunayGraph:
                return firstCount * firstCount + firstCount;
            // 7 geometry.discrete-frechet-distance@1
            case GeometryOpcode.DiscreteFrechetDistance:
                return firstCount * secondCount;
            // 21 topology.zero-dimensional-persistence@1
            case GeometryOpcode.ZeroDimensionalPersistence:
                return firstCount * (firstCount - 1L) * 2L + firstCount * 2L;
            default:
                return 0L;
        }
    }

    // Graph: rows is the vertex count and firstCount the edge count.
    private static long GraphUnits(int opcode, long firstCount, long rows)
    {
        switch ((GraphOpcode)opcode)
        {
            // 0 graph.algebraic-connectivity@1
            case GraphOpcode.AlgebraicConnectivity:
                return AlgebraicConnectivityUnits(rows);
            // 2 graph.connected-component-count@1
            // 7 graph.is-connected@1
            // 9 graph.page-rank@1
            case GraphOpcode.ConnectedComponentCount:
            case GraphOpcode.IsConnected:
            case GraphOpcode.PageRank:
                return rows * 2L;
            // 5 graph.hodge-potential@1
            case GraphOpcode.HodgePotential:
                return HodgePotentialUnits(rows);
            // 8 graph.minimum-spanning-forest@1
            case GraphOpcode.MinimumSpanningForest:
                return firstCount * 4L + rows * 2L;
            // 11 graph.triangle-count@1
            case GraphOpcode.TriangleCount:
                return firstCount * 3L + 1L;
            // 14 graph.undirected-shortest-paths@1
            case GraphOpcode.UndirectedShortestPaths:
                return rows;
            default:
                return 0L;
        }
    }

    private static long AlgebraicConnectivityUnits(long rows)
    {
        if (rows <= 0L)
            return 0L;
        long reduced = rows - 1L;
        return reduced == 0L ? 0L : rows * rows * 2L + rows * 2L;
    }

    private static long HodgePotentialUnits(long rows)
    {
        if (rows <= 0L)
            return 0L;
        long reduced = rows - 1L;
        return 2L * reduced * reduced + 2L * reduced;
    }

    // Matrix
    private static long MatrixUnits(int opcode, long firstCount, long rows, long columns, long largestSubsetSize)
    {
        switch ((MatrixOpcode)opcode)
        {
            // 26 matrix.determinant@1
            // 30 matrix.is-positive-definite@1
            // 38 matrix.rank@1
            case MatrixOpcode.Determinant:
            case MatrixOpcode.IsPositiveDefinite:
            case MatrixOpcode.Rank:
                return firstCount;
            // 29 matrix.inverse@1
            // 33 matrix.largest-symmetric-eigenvalue@1
            // 40 matrix.smallest-symmetric-eigenvalue@1
            // 41 matrix.solve@1
            // 43 matrix.symmetric-eigenvalues@1
            case MatrixOpcode.Inverse:
            case MatrixOpcode.LargestSymmetricEigenvalue:
            case MatrixOpcode.SmallestSymmetricEigenvalue:
            case MatrixOpcode.Solve:
            case MatrixOpcode.SymmetricEigenvalues:
                return firstCount + rows * 2L;
            // 28 matrix.integer-power@1
            // 32 matrix.is-totally-nonnegative@1
            case MatrixOpcode.IntegerPower:
            case MatrixOpcode.IsTotallyNonnegative:
                return firstCount * 2L;
            // 37 matrix.principal-minors@1
            case MatrixOpcode.PrincipalMinors:
                return rows > largestSubsetSize ? 0L : firstCount * 2L;
            // 27 matrix.exponential@1
            // 34 matrix.maximal-minors@1
            case MatrixOpcode.Exponential:
            case MatrixOpcode.MaximalMinors:
                return firstCount * 3L;
            // 35 matrix.perron-value@1
            // 36 matrix.perron-vector@1
            case MatrixOpcode.PerronValue:
            case MatrixOpcode.PerronVector:
                return rows * 3L;
            // 39 matrix.schur-complement@1
            case MatrixOpcode.SchurComplement:
                return firstCount * 10L;
            // 42 matrix.spectral-norm@1
            case MatrixOpcode.SpectralNorm:
                return columns * columns * 2L + columns * 2L;
            default:
                return 0L;
        }
    }

    // Probability
    private static long ProbabilityUnits(int opcode, long firstCount, long rows, long columns)
    {
        switch ((ProbabilityOpcode)opcode)
        {
            // 6 information.conditional-mutual-information@1
            case ProbabilityOpcode.ConditionalMutualInformation:
                return firstCount * 3L;
            // 10 information.jensen-shannon@1
            case ProbabilityOpcode.JensenShannon:
                return firstCount;
            // 12 information.mutual-information@1
            case ProbabilityOpcode.MutualInformation:
                return rows + columns;
            // 20 polynomial.elementary-symmetric@1
            case ProbabilityOpcode.ElementarySymmetric:
                return firstCount + 1L;
            default:
                return 0L;
        }
    }

    // SequencePath
    private static long SequencePathUnits(int opcode, long firstCount, long secondCount, long columns)
    {
        switch ((SequencePathOpcode)opcode)
        {
            // 3 sequence.rolling-maximum@1
            // 6 sequence.rolling-minimum@1
            // 11 transform.haar@1
            case SequencePathOpcode.RollingMaximum:
            case SequencePathOpcode.RollingMinimum:
            case SequencePathOpcode.Haar:
                return firstCount;
            // 14 path.dynamic-time-warping@1
            case SequencePathOpcode.DynamicTimeWarping:
                return 2L * (secondCount + 1L);
            // 27 path.signature-level-three@1
            case SequencePathOpcode.SignatureLevelThree:
                return columns * columns + columns * 2L;
            // 28 path.signature-level-two@1
            case SequencePathOpcode.SignatureLevelTwo:
                return columns * 2L;
            // 45 sequence.exponential-moving-average-masked@1
            // 46 sequence.exponential-moving-average-masked-valid@1
            case SequencePathOpcode.ExponentialMovingAverageMasked:
            case SequencePathOpcode.ExponentialMovingAverageMaskedValid:
                return firstCount + 1L;
            default:
                return 0L;
        }
    }

    // Statistics
    private static long StatisticsUnits(int opcode, long firstCount, long columns)
    {
        switch ((StatisticsOpcode)opcode)
        {
            // 2 statistics.covariance-matrix@1
            case StatisticsOpcode.CovarianceMatrix:
                return columns;
            // The 8 four-byte values per row of MathBlockColumnDistance.Correlation (4 eight-byte units per row).
            // 3 statistics.distance-correlation@1
            case StatisticsOpcode.DistanceCorrelation:
                return firstCount * 4L;
            // A copy of the values and the merge sort's second array.
            // 5 statistics.interquartile-range@1
            // 10 statistics.median-absolute-deviation@1
            // 17 statistics.pseudomedian@2
            case StatisticsOpcode.InterquartileRange:
            case StatisticsOpcode.MedianAbsoluteDeviation:
            case StatisticsOpcode.Pseudomedian:
                return firstCount * 2L;
            // 6 statistics.kendall-tau-b@1
            case StatisticsOpcode.KendallTauB:
                return firstCount;
            // Two rank vectors and the two index arrays of their sort, in units that hold a Double rank.
            // 23 statistics.spearman-correlation@1
            case StatisticsOpcode.SpearmanCorrelation:
                return firstCount * 3L;
            // The pair slopes and the merge sort's second array.
            // 24 statistics.theil-sen-slope@1
            case StatisticsOpcode.TheilSenSlope:
                return firstCount * (firstCount - 1L);
            default:
                return 0L;
        }
    }

    // Transport
    private static long TransportUnits(int opcode, long firstCount, long secondCount, long thirdCount, long rows, long columns)
    {
        switch ((TransportOpcode)opcode)
        {
            // Both sorted columns, each with the other array of its merge.
            // 2 transport.energy-distance@1
            case TransportOpcode.EnergyDistance:
                return firstCount + secondCount;
            // Hungarian algorithm scratch: MathBlockAssignment.ScratchUnitsPerRow (3) units per (rows + 1).
            // 3 transport.minimum-assignment@2
            case TransportOpcode.MinimumAssignment:
                return 3L * (rows + 1L);
            // 6 transport.sinkhorn-coupling@1
            case TransportOpcode.SinkhornCoupling:
                return firstCount + rows + columns;
            // 7 transport.uniform-wasserstein@1
            case TransportOpcode.UniformWasserstein:
                return firstCount * 3L;
            // 8 transport.weighted-wasserstein-1@1
            case TransportOpcode.WeightedWasserstein1:
                return firstCount + thirdCount;
            default:
                return 0L;
        }
    }

    // Vector
    private static long VectorUnits(int opcode, long firstCount)
    {
        switch ((VectorOpcode)opcode)
        {
            // 14 vector.geometric-mean@1
            case VectorOpcode.GeometricMean:
                return firstCount;
            // 24 vector.median@1
            // 35 vector.quantile@1
            // 43 vector.sort@1
            case VectorOpcode.Median:
            case VectorOpcode.Quantile:
            case VectorOpcode.Sort:
                return firstCount * 2L;
            default:
                return 0L;
        }
    }
}
