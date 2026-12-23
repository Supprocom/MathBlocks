namespace Supprocom.MathBlocks;

internal static partial class MathBlockSpanKernels
{
    [ThreadStatic]
    private static bool[]? seriesBoolScratch;

    [ThreadStatic]
    private static float[]? seriesFloatScratchA;

    [ThreadStatic]
    private static float[]? seriesFloatScratchB;

    [ThreadStatic]
    private static float[]? seriesFloatScratchC;

    [ThreadStatic]
    private static int[]? seriesIntScratchA;

    [ThreadStatic]
    private static int[]? seriesIntScratchB;

    [ThreadStatic]
    private static sbyte[]? seriesSbyteScratch;

    private static Span<bool> BoolScratch(int length)
    {
        if (seriesBoolScratch is null || seriesBoolScratch.Length < length)
            seriesBoolScratch = new bool[length];
        return seriesBoolScratch.AsSpan(0, length);
    }

    private static Span<float> FloatScratchA(int length)
    {
        if (seriesFloatScratchA is null || seriesFloatScratchA.Length < length)
            seriesFloatScratchA = new float[length];
        return seriesFloatScratchA.AsSpan(0, length);
    }

    private static Span<float> FloatScratchB(int length)
    {
        if (seriesFloatScratchB is null || seriesFloatScratchB.Length < length)
            seriesFloatScratchB = new float[length];
        return seriesFloatScratchB.AsSpan(0, length);
    }

    private static Span<float> FloatScratchC(int length)
    {
        if (seriesFloatScratchC is null || seriesFloatScratchC.Length < length)
            seriesFloatScratchC = new float[length];
        return seriesFloatScratchC.AsSpan(0, length);
    }

    private static Span<int> IntScratchA(int length)
    {
        if (seriesIntScratchA is null || seriesIntScratchA.Length < length)
            seriesIntScratchA = new int[length];
        return seriesIntScratchA.AsSpan(0, length);
    }

    private static Span<int> IntScratchB(int length)
    {
        if (seriesIntScratchB is null || seriesIntScratchB.Length < length)
            seriesIntScratchB = new int[length];
        return seriesIntScratchB.AsSpan(0, length);
    }

    private static Span<sbyte> SbyteScratch(int length)
    {
        if (seriesSbyteScratch is null || seriesSbyteScratch.Length < length)
            seriesSbyteScratch = new sbyte[length];
        return seriesSbyteScratch.AsSpan(0, length);
    }

    // The kind tags that pick a variant of one evaluator.
    private const int SumOverOffsetsKind = 1, RealPartKind = 1;

    // UGG override: UGG7001
    // Why: the radix-2 transforms combine two halves at every level.
    private const int MergeFactor = 2;

    private static SpanEvaluator? CreateSeries(string identity) => identity switch
    {
        "boolean-vector.true-indices@1" => BooleanTrueIndices(),
        "vector.append@1" => VectorAppend(prepend: false),
        "vector.prepend@1" => VectorAppend(prepend: true),
        "vector.concatenate@1" => VectorConcatenate(),
        "vector.cumulative-product@1" => VectorCumulativeProduct(),
        "vector.cumulative-sum@1" => VectorCumulativeSum(),
        "vector.gather@1" => VectorGather(),
        "vector.linspace@1" => VectorLinspace(),
        "vector.normalize-l1@1" => VectorNormalizeL1(),
        "vector.normalize-l2@1" => VectorNormalizeL2(),
        "vector.pair@1" => VectorPair(),
        "vector.rank@1" => VectorRank(),
        "vector.reverse@1" => VectorReverse(),
        "vector.slice@1" => VectorSlice(),
        "vector.sort@1" => VectorSort(),
        "vector.unique@1" => VectorUnique(),
        "sequence.convolution@1" => SequenceConvolution(),
        "sequence.difference@1" => SequenceDifference(),
        "sequence.exponential-moving-average@1" => SequenceExponentialMovingAverage(),
        "sequence.first-true-offset@1" => SequenceOffset(kind: 0, validity: false),
        "sequence.first-true-offset-valid@1" => SequenceOffset(kind: 0, validity: true),
        "sequence.sum-over-offsets@1" => SequenceOffset(kind: 1, validity: false),
        "sequence.sum-over-offsets-valid@1" => SequenceOffset(kind: 1, validity: true),
        "sequence.maximum-over-offsets@1" => SequenceOffset(kind: 2, validity: false),
        "sequence.maximum-over-offsets-valid@1" => SequenceOffset(kind: 2, validity: true),
        "sequence.lag@1" => SequenceShift(lead: false, validity: false),
        "sequence.lag-valid@1" => SequenceShift(lead: false, validity: true),
        "sequence.lead@1" => SequenceShift(lead: true, validity: false),
        "sequence.lead-valid@1" => SequenceShift(lead: true, validity: true),
        "sequence.prefix-difference-over-offsets@1" => SequencePrefixDifference(validity: false),
        "sequence.prefix-difference-over-offsets-valid@1" => SequencePrefixDifference(validity: true),
        "sequence.rolling-maximum@1" => SequenceRollingExtreme(minimum: false),
        "sequence.rolling-minimum@1" => SequenceRollingExtreme(minimum: true),
        "sequence.rolling-sum@1" => SequenceRollingSum(mean: false),
        "sequence.rolling-mean@1" => SequenceRollingSum(mean: true),
        "sequence.rolling-median@1" => SequenceRollingQuantile(median: true),
        "sequence.rolling-quantile@1" => SequenceRollingQuantile(median: false),
        "sequence.rolling-standard-deviation@1" => SequenceRollingDeviation(variance: false),
        "sequence.rolling-variance@1" => SequenceRollingDeviation(variance: true),
        "matrix.column@1" => MatrixSliceIndex(row: false),
        "matrix.row@1" => MatrixSliceIndex(row: true),
        "matrix.column-sums@1" => MatrixSums(rows: false),
        "matrix.row-sums@1" => MatrixSums(rows: true),
        "matrix.diagonal@1" => MatrixDiagonal(),
        "matrix.flatten@1" => MatrixFlatten(),
        "matrix.maximal-minors@1" => MatrixMaximalMinors(),
        "matrix.multiply-vector@1" => MatrixMultiplyVector(),
        "matrix.perron-vector@1" => MatrixPerronVector(),
        "matrix.principal-minors@1" => MatrixPrincipalMinors(),
        "matrix.solve@1" => MatrixSolve(),
        "matrix.symmetric-eigenvalues@1" => MatrixSymmetricEigenvalues(),
        "graph.degree@1" => GraphDegree(weighted: false),
        "graph.weighted-degree@1" => GraphDegree(weighted: true),
        "graph.hodge-potential@1" => GraphHodgePotential(),
        "graph.page-rank@1" => GraphPageRank(),
        "graph.undirected-shortest-paths@1" => GraphUndirectedShortestPaths(),
        "path.cumulative-deviation@1" => PathCumulativeDeviation(),
        "path.hysteresis@1" => PathHysteresis(),
        "path.reflected-cumulative-sum@1" => PathReflectedCumulativeSum(),
        "path.signature-level-one@1" => PathSignatureLevelOne(),
        "path.signature-level-three@1" => PathSignatureLevelThree(),
        "capacity.mobius-transform@1" => CapacityMobiusTransform(),
        "combinatorics.nonempty-subset-sums@1" => CombinatoricsNonemptySubsetSums(),
        "complex-vector.imaginary@1" => ComplexVectorProjection(kind: 0),
        "complex-vector.real@1" => ComplexVectorProjection(kind: 1),
        "complex-vector.magnitude@1" => ComplexVectorProjection(kind: 2),
        "cooperative.shapley-values@1" => CooperativeShapleyValues(),
        "extension.mcshane@1" => ExtensionLipschitz(mcshane: true),
        "extension.whitney@1" => ExtensionLipschitz(mcshane: false),
        "geometry.barycentric-coordinates@1" => GeometryBarycentricCoordinates(),
        "inequality.lorenz-curve@1" => InequalityLorenzCurve(),
        "markov.stationary-distribution@1" => MarkovStationaryDistribution(),
        "order.isotonic-regression@1" => OrderIsotonicRegression(),
        "polynomial.derivative@1" => PolynomialDerivative(),
        "probability.normalize@1" => ProbabilityNormalize(),
        "probability.softmax@1" => ProbabilitySoftmax(),
        "shape.greatest-convex-minorant@1" => ShapeEnvelopeEvaluator(concave: false),
        "shape.least-concave-majorant@1" => ShapeEnvelopeEvaluator(concave: true),
        "statistics.histogram@1" => StatisticsHistogram(),
        "survival.discrete-hazard@1" => SurvivalDiscreteHazard(),
        "survival.product-limit@1" => SurvivalProductLimit(),
        "topology.zero-dimensional-persistence@1" => TopologyZeroDimensionalPersistence(),
        "transform.haar@1" => TransformHaar(),
        "transform.walsh-hadamard@1" => TransformWalshHadamard(),
        "transport.minimum-assignment@1" => TransportMinimumAssignment(),
        _ => null
    };

    private static bool TryNonnegativeInt(float value, out int result)
    {
        if (value is >= 0f and <= int.MaxValue && value == Math.Truncate(value))
        {
            result = (int)value;
            return true;
        }

        result = 0;
        return false;
    }

    private static bool TryInt(float value, out int result)
    {
        if (value is >= int.MinValue and <= int.MaxValue && value == Math.Truncate(value))
        {
            result = (int)value;
            return true;
        }

        result = 0;
        return false;
    }

    private static bool IsPowerOfTwoLength(int value) => value > 0 && (value & (value - 1)) == 0;

    private static SpanEvaluator BooleanTrueIndices() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var flags = inputs[0].AsBooleanVector().Span;
            var rows = 0;
            for (var index = 0; index < flags.Length; index++)
            {
                if (flags[index])
                    rows++;
            }

            RequireLength(output, rows);
            var cursor = 0;
            for (var index = 0; index < flags.Length; index++)
            {
                if (flags[index])
                    output[cursor++] = index;
            }

            return Result(true, rows, context);
        };

    private static SpanEvaluator VectorAppend(bool prepend) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var scalar = inputs[1].AsScalar();
            var rows = checked(values.Length + 1);
            RequireLength(output, rows);
            if (prepend)
            {
                output[0] = scalar;
                values.CopyTo(output[1..rows]);
            }
            else
            {
                values.CopyTo(output[..values.Length]);
                output[values.Length] = scalar;
            }

            return Result(true, rows, context);
        };

    private static SpanEvaluator VectorConcatenate() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var left = inputs[0].AsVector().Span;
            var right = inputs[1].AsVector().Span;
            var rows = checked(left.Length + right.Length);
            RequireLength(output, rows);
            left.CopyTo(output[..left.Length]);
            right.CopyTo(output.Slice(left.Length, right.Length));
            return Result(true, rows, context);
        };

    private static SpanEvaluator VectorCumulativeProduct() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            var product = 1f;
            for (var index = 0; index < rows; index++)
            {
                product *= values[index];
                output[index] = product;
            }

            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    private static SpanEvaluator VectorCumulativeSum() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            var sum = 0f;
            for (var index = 0; index < rows; index++)
            {
                sum += values[index];
                output[index] = sum;
            }

            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    private static SpanEvaluator VectorGather() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var indices = inputs[1].AsVector().Span;
            for (var index = 0; index < indices.Length; index++)
            {
                if (!TryNonnegativeInt(indices[index], out var target) || target >= values.Length)
                    return Invalid(context);
            }

            var rows = indices.Length;
            RequireLength(output, rows);
            for (var index = 0; index < rows; index++)
                output[index] = values[(int)indices[index]];
            return Result(true, rows, context);
        };

    private static SpanEvaluator VectorLinspace() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var count = VectorMathBlocks.RequirePositiveInteger(inputs[2].AsScalar());
            if (count > domainOptions.MaximumGeneratedVectorLength)
                return Invalid(context);
            RequireLength(output, count);
            var start = inputs[0].AsScalar();
            var end = inputs[1].AsScalar();
            if (count == MathBlockSampleSizes.Single)
            {
                output[0] = start;
                return Result(true, 1, context);
            }

            var step = (end - start) / (count - 1);
            for (var index = 0; index < count; index++)
                output[index] = index == count - 1 ? end : start + step * index;
            return Result(MathBlockSimd.AllFinite(output[..count]), count, context);
        };

    private static SpanEvaluator VectorNormalizeL1() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            var norm = MathBlockVectorMath.L1NormSpan(values);
            MathBlockSimd.Scale(values, 1f / norm, output[..rows]);
            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    private static SpanEvaluator VectorNormalizeL2() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            var norm = MathBlockVectorMath.L2NormSpan(values, MathBlockWindowScratch.Products(rows));
            MathBlockSimd.Scale(values, 1f / norm, output[..rows]);
            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    private static SpanEvaluator VectorPair() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            RequireLength(output, 2);
            output[0] = inputs[0].AsScalar();
            output[1] = inputs[1].AsScalar();
            return Result(true, 2, context);
        };

    private static SpanEvaluator VectorRank() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            MathBlockVectorMath.RankSpan(values, output[..rows]);
            return Result(true, rows, context);
        };

    private static SpanEvaluator VectorReverse() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            for (var index = 0; index < rows; index++)
                output[index] = values[rows - index - 1];
            return Result(true, rows, context);
        };

    private static SpanEvaluator VectorSlice() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var start = VectorMathBlocks.RequireNonnegativeInteger(inputs[1].AsScalar());
            var length = VectorMathBlocks.RequireNonnegativeInteger(inputs[2].AsScalar());
            var values = inputs[0].AsVector().Span;
            if (start > values.Length || length > values.Length - start)
                return Invalid(context);
            RequireLength(output, length);
            values.Slice(start, length).CopyTo(output[..length]);
            return Result(true, length, context);
        };

    private static SpanEvaluator VectorSort() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            var slice = output[..rows];
            values.CopyTo(slice);
            if (rows >= MathBlockSampleSizes.Pair)
                MathBlockCollectionPrimitives.SortFloatsAscending(slice, FloatScratchA(rows));
            return Result(true, rows, context);
        };

    private static SpanEvaluator VectorUnique() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var scratch = FloatScratchA(values.Length);
            var count = 0;
            for (var index = 0; index < values.Length; index++)
            {
                var found = false;
                for (var prior = 0; prior < count; prior++)
                {
                    if (scratch[prior] != values[index])
                        continue;
                    found = true;
                    break;
                }

                if (!found)
                    scratch[count++] = values[index];
            }

            RequireLength(output, count);
            scratch[..count].CopyTo(output[..count]);
            return Result(true, count, context);
        };

    private static SpanEvaluator SequenceConvolution() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var left = inputs[0].AsVector().Span;
            var right = inputs[1].AsVector().Span;
            if (left.Length == 0 || right.Length == 0)
                return Invalid(context);
            var rows = checked(left.Length + right.Length - 1);
            RequireLength(output, rows);
            var slice = output[..rows];
            slice.Clear();
            for (var leftIndex = 0; leftIndex < left.Length; leftIndex++)
            {
                var leftValue = left[leftIndex];
                for (var rightIndex = 0; rightIndex < right.Length; rightIndex++)
                    slice[leftIndex + rightIndex] += leftValue * right[rightIndex];
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator SequenceDifference() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var lag = VectorMathBlocks.RequirePositiveInteger(inputs[1].AsScalar());
            var values = inputs[0].AsVector().Span;
            if (lag >= values.Length)
                return Invalid(context);
            var rows = values.Length - lag;
            RequireLength(output, rows);
            var slice = output[..rows];
            MathBlockSimd.Subtract(values[lag..], values[..rows], slice);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator SequenceExponentialMovingAverage() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var alpha = inputs[1].AsScalar();
            var values = inputs[0].AsVector().Span;
            if (values.Length == 0 || alpha is <= 0f or > MathBlockPrimitives.WholeShare)
                return Invalid(context);
            var rows = values.Length;
            RequireLength(output, rows);
            output[0] = values[0];
            var complement = 1f - alpha;
            for (var index = 1; index < rows; index++)
                output[index] = alpha * values[index] + complement * output[index - 1];
            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    private static SpanEvaluator SequenceOffset(int kind, bool validity) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var x = inputs[0].AsVector().Span;
            var flags = inputs[1].AsBooleanVector().Span;
            var counts = inputs[2].AsVector().Span;
            if (flags.Length != x.Length || counts.Length != x.Length || !MathBlockVectorMath.CountsAreValid(counts))
                return Invalid(context);
            if (!MathBlockVectorMath.TryReadOffset(inputs[3].AsScalar(), out var start) ||
                !MathBlockVectorMath.TryReadOffset(inputs[4].AsScalar(), out var end) ||
                start > end)
            {
                return Invalid(context);
            }

            var rows = x.Length;
            RequireLength(output, rows);
            var rowValid = BoolScratch(rows);
            if (validity)
            {
                if (kind == 0)
                    MathBlockVectorMath.FirstTrueOffsetValidity(x, flags, counts, start, end, rowValid);
                else if (kind == SumOverOffsetsKind)
                    MathBlockVectorMath.SumOverOffsetsValidity(x, flags, counts, start, end, rowValid);
                else
                    MathBlockVectorMath.MaximumOverOffsetsValidity(x, flags, counts, start, end, rowValid);
                for (var row = 0; row < rows; row++)
                    output[row] = rowValid[row] ? 1f : 0f;
                return Result(true, rows, context);
            }

            var fill = inputs[inputs.Length - 1].AsScalar();
            var slice = output[..rows];
            if (kind == 0)
                MathBlockVectorMath.FirstTrueOffsetValues(x, flags, counts, start, end, inputs[5].AsScalar(), fill, slice, rowValid);
            else if (kind == SumOverOffsetsKind)
                MathBlockVectorMath.SumOverOffsetsValues(x, flags, counts, start, end, fill, slice, rowValid);
            else
                MathBlockVectorMath.MaximumOverOffsetsValues(x, flags, counts, start, end, fill, slice, rowValid);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator SequenceShift(bool lead, bool validity) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var x = inputs[0].AsVector().Span;
            var flags = inputs[1].AsBooleanVector().Span;
            var counts = inputs[2].AsVector().Span;
            var offset = inputs[3].AsScalar();
            var count = x.Length;
            if (flags.Length != count || counts.Length != count)
                return Invalid(context);
            if (!(offset >= MathBlockSampleSizes.Single) || offset != Math.Truncate(offset))
                return Invalid(context);
            if (!MathBlockVectorMath.CountsAreValid(counts))
                return Invalid(context);
            RequireLength(output, count);
            var distance = (int)Math.Min(offset, count);
            if (validity)
            {
                if (lead)
                {
                    for (var row = 0; row < count; row++)
                    {
                        var found = row < count - distance && counts[row + distance] >= distance && flags[row + distance];
                        output[row] = found ? 1f : 0f;
                    }
                }
                else
                {
                    for (var row = 0; row < count; row++)
                    {
                        var found = row >= distance && counts[row] >= distance && flags[row - distance];
                        output[row] = found ? 1f : 0f;
                    }
                }

                return Result(true, count, context);
            }

            var fill = inputs[4].AsScalar();
            if (lead)
            {
                for (var row = 0; row < count; row++)
                {
                    var found = row < count - distance && counts[row + distance] >= distance && flags[row + distance];
                    output[row] = found ? x[row + distance] : fill;
                }
            }
            else
            {
                for (var row = 0; row < count; row++)
                {
                    var found = row >= distance && counts[row] >= distance && flags[row - distance];
                    output[row] = found ? x[row - distance] : fill;
                }
            }

            return Result(true, count, context);
        };

    private static SpanEvaluator SequencePrefixDifference(bool validity) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var available = inputs[1].AsBooleanVector().Span;
            var counts = inputs[2].AsVector().Span;
            var start = inputs[3].AsScalar();
            var end = inputs[4].AsScalar();
            var count = values.Length;
            if (available.Length != count || counts.Length != count)
                return Invalid(context);
            if (!float.IsFinite(start) || !float.IsFinite(end) || start != Math.Floor(start) || end != Math.Floor(end) || start > end)
                return Invalid(context);
            if (!MathBlockVectorMath.CountsAreValid(counts))
                return Invalid(context);
            RequireLength(output, count);
            if (count == 0)
                return Result(true, 0, context);
            var slice = output[..count];
            if (validity)
            {
                var flags = BoolScratch(count);
                MathBlockVectorMath.PrefixDifferenceRowsInto(values, available, counts, start, end, 0f, Span<float>.Empty, flags);
                for (var row = 0; row < count; row++)
                    slice[row] = flags[row] ? 1f : 0f;
                return Result(true, count, context);
            }

            MathBlockVectorMath.PrefixDifferenceRowsInto(values, available, counts, start, end, inputs[5].AsScalar(), slice, Span<bool>.Empty);
            return Result(MathBlockSimd.AllFinite(slice), count, context);
        };

    private static SpanEvaluator SequenceRollingExtreme(bool minimum) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var width = VectorMathBlocks.RequirePositiveInteger(inputs[1].AsScalar());
            var values = inputs[0].AsVector().Span;
            if (width > values.Length)
                return Invalid(context);
            var rows = values.Length - width + 1;
            RequireLength(output, rows);
            var deque = IntScratchA(values.Length);
            var head = 0;
            var tail = 0;
            for (var index = 0; index < values.Length; index++)
            {
                while (head < tail && deque[head] <= index - width)
                    head++;
                while (head < tail && (minimum ? values[deque[tail - 1]] >= values[index] : values[deque[tail - 1]] <= values[index]))
                    tail--;
                deque[tail++] = index;
                if (index >= width - 1)
                    output[index - width + 1] = values[deque[head]];
            }

            return Result(true, rows, context);
        };

    private static SpanEvaluator SequenceRollingSum(bool mean) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var width = VectorMathBlocks.RequirePositiveInteger(inputs[1].AsScalar());
            var values = inputs[0].AsVector().Span;
            if (width > values.Length)
                return Invalid(context);
            var rows = values.Length - width + 1;
            RequireLength(output, rows);
            var slice = output[..rows];
            var sum = 0f;
            for (var index = 0; index < width; index++)
                sum += values[index];
            slice[0] = sum;
            for (var index = width; index < values.Length; index++)
            {
                sum += values[index] - values[index - width];
                slice[index - width + 1] = sum;
            }

            if (mean)
                MathBlockSimd.Scale(slice, 1f / width, slice);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator SequenceRollingDeviation(bool variance) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var width = VectorMathBlocks.RequirePositiveInteger(inputs[1].AsScalar());
            var values = inputs[0].AsVector().Span;
            if (width > values.Length)
                return Invalid(context);
            var rows = values.Length - width + 1;
            RequireLength(output, rows);
            var slice = output[..rows];
            for (var start = 0; start < rows; start++)
            {
                var largest = 0f;
                for (var index = 0; index < width; index++)
                    largest = MathBlockSquareScale.Larger(largest, values[start + index]);
                var scale = MathBlockSquareScale.Of(largest);
                var mean = 0f;
                for (var index = 0; index < width; index++)
                    mean += values[start + index] * scale;
                mean /= width;
                var sumSquares = 0f;
                for (var index = 0; index < width; index++)
                {
                    var difference = values[start + index] * scale - mean;
                    sumSquares += difference * difference;
                }

                var deviation = Math.Sqrt(sumSquares / width) / scale;
                slice[start] = variance ? deviation * deviation : deviation;
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator SequenceRollingQuantile(bool median) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var width = VectorMathBlocks.RequirePositiveInteger(inputs[1].AsScalar());
            var probability = median ? 0.5f : inputs[2].AsScalar();
            var values = inputs[0].AsVector().Span;
            if (width > values.Length || !(probability is >= 0f and <= 1f))
                return Invalid(context);
            var rows = values.Length - width + 1;
            RequireLength(output, rows);
            var slice = output[..rows];
            RollingQuantileInto(values, width, probability, slice);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static void RollingQuantileInto(ReadOnlySpan<float> values, int width, float probability, Span<float> output)
    {
        if (width == MathBlockSampleSizes.Single)
        {
            values[..output.Length].CopyTo(output);
            return;
        }

        if (probability is 0f or 1f)
        {
            var deque = IntScratchA(values.Length);
            var head = 0;
            var tail = 0;
            var minimum = probability == 0f;
            for (var index = 0; index < values.Length; index++)
            {
                while (head < tail && deque[head] <= index - width)
                    head++;
                while (head < tail && (minimum ? values[deque[tail - 1]] > values[index] : values[deque[tail - 1]] < values[index]))
                    tail--;
                deque[tail++] = index;
                if (index >= width - 1)
                    output[index - width + 1] = values[deque[head]];
            }

            return;
        }

        var position = probability * (width - 1);
        var lowerIndex = (int)Math.Floor(position);
        var upperIndex = (int)Math.Ceiling(position);
        var weight = position - lowerIndex;
        var lowerHeap = MathBlockWindowScratch.HeapLower(width).AsSpan(0, width);
        var upperHeap = MathBlockWindowScratch.HeapUpper(width).AsSpan(0, width);
        var positions = IntScratchA(values.Length);
        var kinds = SbyteScratch(values.Length);
        positions.Fill(-1);
        kinds.Fill(-1);
        var heaps = new SpanRollingHeaps(values, lowerIndex + 1, lowerHeap, upperHeap, positions, kinds);
        for (var index = 0; index < width; index++)
        {
            heaps.Insert(index);
            heaps.Rebalance(Math.Min(lowerIndex + 1, index + 1));
        }

        for (var start = 0; start < output.Length; start++)
        {
            var lower = heaps.LowerValue;
            var upper = lowerIndex == upperIndex ? lower : heaps.UpperValue;
            output[start] = lower * (1f - weight) + upper * weight;
            if (start + 1 != output.Length)
                heaps.Slide(start, start + width);
        }
    }

    private ref struct SpanRollingHeaps(
        ReadOnlySpan<float> values,
        int targetLowerCount,
        Span<int> lower,
        Span<int> upper,
        Span<int> positions,
        Span<sbyte> kinds)
    {
        private readonly ReadOnlySpan<float> values = values;
        private readonly int targetLowerCount = targetLowerCount;
        private readonly Span<int> lower = lower;
        private readonly Span<int> upper = upper;
        private readonly Span<int> positions = positions;
        private readonly Span<sbyte> kinds = kinds;
        private int lowerCount;
        private int upperCount;

        public readonly float LowerValue => values[lower[0]];
        public readonly float UpperValue => values[upper[0]];

        public void Slide(int outgoing, int incoming)
        {
            if (kinds[outgoing] == 0)
                Remove(lower, ref lowerCount, outgoing, maximum: true);
            else
                Remove(upper, ref upperCount, outgoing, maximum: false);
            Insert(incoming);
            Rebalance(targetLowerCount);
        }

        public void Insert(int item)
        {
            if (lowerCount == 0 && upperCount == 0)
                InsertInto(lower, ref lowerCount, item, 0, maximum: true);
            else if (lowerCount == 0)
                InsertInto(upper, ref upperCount, item, 1, maximum: false);
            else if (Compare(item, lower[0]) <= 0)
                InsertInto(lower, ref lowerCount, item, 0, maximum: true);
            else
                InsertInto(upper, ref upperCount, item, 1, maximum: false);
        }

        public void Rebalance(int requiredLowerCount)
        {
            while (lowerCount > requiredLowerCount)
            {
                var item = lower[0];
                Remove(lower, ref lowerCount, item, maximum: true);
                InsertInto(upper, ref upperCount, item, 1, maximum: false);
            }

            while (lowerCount < requiredLowerCount)
            {
                var item = upper[0];
                Remove(upper, ref upperCount, item, maximum: false);
                InsertInto(lower, ref lowerCount, item, 0, maximum: true);
            }
        }

        private void InsertInto(Span<int> heap, ref int count, int item, sbyte kind, bool maximum)
        {
            var pos = count++;
            heap[pos] = item;
            positions[item] = pos;
            kinds[item] = kind;
            SiftUp(heap, pos, maximum);
        }

        private void Remove(Span<int> heap, ref int count, int item, bool maximum)
        {
            var pos = positions[item];
            var replacement = heap[--count];
            positions[item] = -1;
            kinds[item] = -1;
            if (pos >= count)
                return;
            heap[pos] = replacement;
            positions[replacement] = pos;
            if (pos > 0 && Precedes(heap[pos], heap[(pos - 1) >> 1], maximum))
                SiftUp(heap, pos, maximum);
            else
                SiftDown(heap, count, pos, maximum);
        }

        private readonly void SiftUp(Span<int> heap, int pos, bool maximum)
        {
            while (pos > 0)
            {
                var parent = (pos - 1) >> 1;
                if (!Precedes(heap[pos], heap[parent], maximum))
                    return;
                Swap(heap, pos, parent);
                pos = parent;
            }
        }

        private readonly void SiftDown(Span<int> heap, int count, int pos, bool maximum)
        {
            while (true)
            {
                var left = pos * 2 + 1;
                if (left >= count)
                    return;
                var right = left + 1;
                var selected = right < count && Precedes(heap[right], heap[left], maximum) ? right : left;
                if (!Precedes(heap[selected], heap[pos], maximum))
                    return;
                Swap(heap, pos, selected);
                pos = selected;
            }
        }

        private readonly bool Precedes(int left, int right, bool maximum)
        {
            var comparison = Compare(left, right);
            return maximum ? comparison > 0 : comparison < 0;
        }

        private readonly int Compare(int left, int right)
        {
            var comparison = MathBlockCollectionPrimitives.CompareDoubleAscending(values[left], values[right]);
            return comparison != 0 ? comparison : left.CompareTo(right);
        }

        private readonly void Swap(Span<int> heap, int left, int right)
        {
            (heap[left], heap[right]) = (heap[right], heap[left]);
            positions[heap[left]] = left;
            positions[heap[right]] = right;
        }
    }

    private static SpanEvaluator MatrixSliceIndex(bool row) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var matrix = inputs[0].AsMatrix();
            var limit = row ? matrix.Rows : matrix.Columns;
            if (!TryNonnegativeInt(inputs[1].AsScalar(), out var index) || index >= limit)
                return Invalid(context);
            var rows = row ? matrix.Columns : matrix.Rows;
            RequireLength(output, rows);
            if (row)
            {
                for (var column = 0; column < rows; column++)
                    output[column] = matrix[index, column];
            }
            else
            {
                for (var r = 0; r < rows; r++)
                    output[r] = matrix[r, index];
            }

            return Result(true, rows, context);
        };

    private static SpanEvaluator MatrixSums(bool rows) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var matrix = inputs[0].AsMatrix();
            var count = rows ? matrix.Rows : matrix.Columns;
            RequireLength(output, count);
            var slice = output[..count];
            slice.Clear();
            if (rows)
            {
                for (var r = 0; r < matrix.Rows; r++)
                {
                    var sum = 0f;
                    for (var c = 0; c < matrix.Columns; c++)
                        sum += matrix[r, c];
                    slice[r] = sum;
                }
            }
            else
            {
                for (var r = 0; r < matrix.Rows; r++)
                {
                    for (var c = 0; c < matrix.Columns; c++)
                        slice[c] += matrix[r, c];
                }
            }

            return Result(MathBlockSimd.AllFinite(slice), count, context);
        };

    private static SpanEvaluator MatrixDiagonal() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var matrix = inputs[0].AsMatrix();
            var rows = Math.Min(matrix.Rows, matrix.Columns);
            RequireLength(output, rows);
            for (var index = 0; index < rows; index++)
                output[index] = matrix[index, index];
            return Result(true, rows, context);
        };

    private static SpanEvaluator MatrixFlatten() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var span = inputs[0].AsMatrix().Span;
            var rows = span.Length;
            RequireLength(output, rows);
            span.CopyTo(output[..rows]);
            return Result(true, rows, context);
        };

    private static SpanEvaluator MatrixMultiplyVector() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var matrix = inputs[0].AsMatrix();
            var vector = inputs[1].AsVector().Span;
            if (vector.Length != matrix.Columns)
                return Invalid(context);
            var rows = matrix.Rows;
            RequireLength(output, rows);
            var slice = output[..rows];
            for (var r = 0; r < rows; r++)
            {
                var sum = 0f;
                for (var c = 0; c < matrix.Columns; c++)
                    sum += matrix[r, c] * vector[c];
                slice[r] = sum;
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator MatrixSolve() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var matrix = inputs[0].AsMatrix();
            var right = inputs[1].AsVector().Span;
            var size = matrix.Rows;
            if (!MathBlockGuard.IsSquare(matrix) || right.Length != size)
                return Invalid(context);
            var augmented = FloatScratchA(size * (size + 1));
            var solution = FloatScratchB(size);
            if (!TrySolveInto(matrix, right, augmented, solution))
                return Invalid(context);
            RequireLength(output, size);
            solution.CopyTo(output[..size]);
            return Result(true, size, context);
        };

    private static bool TrySolveInto(MathBlockMatrix matrix, ReadOnlySpan<float> right, Span<float> augmented, Span<float> solution)
    {
        var size = matrix.Rows;
        var stride = size + 1;
        for (var row = 0; row < size; row++)
        {
            for (var column = 0; column < size; column++)
                augmented[row * stride + column] = matrix[row, column];
            augmented[row * stride + size] = right[row];
        }

        for (var pivot = 0; pivot < size; pivot++)
        {
            var pivotRow = pivot;
            for (var row = pivot + 1; row < size; row++)
            {
                if (Math.Abs(augmented[row * stride + pivot]) > Math.Abs(augmented[pivotRow * stride + pivot]))
                    pivotRow = row;
            }

            if (augmented[pivotRow * stride + pivot] == 0f)
                return false;
            if (pivotRow != pivot)
                SwapRows(augmented, stride, pivot, pivotRow);
            var diagonal = augmented[pivot * stride + pivot];
            for (var column = pivot; column <= size; column++)
                augmented[pivot * stride + column] /= diagonal;
            for (var row = 0; row < size; row++)
            {
                if (row == pivot)
                    continue;
                var scale = augmented[row * stride + pivot];
                for (var column = pivot; column <= size; column++)
                    augmented[row * stride + column] -= scale * augmented[pivot * stride + column];
            }
        }

        for (var row = 0; row < size; row++)
        {
            var value = augmented[row * stride + size];
            if (!Math.IsFinite(value))
                return false;
            solution[row] = value;
        }

        return true;
    }

    private static void SwapRows(Span<float> values, int columns, int left, int right)
    {
        if (left == right)
            return;
        for (var column = 0; column < columns; column++)
        {
            (values[left * columns + column], values[right * columns + column]) =
                (values[right * columns + column], values[left * columns + column]);
        }
    }

    private static float DeterminantInPlace(Span<float> values, int size)
    {
        var determinant = 1f;
        for (var pivot = 0; pivot < size; pivot++)
        {
            var pivotRow = pivot;
            for (var row = pivot + 1; row < size; row++)
            {
                if (Math.Abs(values[row * size + pivot]) > Math.Abs(values[pivotRow * size + pivot]))
                    pivotRow = row;
            }

            if (values[pivotRow * size + pivot] == 0f)
                return 0f;
            if (pivotRow != pivot)
            {
                SwapRows(values, size, pivot, pivotRow);
                determinant = -determinant;
            }

            var diagonal = values[pivot * size + pivot];
            determinant *= diagonal;
            for (var row = pivot + 1; row < size; row++)
            {
                var scale = values[row * size + pivot] / diagonal;
                for (var column = pivot + 1; column < size; column++)
                    values[row * size + column] -= scale * values[pivot * size + column];
            }
        }

        return determinant;
    }

    private static SpanEvaluator MatrixSymmetricEigenvalues() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var matrix = inputs[0].AsMatrix();
            if (!MathBlockLinearAlgebra.IsSymmetric(matrix))
                return Invalid(context);
            var size = matrix.Rows;
            var values = FloatScratchA(size * size);
            matrix.Span.CopyTo(values);
            var budget = (long)domainOptions.JacobiRotationMultiplier * size * size;
            var converged = false;
            for (var iteration = 0L; ; iteration++)
            {
                var pivotRow = 0;
                var pivotColumn = 0;
                var largest = 0f;
                for (var row = 0; row < size; row++)
                {
                    for (var column = row + 1; column < size; column++)
                    {
                        var magnitude = Math.Abs(values[row * size + column]);
                        if (magnitude <= largest)
                            continue;
                        largest = magnitude;
                        pivotRow = row;
                        pivotColumn = column;
                    }
                }

                if (largest == 0f)
                {
                    converged = true;
                    break;
                }

                if (iteration >= budget)
                    break;
                var angle = 0.5f * MathBlockScalar.ArcTangent2(
                    2f * values[pivotRow * size + pivotColumn],
                    values[pivotColumn * size + pivotColumn] - values[pivotRow * size + pivotRow]);
                var cosine = MathBlockScalar.Cosine(angle);
                var sine = MathBlockScalar.Sine(angle);
                var aa = values[pivotRow * size + pivotRow];
                var bb = values[pivotColumn * size + pivotColumn];
                var ab = values[pivotRow * size + pivotColumn];
                values[pivotRow * size + pivotRow] = cosine * cosine * aa - 2f * sine * cosine * ab + sine * sine * bb;
                values[pivotColumn * size + pivotColumn] = sine * sine * aa + 2f * sine * cosine * ab + cosine * cosine * bb;
                values[pivotRow * size + pivotColumn] = 0f;
                values[pivotColumn * size + pivotRow] = 0f;
                for (var other = 0; other < size; other++)
                {
                    if (other == pivotRow || other == pivotColumn)
                        continue;
                    var first = values[other * size + pivotRow];
                    var second = values[other * size + pivotColumn];
                    values[other * size + pivotRow] = values[pivotRow * size + other] = cosine * first - sine * second;
                    values[other * size + pivotColumn] = values[pivotColumn * size + other] = sine * first + cosine * second;
                }
            }

            if (!converged)
            {
                context.RecordNonConvergence();
                if (domainOptions.JacobiNonConvergence == MathBlockNonConvergencePolicy.Invalid)
                    return Invalid(context);
            }

            var eigs = FloatScratchB(size);
            for (var index = 0; index < size; index++)
                eigs[index] = values[index * size + index];
            if (size >= MathBlockSampleSizes.Pair)
                MathBlockCollectionPrimitives.SortFloatsAscending(eigs, FloatScratchC(size));
            if (!MathBlockSimd.AllFinite(eigs))
                return Invalid(context);
            RequireLength(output, size);
            eigs.CopyTo(output[..size]);
            return Result(true, size, context);
        };

    private static SpanEvaluator MatrixPerronVector() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var matrix = inputs[0].AsMatrix();
            if (!MathBlockGuard.IsSquare(matrix) ||
                !IsNonnegativeMatrix(matrix) ||
                !TryInt(inputs[1].AsScalar(), out var iterations) ||
                iterations <= 0 ||
                iterations > domainOptions.MaximumIterationCount)
            {
                return Invalid(context);
            }

            var size = matrix.Rows;
            var vector = FloatScratchA(size);
            var next = FloatScratchB(size);
            vector.Fill(1f / size);
            for (var iteration = 0; iteration < iterations; iteration++)
            {
                for (var r = 0; r < size; r++)
                {
                    var sum = 0f;
                    for (var c = 0; c < matrix.Columns; c++)
                        sum += matrix[r, c] * vector[c];
                    next[r] = sum + vector[r];
                }

                var norm = MathBlockVectorMath.SumSpan(next);
                for (var index = 0; index < size; index++)
                    vector[index] = next[index] / norm;
            }

            if (!MathBlockSimd.AllFinite(vector))
                return Invalid(context);
            RequireLength(output, size);
            vector.CopyTo(output[..size]);
            return Result(true, size, context);
        };

    private static bool IsNonnegativeMatrix(MathBlockMatrix matrix)
    {
        foreach (ref readonly var item in matrix.Span)
        {
            if (item < 0f)
                return false;
        }

        return true;
    }

    private static SpanEvaluator MatrixPrincipalMinors() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var matrix = inputs[0].AsMatrix();
            if (!MathBlockGuard.IsSquare(matrix) || matrix.Rows > domainOptions.MaximumExplicitSubsetSize)
                return Invalid(context);
            var rows = (1 << matrix.Rows) - 1;
            RequireLength(output, rows);
            var submatrix = FloatScratchA(matrix.Rows * matrix.Rows);
            var indices = IntScratchA(matrix.Rows);
            var slice = output[..rows];
            for (var mask = 1; mask <= rows; mask++)
            {
                var subSize = 0;
                for (var index = 0; index < matrix.Rows; index++)
                {
                    if ((mask & (1 << index)) != 0)
                        indices[subSize++] = index;
                }

                for (var r = 0; r < subSize; r++)
                {
                    for (var c = 0; c < subSize; c++)
                        submatrix[r * subSize + c] = matrix[indices[r], indices[c]];
                }

                slice[mask - 1] = DeterminantInPlace(submatrix[..(subSize * subSize)], subSize);
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator MatrixMaximalMinors() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var matrix = inputs[0].AsMatrix();
            if (matrix.Rows > matrix.Columns || matrix.Columns > domainOptions.MaximumMaximalMinorColumns)
                return Invalid(context);
            var order = matrix.Rows;
            var cols = matrix.Columns;
            var count = BinomialCount(cols, order);
            RequireLength(output, count);
            var slice = output[..count];
            var comb = IntScratchA(order);
            for (var i = 0; i < order; i++)
                comb[i] = i;
            var submatrix = FloatScratchA(order * order);
            var cursor = 0;
            while (true)
            {
                for (var r = 0; r < order; r++)
                {
                    for (var c = 0; c < order; c++)
                        submatrix[r * order + c] = matrix[r, comb[c]];
                }

                slice[cursor++] = DeterminantInPlace(submatrix, order);
                var pos = order - 1;
                while (pos >= 0 && comb[pos] == cols - order + pos)
                    pos--;
                if (pos < 0)
                    break;
                comb[pos]++;
                for (var index = pos + 1; index < order; index++)
                    comb[index] = comb[index - 1] + 1;
            }

            return Result(MathBlockSimd.AllFinite(slice), count, context);
        };

    private static int BinomialCount(int n, int k)
    {
        if (k < 0 || k > n)
            return 0;
        if (k > n - k)
            k = n - k;
        var result = 1L;
        for (var i = 1; i <= k; i++)
            result = checked(result * (n - k + i) / i);
        return checked((int)result);
    }

    private static SpanEvaluator GraphDegree(bool weighted) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var graph = inputs[0].AsGraph();
            var rows = graph.VertexCount;
            RequireLength(output, rows);
            var slice = output[..rows];
            slice.Clear();
            if (weighted)
            {
                foreach (var edge in graph)
                {
                    slice[edge.From] += edge.Weight;
                    slice[edge.To] += edge.Weight;
                }
            }
            else
            {
                foreach (var edge in graph)
                {
                    slice[edge.From]++;
                    slice[edge.To]++;
                }
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator GraphHodgePotential() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var graph = inputs[0].AsGraph();
            if (!MathBlockGraphMath.TryHodgePotential(graph, out var potential))
                return Invalid(context);
            if (!MathBlockSimd.AllFinite(potential))
                return Invalid(context);
            RequireLength(output, potential.Length);
            potential.AsSpan().CopyTo(output[..potential.Length]);
            return Result(true, potential.Length, context);
        };

    private static SpanEvaluator GraphPageRank() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var graph = inputs[0].AsGraph();
            var damping = inputs[1].AsScalar();
            var iterations = inputs[2].AsScalar();
            foreach (var edge in graph)
            {
                if (edge.Weight < 0f)
                    return Invalid(context);
            }

            if (damping is < 0f or > MathBlockPrimitives.WholeShare ||
                iterations != Math.Truncate(iterations) ||
                iterations < MathBlockSampleSizes.Single ||
                iterations > domainOptions.MaximumIterationCount)
            {
                return Invalid(context);
            }

            var count = graph.VertexCount;
            var stepCount = (int)iterations;
            var rank = FloatScratchA(count);
            var next = FloatScratchB(count);
            var outgoing = FloatScratchC(count);
            rank.Fill(1f / count);
            outgoing.Clear();
            foreach (var edge in graph)
                outgoing[edge.From] += edge.Weight;
            var baseShare = (1f - damping) / count;
            for (var iteration = 0; iteration < stepCount; iteration++)
            {
                next.Fill(baseShare);
                var dangling = 0f;
                for (var vertex = 0; vertex < count; vertex++)
                {
                    if (outgoing[vertex] == 0f)
                        dangling += rank[vertex];
                }

                var danglingShare = damping * dangling / count;
                for (var vertex = 0; vertex < count; vertex++)
                    next[vertex] += danglingShare;
                foreach (var edge in graph)
                    next[edge.To] += damping * rank[edge.From] * edge.Weight / outgoing[edge.From];
                next.CopyTo(rank);
            }

            if (!MathBlockSimd.AllFinite(rank))
                return Invalid(context);
            RequireLength(output, count);
            rank.CopyTo(output[..count]);
            return Result(true, count, context);
        };

    private static SpanEvaluator GraphUndirectedShortestPaths() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var graph = inputs[0].AsGraph();
            var source = inputs[1].AsScalar();
            foreach (var edge in graph)
            {
                if (edge.Weight < 0f)
                    return Invalid(context);
            }

            if (source != Math.Truncate(source) || source < 0f || source >= graph.VertexCount)
                return Invalid(context);
            var count = graph.VertexCount;
            var distances = FloatScratchA(count);
            var visited = BoolScratch(count);
            distances.Fill(float.PositiveInfinity);
            visited.Clear();
            distances[(int)source] = 0f;
            for (var iteration = 0; iteration < count; iteration++)
            {
                var vertex = -1;
                var best = float.PositiveInfinity;
                for (var candidate = 0; candidate < count; candidate++)
                {
                    if (!visited[candidate] && distances[candidate] < best)
                    {
                        best = distances[candidate];
                        vertex = candidate;
                    }
                }

                if (vertex < 0)
                    break;
                visited[vertex] = true;
                foreach (var edge in graph)
                {
                    var neighbor = edge.From == vertex ? edge.To : edge.To == vertex ? edge.From : -1;
                    if (neighbor < 0)
                        continue;
                    distances[neighbor] = Math.Min(distances[neighbor], distances[vertex] + edge.Weight);
                }
            }

            if (!MathBlockSimd.AllFinite(distances))
                return Invalid(context);
            RequireLength(output, count);
            distances.CopyTo(output[..count]);
            return Result(true, count, context);
        };

    private static SpanEvaluator PathCumulativeDeviation() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var reference = inputs[1].AsScalar();
            var rows = values.Length;
            RequireLength(output, rows);
            var sum = 0f;
            for (var index = 0; index < rows; index++)
            {
                sum += values[index] - reference;
                output[index] = sum;
            }

            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    private static SpanEvaluator PathHysteresis() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var lower = inputs[1].AsScalar();
            var upper = inputs[2].AsScalar();
            if (!(lower < upper))
                return Invalid(context);
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            var state = 0f;
            for (var index = 0; index < rows; index++)
            {
                if (values[index] >= upper)
                    state = 1f;
                else if (values[index] <= lower)
                    state = -1f;
                output[index] = state;
            }

            return Result(true, rows, context);
        };

    private static SpanEvaluator PathReflectedCumulativeSum() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var increments = inputs[0].AsVector().Span;
            if (increments.Length == 0)
                return Invalid(context);
            var rows = increments.Length;
            RequireLength(output, rows);
            var cumulative = 0f;
            var minimum = 0f;
            for (var index = 0; index < rows; index++)
            {
                cumulative += increments[index];
                minimum = Math.Min(minimum, cumulative);
                output[index] = cumulative - minimum;
            }

            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    private static SpanEvaluator PathSignatureLevelOne() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var path = inputs[0].AsMatrix();
            if (path.Rows <= 0)
                return Invalid(context);
            var cols = path.Columns;
            RequireLength(output, cols);
            for (var column = 0; column < cols; column++)
                output[column] = path[path.Rows - 1, column] - path[0, column];
            return Result(MathBlockSimd.AllFinite(output[..cols]), cols, context);
        };

    private static SpanEvaluator PathSignatureLevelThree() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var path = inputs[0].AsMatrix();
            if (path.Rows < MathBlockSampleSizes.Single)
                return Invalid(context);
            var dim = path.Columns;
            var rows = checked(dim * dim * dim);
            RequireLength(output, rows);
            var third = output[..rows];
            third.Clear();
            var first = FloatScratchA(dim);
            var second = FloatScratchB(dim * dim);
            var increment = FloatScratchC(dim);
            first.Clear();
            second.Clear();
            for (var row = 1; row < path.Rows; row++)
            {
                for (var index = 0; index < dim; index++)
                    increment[index] = path[row, index] - path[row - 1, index];
                for (var left = 0; left < dim; left++)
                {
                    for (var middle = 0; middle < dim; middle++)
                    {
                        for (var right = 0; right < dim; right++)
                        {
                            third[(left * dim + middle) * dim + right] +=
                                second[left * dim + middle] * increment[right] +
                                first[left] * increment[middle] * increment[right] / 2f +
                                increment[left] * increment[middle] * increment[right] / 6f;
                        }

                        second[left * dim + middle] += first[left] * increment[middle] + increment[left] * increment[middle] / 2f;
                    }

                    first[left] += increment[left];
                }
            }

            return Result(MathBlockSimd.AllFinite(third), rows, context);
        };

    private static SpanEvaluator CapacityMobiusTransform() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            if (!IsPowerOfTwoLength(values.Length))
                return Invalid(context);
            var rows = values.Length;
            RequireLength(output, rows);
            var slice = output[..rows];
            values.CopyTo(slice);
            var bits = Math.FloorLog2((uint)rows);
            for (var bit = 0; bit < bits; bit++)
            {
                for (var mask = 0; mask < rows; mask++)
                {
                    if ((mask & (1 << bit)) != 0)
                        slice[mask] -= slice[mask ^ (1 << bit)];
                }
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator CombinatoricsNonemptySubsetSums() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            if (values.Length > domainOptions.MaximumExplicitSubsetSize)
                return Invalid(context);
            var rows = (1 << values.Length) - 1;
            RequireLength(output, rows);
            var slice = output[..rows];
            for (var mask = 1; mask <= rows; mask++)
            {
                var sum = 0f;
                for (var index = 0; index < values.Length; index++)
                {
                    if ((mask & (1 << index)) != 0)
                        sum += values[index];
                }

                slice[mask - 1] = sum;
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator ComplexVectorProjection(int kind) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsComplexVector();
            var rows = values.Count;
            RequireLength(output, rows);
            var slice = output[..rows];
            if (kind == 0)
            {
                for (var index = 0; index < rows; index++)
                    slice[index] = values[index].Imaginary;
                return Result(true, rows, context);
            }

            if (kind == RealPartKind)
            {
                for (var index = 0; index < rows; index++)
                    slice[index] = values[index].Real;
                return Result(true, rows, context);
            }

            for (var index = 0; index < rows; index++)
                slice[index] = MathBlockComplex.Magnitude(values[index]);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator CooperativeShapleyValues() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var coalitions = inputs[0].AsVector().Span;
            if (!IsPowerOfTwoLength(coalitions.Length) || coalitions.Length > domainOptions.MaximumShapleyCoalitionValues)
                return Invalid(context);
            var playerCount = Math.FloorLog2((uint)coalitions.Length);
            RequireLength(output, playerCount);
            var slice = output[..playerCount];
            slice.Clear();
            var denominator = MathBlockProbability.Factorial(playerCount);
            for (var player = 0; player < playerCount; player++)
            {
                for (var coalition = 0; coalition < coalitions.Length; coalition++)
                {
                    if ((coalition & (1 << player)) != 0)
                        continue;
                    var size = Math.PopulationCount((uint)coalition);
                    var weight = MathBlockProbability.Factorial(size) * MathBlockProbability.Factorial(playerCount - size - 1) / denominator;
                    slice[player] += weight * (coalitions[coalition | (1 << player)] - coalitions[coalition]);
                }
            }

            return Result(MathBlockSimd.AllFinite(slice), playerCount, context);
        };

    private static SpanEvaluator ExtensionLipschitz(bool mcshane) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var locations = inputs[0].AsVector().Span;
            var values = inputs[1].AsVector().Span;
            var queries = inputs[2].AsVector().Span;
            var lipschitz = inputs[3].AsScalar();
            if (locations.Length == 0 || locations.Length != values.Length || !(lipschitz >= 0f))
                return Invalid(context);
            var rows = queries.Length;
            RequireLength(output, rows);
            var slice = output[..rows];
            if (mcshane)
            {
                for (var query = 0; query < rows; query++)
                {
                    var best = float.PositiveInfinity;
                    var q = queries[query];
                    for (var index = 0; index < locations.Length; index++)
                        best = Math.Min(best, values[index] + lipschitz * Math.Abs(q - locations[index]));
                    slice[query] = best;
                }
            }
            else
            {
                for (var query = 0; query < rows; query++)
                {
                    var best = float.NegativeInfinity;
                    var q = queries[query];
                    for (var index = 0; index < locations.Length; index++)
                        best = Math.Max(best, values[index] - lipschitz * Math.Abs(q - locations[index]));
                    slice[query] = best;
                }
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator GeometryBarycentricCoordinates() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var points = inputs[0].AsPointSet();
            var triangle = inputs[1].AsPointSet();
            if (points.Count != MathBlockSampleSizes.Single || triangle.Count != MathBlockSampleSizes.Triangle)
                return Invalid(context);
            var point = points[0];
            var first = triangle[0];
            var second = triangle[1];
            var third = triangle[2];
            var denominator = MathBlockGeometry.BarycentricDenominator(first, second, third);
            if (!Math.IsFinite(denominator))
                return Invalid(context);
            var firstWeight = ((second.Y - third.Y) * (point.X - third.X) + (third.X - second.X) * (point.Y - third.Y)) / denominator;
            var secondWeight = ((third.Y - first.Y) * (point.X - third.X) + (first.X - third.X) * (point.Y - third.Y)) / denominator;
            var thirdWeight = 1f - firstWeight - secondWeight;
            if (!Math.IsFinite(firstWeight) || !Math.IsFinite(secondWeight) || !Math.IsFinite(thirdWeight))
                return Invalid(context);
            RequireLength(output, 3);
            output[0] = firstWeight;
            output[1] = secondWeight;
            output[2] = thirdWeight;
            return Result(true, 3, context);
        };

    private static SpanEvaluator InequalityLorenzCurve() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            if (values.Length == 0)
                return Invalid(context);
            var rows = checked(values.Length + 1);
            RequireLength(output, rows);
            var sorted = FloatScratchA(values.Length);
            values.CopyTo(sorted);
            if (values.Length >= MathBlockSampleSizes.Pair)
                MathBlockCollectionPrimitives.SortFloatsAscending(sorted, FloatScratchB(values.Length));
            var total = MathBlockVectorMath.SumSpan(sorted);
            var slice = output[..rows];
            slice[0] = 0f;
            for (var index = 0; index < sorted.Length; index++)
                slice[index + 1] = slice[index] + sorted[index] / total;
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator MarkovStationaryDistribution() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var transition = inputs[0].AsMatrix();
            if (!IsTransitionMatrix(transition) ||
                !TryInt(inputs[1].AsScalar(), out var iterations) ||
                iterations <= 0 ||
                iterations > domainOptions.MaximumIterationCount)
            {
                return Invalid(context);
            }

            var size = transition.Rows;
            var distribution = FloatScratchA(size);
            var next = FloatScratchB(size);
            distribution.Fill(1f / size);
            for (var iteration = 0; iteration < iterations; iteration++)
            {
                next.Clear();
                for (var row = 0; row < size; row++)
                {
                    var current = distribution[row];
                    for (var column = 0; column < transition.Columns; column++)
                        next[column] += current * transition[row, column];
                }

                next.CopyTo(distribution);
            }

            if (!MathBlockSimd.AllFinite(distribution))
                return Invalid(context);
            RequireLength(output, size);
            distribution.CopyTo(output[..size]);
            return Result(true, size, context);
        };

    private static bool IsTransitionMatrix(MathBlockMatrix matrix)
    {
        if (matrix.Rows != matrix.Columns)
            return false;
        for (var row = 0; row < matrix.Rows; row++)
        {
            var sum = 0f;
            for (var column = 0; column < matrix.Columns; column++)
            {
                var value = matrix[row, column];
                if (value < 0f)
                    return false;
                sum += value;
            }

            if (Math.Abs(sum - 1f) > MathBlockPrimitives.DistributionSumTolerance)
                return false;
        }

        return true;
    }

    private static SpanEvaluator OrderIsotonicRegression() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            if (values.Length == 0)
                return Invalid(context);
            var rows = values.Length;
            RequireLength(output, rows);
            var means = FloatScratchA(rows);
            var weights = IntScratchA(rows);
            var starts = IntScratchB(rows);
            var blockCount = 0;
            for (var index = 0; index < rows; index++)
            {
                means[blockCount] = values[index];
                weights[blockCount] = 1;
                starts[blockCount] = index;
                blockCount++;
                while (blockCount >= MathBlockSampleSizes.Pair && means[blockCount - MathBlockSampleSizes.Pair] > means[blockCount - 1])
                {
                    var combinedWeight = weights[blockCount - 2] + weights[blockCount - 1];
                    means[blockCount - 2] = (means[blockCount - 2] * weights[blockCount - 2] + means[blockCount - 1] * weights[blockCount - 1]) / combinedWeight;
                    weights[blockCount - 2] = combinedWeight;
                    blockCount--;
                }
            }

            var slice = output[..rows];
            for (var block = 0; block < blockCount; block++)
            {
                var end = block < blockCount - 1 ? starts[block + 1] : rows;
                slice.Slice(starts[block], end - starts[block]).Fill(means[block]);
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator PolynomialDerivative() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var coefficients = inputs[0].AsVector().Span;
            if (coefficients.Length <= MathBlockSampleSizes.Single)
            {
                RequireLength(output, 1);
                output[0] = 0f;
                return Result(true, 1, context);
            }

            var rows = coefficients.Length - 1;
            RequireLength(output, rows);
            var slice = output[..rows];
            for (var index = 1; index < coefficients.Length; index++)
                slice[index - 1] = index * coefficients[index];
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator ProbabilityNormalize() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            if (values.Length == 0 || AnyNegative(values))
                return Invalid(context);
            var rows = values.Length;
            RequireLength(output, rows);
            var slice = output[..rows];
            var total = MathBlockVectorMath.SumSpan(values);
            MathBlockSimd.Scale(values, 1f / total, slice);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator ProbabilitySoftmax() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            if (values.Length == 0 || AnyNegative(values))
                return Invalid(context);
            var rows = values.Length;
            RequireLength(output, rows);
            var slice = output[..rows];
            var maximum = MathBlockVectorMath.MaximumSpan(values);
            for (var index = 0; index < rows; index++)
                slice[index] = MathBlockScalar.Exponential(values[index] - maximum);
            var total = MathBlockVectorMath.SumSpan(slice);
            var invTotal = 1f / total;
            for (var index = 0; index < rows; index++)
                slice[index] *= invTotal;
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static bool AnyNegative(ReadOnlySpan<float> values)
    {
        for (var index = 0; index < values.Length; index++)
        {
            if (values[index] < 0f)
                return true;
        }

        return false;
    }

    private static SpanEvaluator ShapeEnvelopeEvaluator(bool concave) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            if (values.Length == 0)
                return Invalid(context);
            var rows = values.Length;
            RequireLength(output, rows);
            var slice = output[..rows];
            if (rows == MathBlockSampleSizes.Single)
            {
                slice[0] = 0f;
                return Result(true, 1, context);
            }

            var hull = IntScratchA(rows);
            var hullCount = 0;
            for (var index = 0; index < rows; index++)
            {
                hull[hullCount++] = index;
                while (hullCount >= MathBlockSampleSizes.Triangle)
                {
                    var first = hull[hullCount - 3];
                    var middle = hull[hullCount - 2];
                    var last = hull[hullCount - 1];
                    var firstSlope = (values[middle] - values[first]) / (middle - first);
                    var secondSlope = (values[last] - values[middle]) / (last - middle);
                    if (concave ? firstSlope >= secondSlope : firstSlope <= secondSlope)
                        break;
                    hull[hullCount - 2] = last;
                    hullCount--;
                }
            }

            for (var segment = 1; segment < hullCount; segment++)
            {
                var start = hull[segment - 1];
                var end = hull[segment];
                for (var index = start; index <= end; index++)
                {
                    var weight = (float)(index - start) / (end - start);
                    slice[index] = values[start] * (1f - weight) + values[end] * weight;
                }
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator StatisticsHistogram() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var boundaries = inputs[1].AsVector().Span;
            for (var index = 1; index < boundaries.Length; index++)
            {
                if (boundaries[index] <= boundaries[index - 1])
                    return Invalid(context);
            }

            var rows = checked(boundaries.Length + 1);
            RequireLength(output, rows);
            var slice = output[..rows];
            slice.Clear();
            for (var valueIndex = 0; valueIndex < values.Length; valueIndex++)
            {
                var lower = 0;
                var upper = boundaries.Length;
                while (lower < upper)
                {
                    var middle = lower + (upper - lower) / 2;
                    if (values[valueIndex] <= boundaries[middle])
                        upper = middle;
                    else
                        lower = middle + 1;
                }

                slice[lower]++;
            }

            return Result(true, rows, context);
        };

    private static SpanEvaluator SurvivalDiscreteHazard() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var probabilities = inputs[0].AsVector().Span;
            if (!ProbabilityMathBlocks.IsDistributionSpan(probabilities))
                return Invalid(context);
            var rows = probabilities.Length;
            RequireLength(output, rows);
            var slice = output[..rows];
            var survival = 1f;
            for (var index = 0; index < rows; index++)
            {
                slice[index] = probabilities[index] / survival;
                survival -= probabilities[index];
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator SurvivalProductLimit() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var events = inputs[0].AsVector().Span;
            var atRisk = inputs[1].AsVector().Span;
            if (events.Length != atRisk.Length)
                return Invalid(context);
            for (var index = 0; index < events.Length; index++)
            {
                if (events[index] < 0f || atRisk[index] <= 0f || events[index] > atRisk[index])
                    return Invalid(context);
            }

            var rows = events.Length;
            RequireLength(output, rows);
            var slice = output[..rows];
            var survival = 1f;
            for (var index = 0; index < rows; index++)
            {
                survival *= 1f - events[index] / atRisk[index];
                slice[index] = survival;
            }

            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator TopologyZeroDimensionalPersistence() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var points = inputs[0].AsPointSet();
            if (points.Count == 0)
                return Invalid(context);
            var weights = MathBlockGeometry.ZeroDimensionalPersistence(points);
            if (!MathBlockSimd.AllFinite(weights))
                return Invalid(context);
            RequireLength(output, weights.Length);
            weights.AsSpan().CopyTo(output[..weights.Length]);
            return Result(true, weights.Length, context);
        };

    private static SpanEvaluator TransformHaar() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var count = values.Length;
            if (!IsPowerOfTwoLength(count))
                return Invalid(context);
            RequireLength(output, count);
            var slice = output[..count];
            values.CopyTo(slice);
            var work = FloatScratchA(count);
            var length = count;
            var scale = 1f / Math.Sqrt(2f);
            while (length > 1)
            {
                var half = length / 2;
                for (var index = 0; index < half; index++)
                {
                    work[index] = (slice[2 * index] + slice[2 * index + 1]) * scale;
                    work[half + index] = (slice[2 * index] - slice[2 * index + 1]) * scale;
                }

                work[..length].CopyTo(slice[..length]);
                length = half;
            }

            return Result(MathBlockSimd.AllFinite(slice), count, context);
        };

    private static SpanEvaluator TransformWalshHadamard() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var count = values.Length;
            if (!IsPowerOfTwoLength(count))
                return Invalid(context);
            RequireLength(output, count);
            var slice = output[..count];
            values.CopyTo(slice);
            for (var width = 1; width < count; width *= MergeFactor)
            {
                for (var start = 0; start < count; start += MergeFactor * width)
                {
                    for (var offset = 0; offset < width; offset++)
                    {
                        var left = slice[start + offset];
                        var right = slice[start + width + offset];
                        slice[start + offset] = left + right;
                        slice[start + width + offset] = left - right;
                    }
                }
            }

            var scale = 1f / Math.Sqrt(count);
            for (var index = 0; index < count; index++)
                slice[index] *= scale;
            return Result(MathBlockSimd.AllFinite(slice), count, context);
        };

    private static SpanEvaluator TransportMinimumAssignment() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var cost = inputs[0].AsMatrix();
            if (!MathBlockGuard.IsSquare(cost) || cost.Rows > domainOptions.MaximumExplicitSubsetSize)
                return Invalid(context);
            var size = cost.Rows;
            RequireLength(output, size);
            var stateCount = 1 << size;
            var dpValues = FloatScratchA(stateCount);
            var previousMask = IntScratchA(stateCount);
            var chosenColumn = IntScratchB(stateCount);
            dpValues.Fill(float.PositiveInfinity);
            previousMask.Clear();
            chosenColumn.Clear();
            dpValues[0] = 0f;
            for (var mask = 0; mask < stateCount; mask++)
            {
                var row = Math.PopulationCount((uint)mask);
                if (row >= size || !Math.IsFinite(dpValues[mask]))
                    continue;
                for (var column = 0; column < size; column++)
                {
                    if ((mask & (1 << column)) != 0)
                        continue;
                    var next = mask | (1 << column);
                    var candidate = dpValues[mask] + cost[row, column];
                    if (candidate >= dpValues[next])
                        continue;
                    dpValues[next] = candidate;
                    previousMask[next] = mask;
                    chosenColumn[next] = column;
                }
            }

            var slice = output[..size];
            var current = stateCount - 1;
            for (var row = size - 1; row >= 0; row--)
            {
                slice[row] = chosenColumn[current];
                current = previousMask[current];
            }

            return Result(MathBlockSimd.AllFinite(slice), size, context);
        };
}
