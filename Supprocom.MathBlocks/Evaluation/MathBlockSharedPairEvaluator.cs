using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

/// <summary>
/// Dedicated cache-tiled zero-allocation evaluator for shared-child pair grids:
/// (1) single-operation-to-fire-bits over L x R child pairs in AVX2 L1 tiles, and
/// (2) the exact CPU twin of CUDA <c>mathblocks_window_pair_series</c> and <c>mathblocks_window_pair_values</c>.
/// </summary>
public sealed unsafe class MathBlockSharedPairEvaluator
{
    private static readonly int BitsPerWord = sizeof(ulong) * Vector256<float>.Count;
    private static readonly int TileWords = MathBlockBatchTuningOptions.Default.PairTileWords;
    private static readonly int TileRows = TileWords * BitsPerWord;

    private ulong[] leftFiniteMasks = [];
    private ulong[] rightFiniteMasks = [];
    private float[] keptSumsA = [];
    private float[] keptVariancesA = [];
    private float[] keptSumsB = [];
    private float[] keptVariancesB = [];
    private ReadOnlyMemory<float>[] leftColumnsScratch = [];
    private ReadOnlyMemory<float>[] rightColumnsScratch = [];

    /// <summary>Gets the number of per-window floats kept per series by <see cref="ComputeWindowPairSeries"/>.</summary>
    public static int WindowPairSeriesKeptCount => MathBlockSampleSizes.Pair;

    /// <summary>Gets the number of paired window statistics written by <see cref="ComputeWindowPairValues"/>.</summary>
    public static int WindowPairStatisticCount => Vector128<float>.Count * MathBlockSampleSizes.Triangle;

    /// <summary>Computes the number of 64-bit words required to store one fire bit per row.</summary>
    /// <param name="rowCount">The non-negative number of rows.</param>
    /// <returns>The minimum number of <see cref="ulong"/> words required.</returns>
    public static int RequiredBitsetWords(int rowCount)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        return (rowCount + BitsPerWord - MathBlockSampleSizes.Single) / BitsPerWord;
    }

    /// <summary>Pre-sizes internal scratch buffers for zero-allocation pair evaluations.</summary>
    /// <param name="leftCount">The number of left child series.</param>
    /// <param name="rightCount">The number of right child series.</param>
    /// <param name="rowCount">The maximum number of rows per series.</param>
    public void EnsureCapacity(int leftCount, int rightCount, int rowCount)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(leftCount);
        ArgumentOutOfRangeException.ThrowIfNegative(rightCount);
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);

        var leftMaskCount = checked(leftCount * TileWords);
        var rightMaskCount = checked(rightCount * TileWords);
        if (leftFiniteMasks.Length < leftMaskCount)
            leftFiniteMasks = new ulong[leftMaskCount];
        if (rightFiniteMasks.Length < rightMaskCount)
            rightFiniteMasks = new ulong[rightMaskCount];
        if (keptSumsA.Length < rowCount)
        {
            keptSumsA = new float[rowCount];
            keptVariancesA = new float[rowCount];
            keptSumsB = new float[rowCount];
            keptVariancesB = new float[rowCount];
        }
    }

    /// <summary>
    /// Evaluates a binary operation across every pair <c>(leftChildren[i], rightChildren[j])</c> in cache-tiled AVX2 blocks
    /// straight into packed 64-bit fire bitsets (pair index <c>i * rightChildren.Length + j</c>).
    /// </summary>
    /// <param name="operation">The binary row operation applied to each pair.</param>
    /// <param name="leftChildren">The left operand series.</param>
    /// <param name="rightChildren">The right operand series.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="cutoffs">One scalar cutoff per pair (length at least <c>leftChildren.Length * rightChildren.Length</c>).</param>
    /// <param name="sides">One comparison side per pair.</param>
    /// <param name="outputFireBits">One destination packed bitset per pair.</param>
    /// <param name="fireCounts">Destination span receiving the firing row count for each pair.</param>
    public void EvaluatePairsToFireBits(
        MathBlockSharedPairOperation operation,
        ReadOnlySpan<ReadOnlyMemory<float>> leftChildren,
        ReadOnlySpan<ReadOnlyMemory<float>> rightChildren,
        int rowCount,
        ReadOnlySpan<float> cutoffs,
        ReadOnlySpan<MathBlockBatchComparisonSide> sides,
        ReadOnlySpan<Memory<ulong>> outputFireBits,
        Span<int> fireCounts)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        var pairCount = checked(leftChildren.Length * rightChildren.Length);
        var requiredWords = RequiredBitsetWords(rowCount);
        ValidatePairGridInputs(leftChildren, rightChildren, rowCount, pairCount, cutoffs.Length, sides.Length, outputFireBits, fireCounts.Length, requiredWords);

        EnsureCapacity(leftChildren.Length, rightChildren.Length, 0);
        fireCounts[..pairCount].Clear();

        for (var tileStart = 0; tileStart < rowCount; tileStart += TileRows)
        {
            var tileLength = System.Math.Min(TileRows, rowCount - tileStart);
            var wordBase = tileStart / BitsPerWord;
            ComputeChildFiniteMasks(leftChildren, tileStart, tileLength, leftFiniteMasks);
            ComputeChildFiniteMasks(rightChildren, tileStart, tileLength, rightFiniteMasks);

            for (var leftIndex = 0; leftIndex < leftChildren.Length; leftIndex++)
            {
                var leftSpan = leftChildren[leftIndex].Span.Slice(tileStart, tileLength);
                var leftMask = leftFiniteMasks.AsSpan(leftIndex * TileWords, TileWords);
                var rowOffset = leftIndex * rightChildren.Length;
                for (var rightIndex = 0; rightIndex < rightChildren.Length; rightIndex++)
                {
                    var pairIndex = rowOffset + rightIndex;
                    var rightSpan = rightChildren[rightIndex].Span.Slice(tileStart, tileLength);
                    var rightMask = rightFiniteMasks.AsSpan(rightIndex * TileWords, TileWords);
                    var outSlice = outputFireBits[pairIndex].Span[wordBase..];
                    fireCounts[pairIndex] += EvaluatePairTile(
                        operation,
                        sides[pairIndex],
                        leftSpan,
                        rightSpan,
                        leftMask,
                        rightMask,
                        cutoffs[pairIndex],
                        outSlice);
                }
            }
        }
    }

    /// <summary>
    /// Evaluates a binary operation across every pair <c>(leftChildren[i], rightChildren[j])</c> using a uniform cutoff and side.
    /// </summary>
    /// <param name="operation">The binary row operation applied to each pair.</param>
    /// <param name="leftChildren">The left operand series.</param>
    /// <param name="rightChildren">The right operand series.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="cutoff">The shared scalar cutoff applied to all pairs.</param>
    /// <param name="side">The shared comparison side applied to all pairs.</param>
    /// <param name="outputFireBits">One destination packed bitset per pair.</param>
    /// <param name="fireCounts">Destination span receiving the firing row count for each pair.</param>
    public void EvaluatePairsToFireBits(
        MathBlockSharedPairOperation operation,
        ReadOnlySpan<ReadOnlyMemory<float>> leftChildren,
        ReadOnlySpan<ReadOnlyMemory<float>> rightChildren,
        int rowCount,
        float cutoff,
        MathBlockBatchComparisonSide side,
        ReadOnlySpan<Memory<ulong>> outputFireBits,
        Span<int> fireCounts)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        var pairCount = checked(leftChildren.Length * rightChildren.Length);
        var requiredWords = RequiredBitsetWords(rowCount);
        ValidatePairGridInputs(leftChildren, rightChildren, rowCount, pairCount, pairCount, pairCount, outputFireBits, fireCounts.Length, requiredWords);

        EnsureCapacity(leftChildren.Length, rightChildren.Length, 0);
        fireCounts[..pairCount].Clear();

        for (var tileStart = 0; tileStart < rowCount; tileStart += TileRows)
        {
            var tileLength = System.Math.Min(TileRows, rowCount - tileStart);
            var wordBase = tileStart / BitsPerWord;
            ComputeChildFiniteMasks(leftChildren, tileStart, tileLength, leftFiniteMasks);
            ComputeChildFiniteMasks(rightChildren, tileStart, tileLength, rightFiniteMasks);

            for (var leftIndex = 0; leftIndex < leftChildren.Length; leftIndex++)
            {
                var leftSpan = leftChildren[leftIndex].Span.Slice(tileStart, tileLength);
                var leftMask = leftFiniteMasks.AsSpan(leftIndex * TileWords, TileWords);
                var rowOffset = leftIndex * rightChildren.Length;
                for (var rightIndex = 0; rightIndex < rightChildren.Length; rightIndex++)
                {
                    var pairIndex = rowOffset + rightIndex;
                    var rightSpan = rightChildren[rightIndex].Span.Slice(tileStart, tileLength);
                    var rightMask = rightFiniteMasks.AsSpan(rightIndex * TileWords, TileWords);
                    var outSlice = outputFireBits[pairIndex].Span[wordBase..];
                    fireCounts[pairIndex] += EvaluatePairTile(
                        operation,
                        side,
                        leftSpan,
                        rightSpan,
                        leftMask,
                        rightMask,
                        cutoff,
                        outSlice);
                }
            }
        }
    }

    /// <summary>Evaluates a binary operation across <c>float[]</c> shared-child pairs using a uniform cutoff and side.</summary>
    /// <param name="operation">The binary row operation applied to each pair.</param>
    /// <param name="leftChildren">The left child arrays.</param>
    /// <param name="rightChildren">The right child arrays.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="cutoff">The shared scalar cutoff.</param>
    /// <param name="side">The shared comparison side.</param>
    /// <param name="outputFireBits">One destination packed bitset per pair.</param>
    /// <param name="fireCounts">Destination span receiving the firing row count for each pair.</param>
    public void EvaluatePairsToFireBits(
        MathBlockSharedPairOperation operation,
        IReadOnlyList<float[]> leftChildren,
        IReadOnlyList<float[]> rightChildren,
        int rowCount,
        float cutoff,
        MathBlockBatchComparisonSide side,
        ReadOnlySpan<Memory<ulong>> outputFireBits,
        Span<int> fireCounts)
    {
        ArgumentNullException.ThrowIfNull(leftChildren);
        ArgumentNullException.ThrowIfNull(rightChildren);
        var left = WrapChildren(leftChildren, ref leftColumnsScratch);
        var right = WrapChildren(rightChildren, ref rightColumnsScratch);
        EvaluatePairsToFireBits(operation, left, right, rowCount, cutoff, side, outputFireBits, fireCounts);
    }

    /// <summary>
    /// Exact CPU twin of CUDA <c>mathblocks_window_pair_series</c>: computes the compensated sum and population variance
    /// kept for one window of one series.
    /// </summary>
    /// <param name="values">The window slice of one series.</param>
    /// <param name="kept">Destination span of length at least <see cref="WindowPairSeriesKeptCount"/>, or empty to query the needed count.</param>
    /// <returns>The number of kept floats required (<see cref="WindowPairSeriesKeptCount"/>).</returns>
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    public static int ComputeWindowPairSeries(ReadOnlySpan<float> values, Span<float> kept)
    {
        if (kept.Length >= WindowPairSeriesKeptCount)
        {
            var sum = MathBlockVectorMath.SumSpan(values);
            var mean = sum / values.Length;
            var squares = 0f;
            for (var index = 0; index < values.Length; index++)
            {
                var deviation = values[index] - mean;
                squares += deviation * deviation;
            }

            kept[0] = sum;
            kept[MathBlockSampleSizes.Single] = squares / values.Length;
        }

        return WindowPairSeriesKeptCount;
    }

    /// <summary>
    /// Exact CPU twin of CUDA <c>mathblocks_window_pair_values</c>: computes all twelve paired statistics of one window
    /// in two passes with bit-identical arithmetic and quiet <see cref="float.NaN"/> (<c>0x7fc00000</c>) for invalid statistics.
    /// </summary>
    /// <param name="first">The first series window slice.</param>
    /// <param name="second">The second series window slice (same length as <paramref name="first"/>).</param>
    /// <param name="firstKept">The kept values written by <see cref="ComputeWindowPairSeries"/> for <paramref name="first"/>.</param>
    /// <param name="secondKept">The kept values written by <see cref="ComputeWindowPairSeries"/> for <paramref name="second"/>.</param>
    /// <param name="values">Destination span of length at least <see cref="WindowPairStatisticCount"/> receiving statistics 0..11.</param>
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    public static void ComputeWindowPairValues(
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        ReadOnlySpan<float> firstKept,
        ReadOnlySpan<float> secondKept,
        Span<float> values)
    {
        var statCount = WindowPairStatisticCount;
        if (values.Length < statCount)
            throw new ArgumentException($"The destination span must have length at least {statCount}.", nameof(values));

        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        if (firstKept.Length < WindowPairSeriesKeptCount
            || secondKept.Length < WindowPairSeriesKeptCount
            || first.Length < MathBlockSampleSizes.Single
            || second.Length != first.Length)
        {
            values[..statCount].Fill(quietNaN);
        }
        else
        {
            ComputeWindowPairValuesCore(
                first,
                second,
                firstKept[0],
                firstKept[MathBlockSampleSizes.Single],
                secondKept[0],
                secondKept[MathBlockSampleSizes.Single],
                values);
        }
    }

    /// <summary>
    /// Vectorized sliding precomputation of per-window compensated sums and population variances for one child series,
    /// bit-identical to calling <see cref="ComputeWindowPairSeries"/> on every window ending at row <c>width - 1 .. rowCount - 1</c>.
    /// </summary>
    /// <param name="series">The input series.</param>
    /// <param name="rowCount">The number of rows to process.</param>
    /// <param name="width">The positive window width.</param>
    /// <param name="keptSums">Destination span receiving one compensated sum per row (quiet NaN on prefix rows).</param>
    /// <param name="keptVariances">Destination span receiving one population variance per row (quiet NaN on prefix rows).</param>
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    public static void PrecomputeSeriesWindows(
        ReadOnlySpan<float> series,
        int rowCount,
        int width,
        Span<float> keptSums,
        Span<float> keptVariances)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(width);
        if (series.Length < rowCount || keptSums.Length < rowCount || keptVariances.Length < rowCount)
            throw new ArgumentException("Series and destination kept spans must have at least rowCount elements.", nameof(series));

        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        if (width > rowCount)
        {
            keptSums[..rowCount].Fill(quietNaN);
            keptVariances[..rowCount].Fill(quietNaN);
        }
        else
        {
            PrecomputeSeriesWindowsCore(series, rowCount, width, keptSums, keptVariances);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void PrecomputeSeriesWindowsCore(
        ReadOnlySpan<float> series,
        int rowCount,
        int width,
        Span<float> keptSums,
        Span<float> keptVariances)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        keptSums[..firstFull].Fill(quietNaN);
        keptVariances[..firstFull].Fill(quietNaN);

        var row = firstFull;
        if (Vector256.IsHardwareAccelerated)
        {
            var lanes = Vector256<float>.Count;
            var widthVec = Vector256.Create((float)width);
            fixed (float* pSrc = series)
            fixed (float* pSums = keptSums)
            fixed (float* pVars = keptVariances)
            {
                var limit = rowCount - lanes;
                for (; row <= limit; row += lanes)
                {
                    var baseIdx = row - firstFull;
                    var sum = Vector256<float>.Zero;
                    var corr = Vector256<float>.Zero;
                    for (var k = 0; k < width; k++)
                    {
                        var v = Vector256.Load(pSrc + baseIdx + k);
                        var next = sum + v;
                        var cmp = Vector256.GreaterThanOrEqual(Vector256.Abs(sum), Vector256.Abs(v));
                        corr += Vector256.ConditionalSelect(cmp, (sum - next) + v, (v - next) + sum);
                        sum = next;
                    }

                    var total = sum + corr;
                    var mean = total / widthVec;
                    var sq = Vector256<float>.Zero;
                    for (var k = 0; k < width; k++)
                    {
                        var diff = Vector256.Load(pSrc + baseIdx + k) - mean;
                        sq += diff * diff;
                    }

                    Vector256.Store(total, pSums + row);
                    Vector256.Store(sq / widthVec, pVars + row);
                }
            }
        }

        Span<float> singleKept = stackalloc float[WindowPairSeriesKeptCount];
        for (; row < rowCount; row++)
        {
            ComputeWindowPairSeries(series.Slice(row - firstFull, width), singleKept);
            keptSums[row] = singleKept[0];
            keptVariances[row] = singleKept[MathBlockSampleSizes.Single];
        }
    }

    /// <summary>
    /// Evaluates all twelve paired window statistics together across all <paramref name="rowCount"/> rows in vectorized
    /// 8-row AVX2 passes using precomputed per-series kept sums and variances, bit-identical to CUDA <c>mathblocks_window_pair_values</c>.
    /// </summary>
    /// <param name="first">The first series.</param>
    /// <param name="second">The second series.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="width">The positive window width.</param>
    /// <param name="firstKeptSums">Precomputed sums of <paramref name="first"/>.</param>
    /// <param name="firstKeptVariances">Precomputed variances of <paramref name="first"/>.</param>
    /// <param name="secondKeptSums">Precomputed sums of <paramref name="second"/>.</param>
    /// <param name="secondKeptVariances">Precomputed variances of <paramref name="second"/>.</param>
    /// <param name="outputs">Twelve destination series buffers ordered by <see cref="MathBlockPairStatistic"/>.</param>
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    public static void EvaluateWindowPairAll(
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        int rowCount,
        int width,
        ReadOnlySpan<float> firstKeptSums,
        ReadOnlySpan<float> firstKeptVariances,
        ReadOnlySpan<float> secondKeptSums,
        ReadOnlySpan<float> secondKeptVariances,
        ReadOnlySpan<Memory<float>> outputs)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(width);
        var statCount = WindowPairStatisticCount;
        if (outputs.Length < statCount)
            throw new ArgumentException($"Expected at least {statCount} output buffers.", nameof(outputs));
        if (first.Length < rowCount || second.Length < rowCount
            || firstKeptSums.Length < rowCount || firstKeptVariances.Length < rowCount
            || secondKeptSums.Length < rowCount || secondKeptVariances.Length < rowCount)
            throw new ArgumentException("Input series and kept buffers must have length at least rowCount.", nameof(first));

        for (var index = 0; index < statCount; index++)
        {
            if (outputs[index].Length < rowCount)
                throw new ArgumentException($"Output buffer {index} is shorter than rowCount.", nameof(outputs));
        }

        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        if (width > rowCount)
        {
            for (var index = 0; index < statCount; index++)
                outputs[index].Span[..rowCount].Fill(quietNaN);
        }
        else
        {
            var firstFull = width - MathBlockSampleSizes.Single;
            for (var index = 0; index < statCount; index++)
                outputs[index].Span[..firstFull].Fill(quietNaN);

            var row = firstFull;
            if (Vector256.IsHardwareAccelerated)
                row = EvaluateWindowPairAllVector(first, second, row, rowCount, width, firstFull, firstKeptSums, firstKeptVariances, secondKeptSums, secondKeptVariances, outputs);

            Span<float> rowValues = stackalloc float[statCount];
            for (; row < rowCount; row++)
            {
                var start = row - firstFull;
                ComputeWindowPairValuesCore(
                    first.Slice(start, width),
                    second.Slice(start, width),
                    firstKeptSums[row],
                    firstKeptVariances[row],
                    secondKeptSums[row],
                    secondKeptVariances[row],
                    rowValues);
                for (var stat = 0; stat < statCount; stat++)
                    outputs[stat].Span[row] = rowValues[stat];
            }
        }
    }

    /// <summary>
    /// Evaluates all twelve paired window statistics together for one series pair using this evaluator's reusable scratch buffers.
    /// </summary>
    /// <param name="first">The first series.</param>
    /// <param name="second">The second series.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="width">The positive window width.</param>
    /// <param name="outputs">Twelve destination series buffers ordered by <see cref="MathBlockPairStatistic"/>.</param>
    public void EvaluateWindowPairAll(
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        int rowCount,
        int width,
        ReadOnlySpan<Memory<float>> outputs)
    {
        EnsureCapacity(0, 0, rowCount);
        var sumsA = keptSumsA.AsSpan(0, rowCount);
        var varsA = keptVariancesA.AsSpan(0, rowCount);
        var sumsB = keptSumsB.AsSpan(0, rowCount);
        var varsB = keptVariancesB.AsSpan(0, rowCount);
        PrecomputeSeriesWindows(first, rowCount, width, sumsA, varsA);
        PrecomputeSeriesWindows(second, rowCount, width, sumsB, varsB);
        EvaluateWindowPairAll(first, second, rowCount, width, sumsA, varsA, sumsB, varsB, outputs);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void ComputeWindowPairValuesCore(
        ReadOnlySpan<float> a,
        ReadOnlySpan<float> b,
        float aSum,
        float aVariance,
        float bSum,
        float bVariance,
        Span<float> values)
    {
        var count = a.Length;
        var aMean = aSum / count;
        var bMean = bSum / count;
        var centred = 0f;
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < count; index++)
        {
            centred += (a[index] - aMean) * (b[index] - bMean);
            var product = a[index] * b[index];
            var next = sum + product;
            correction += Math.Abs(sum) >= Math.Abs(product)
                ? (sum - next) + product
                : (product - next) + sum;
            sum = next;
        }

        var covariance = centred / count;
        var productSum = sum + correction;
        var aWeightedMean = productSum / bSum;
        var bWeightedMean = productSum / aSum;
        var aNumerator = 0f;
        var bNumerator = 0f;
        for (var index = 0; index < count; index++)
        {
            var aDifference = a[index] - aWeightedMean;
            var bDifference = b[index] - bWeightedMean;
            aNumerator += b[index] * aDifference * aDifference;
            bNumerator += a[index] * bDifference * bDifference;
        }

        WritePairStatistics(count, aMean, bMean, aSum, bSum, aVariance, bVariance, covariance, aWeightedMean, bWeightedMean, aNumerator, bNumerator, values);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void WritePairStatistics(
        int count,
        float aMean,
        float bMean,
        float aSum,
        float bSum,
        float aVariance,
        float bVariance,
        float covariance,
        float aWeightedMean,
        float bWeightedMean,
        float aNumerator,
        float bNumerator,
        Span<float> values)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var deviations = MathBlockSquareRoot.Of(aVariance) * MathBlockSquareRoot.Of(bVariance);
        var correlation = float.IsFinite(deviations) ? covariance / deviations : quietNaN;
        var aSlope = float.IsFinite(aVariance) ? covariance / aVariance : quietNaN;
        var bSlope = float.IsFinite(bVariance) ? covariance / bVariance : quietNaN;

        values[(int)MathBlockPairStatistic.PearsonCorrelation] = correlation;
        values[(int)MathBlockPairStatistic.LinearRSquared] = correlation * correlation;
        values[(int)MathBlockPairStatistic.PopulationCovariance] = covariance;
        values[(int)MathBlockPairStatistic.SampleCovariance] = covariance * count / (count - MathBlockBounds.UnitMaximum);
        values[(int)MathBlockPairStatistic.LinearSlope] = aSlope;
        values[(int)MathBlockPairStatistic.LinearIntercept] = bMean - (aSlope * aMean);
        values[(int)MathBlockPairStatistic.WeightedMean] = aWeightedMean;
        values[(int)MathBlockPairStatistic.WeightedPopulationVariance] = aNumerator / bSum;
        values[(int)MathBlockPairStatistic.SwappedLinearSlope] = bSlope;
        values[(int)MathBlockPairStatistic.SwappedLinearIntercept] = aMean - (bSlope * bMean);
        values[(int)MathBlockPairStatistic.SwappedWeightedMean] = bWeightedMean;
        values[(int)MathBlockPairStatistic.SwappedWeightedPopulationVariance] = bNumerator / aSum;

        var statCount = WindowPairStatisticCount;
        for (var index = 0; index < statCount; index++)
        {
            if (!float.IsFinite(values[index]))
                values[index] = quietNaN;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int EvaluateWindowPairAllVector(
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        int row,
        int rowCount,
        int width,
        int firstFull,
        ReadOnlySpan<float> firstKeptSums,
        ReadOnlySpan<float> firstKeptVariances,
        ReadOnlySpan<float> secondKeptSums,
        ReadOnlySpan<float> secondKeptVariances,
        ReadOnlySpan<Memory<float>> outputs)
    {
        var lanes = Vector256<float>.Count;
        var widthVec = Vector256.Create((float)width);
        var sampleDenomVec = Vector256.Create((float)firstFull);
        var limit = rowCount - lanes;

        fixed (float* pA = first)
        fixed (float* pB = second)
        fixed (float* pASum = firstKeptSums)
        fixed (float* pAVar = firstKeptVariances)
        fixed (float* pBSum = secondKeptSums)
        fixed (float* pBVar = secondKeptVariances)
        {
            for (; row <= limit; row += lanes)
            {
                var baseIdx = row - firstFull;
                var aSum = Vector256.Load(pASum + row);
                var aVar = Vector256.Load(pAVar + row);
                var bSum = Vector256.Load(pBSum + row);
                var bVar = Vector256.Load(pBVar + row);
                var aMean = aSum / widthVec;
                var bMean = bSum / widthVec;

                var centred = Vector256<float>.Zero;
                var sum = Vector256<float>.Zero;
                var corr = Vector256<float>.Zero;
                for (var k = 0; k < width; k++)
                {
                    var va = Vector256.Load(pA + baseIdx + k);
                    var vb = Vector256.Load(pB + baseIdx + k);
                    centred += (va - aMean) * (vb - bMean);
                    var prod = va * vb;
                    var next = sum + prod;
                    var cmp = Vector256.GreaterThanOrEqual(Vector256.Abs(sum), Vector256.Abs(prod));
                    corr += Vector256.ConditionalSelect(cmp, (sum - next) + prod, (prod - next) + sum);
                    sum = next;
                }

                var cov = centred / widthVec;
                var productSum = sum + corr;
                var aWMean = productSum / bSum;
                var bWMean = productSum / aSum;
                var aNum = Vector256<float>.Zero;
                var bNum = Vector256<float>.Zero;
                for (var k = 0; k < width; k++)
                {
                    var va = Vector256.Load(pA + baseIdx + k);
                    var vb = Vector256.Load(pB + baseIdx + k);
                    var ad = va - aWMean;
                    var bd = vb - bWMean;
                    aNum += (vb * ad) * ad;
                    bNum += (va * bd) * bd;
                }

                StoreTwelveStatsVector(outputs, row, widthVec, sampleDenomVec, aMean, bMean, aSum, bSum, aVar, bVar, cov, aWMean, bWMean, aNum, bNum);
            }
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreTwelveStatsVector(
        ReadOnlySpan<Memory<float>> outputs,
        int row,
        Vector256<float> widthVec,
        Vector256<float> sampleDenomVec,
        Vector256<float> aMean,
        Vector256<float> bMean,
        Vector256<float> aSum,
        Vector256<float> bSum,
        Vector256<float> aVar,
        Vector256<float> bVar,
        Vector256<float> cov,
        Vector256<float> aWMean,
        Vector256<float> bWMean,
        Vector256<float> aNum,
        Vector256<float> bNum)
    {
        var quietNaNVec = Vector256.Create(MathBlockBatchRowKernels.QuietNaN);
        var deviations = Vector256.Sqrt(aVar) * Vector256.Sqrt(bVar);
        var correlation = Vector256.ConditionalSelect(
            Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(deviations)),
            cov / deviations,
            quietNaNVec);
        var aSlope = Vector256.ConditionalSelect(
            Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(aVar)),
            cov / aVar,
            quietNaNVec);
        var bSlope = Vector256.ConditionalSelect(
            Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(bVar)),
            cov / bVar,
            quietNaNVec);

        StoreFinite(outputs[(int)MathBlockPairStatistic.PearsonCorrelation].Span, row, correlation);
        StoreFinite(outputs[(int)MathBlockPairStatistic.LinearRSquared].Span, row, correlation * correlation);
        StoreFinite(outputs[(int)MathBlockPairStatistic.PopulationCovariance].Span, row, cov);
        StoreFinite(outputs[(int)MathBlockPairStatistic.SampleCovariance].Span, row, (cov * widthVec) / sampleDenomVec);
        StoreFinite(outputs[(int)MathBlockPairStatistic.LinearSlope].Span, row, aSlope);
        StoreFinite(outputs[(int)MathBlockPairStatistic.LinearIntercept].Span, row, bMean - (aSlope * aMean));
        StoreFinite(outputs[(int)MathBlockPairStatistic.WeightedMean].Span, row, aWMean);
        StoreFinite(outputs[(int)MathBlockPairStatistic.WeightedPopulationVariance].Span, row, aNum / bSum);
        StoreFinite(outputs[(int)MathBlockPairStatistic.SwappedLinearSlope].Span, row, bSlope);
        StoreFinite(outputs[(int)MathBlockPairStatistic.SwappedLinearIntercept].Span, row, aMean - (bSlope * bMean));
        StoreFinite(outputs[(int)MathBlockPairStatistic.SwappedWeightedMean].Span, row, bWMean);
        StoreFinite(outputs[(int)MathBlockPairStatistic.SwappedWeightedPopulationVariance].Span, row, bNum / aSum);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreFinite(Span<float> dst, int row, Vector256<float> value)
    {
        var sanitized = MathBlockBatchRowKernels.SelectFinite(MathBlockBatchRowKernels.FiniteMask(value), value);
        sanitized.CopyTo(dst[row..]);
    }

    private static ReadOnlySpan<ReadOnlyMemory<float>> WrapChildren(IReadOnlyList<float[]> children, ref ReadOnlyMemory<float>[] scratch)
    {
        ArgumentNullException.ThrowIfNull(children);
        if (scratch.Length < children.Count)
            scratch = new ReadOnlyMemory<float>[children.Count];
        for (var index = 0; index < children.Count; index++)
        {
            var array = children[index];
            ArgumentNullException.ThrowIfNull(array);
            scratch[index] = array;
        }

        return scratch.AsSpan(0, children.Count);
    }

    private static void ValidatePairGridInputs(
        ReadOnlySpan<ReadOnlyMemory<float>> leftChildren,
        ReadOnlySpan<ReadOnlyMemory<float>> rightChildren,
        int rowCount,
        int pairCount,
        int cutoffsLength,
        int sidesLength,
        ReadOnlySpan<Memory<ulong>> outputFireBits,
        int fireCountsLength,
        int requiredWords)
    {
        if (cutoffsLength < pairCount || sidesLength < pairCount || outputFireBits.Length < pairCount || fireCountsLength < pairCount)
            throw new ArgumentException("Cutoff, side, fire-bits, and fire-count spans must cover all pairs.", nameof(outputFireBits));

        for (var index = 0; index < leftChildren.Length; index++)
        {
            if (leftChildren[index].Length < rowCount)
                throw new ArgumentException($"Left child {index} has fewer than {rowCount} rows.", nameof(leftChildren));
        }

        for (var index = 0; index < rightChildren.Length; index++)
        {
            if (rightChildren[index].Length < rowCount)
                throw new ArgumentException($"Right child {index} has fewer than {rowCount} rows.", nameof(rightChildren));
        }

        for (var index = 0; index < pairCount; index++)
        {
            if (outputFireBits[index].Length < requiredWords)
                throw new ArgumentException($"Output fire-bits buffer {index} is too short for rowCount.", nameof(outputFireBits));
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void ComputeChildFiniteMasks(ReadOnlySpan<ReadOnlyMemory<float>> children, int tileStart, int tileLength, ulong[] masks)
    {
        var fullWords = tileLength / BitsPerWord;
        var tailRows = tileLength - (fullWords * BitsPerWord);
        var lanes = Vector256<float>.Count;

        for (var childIndex = 0; childIndex < children.Length; childIndex++)
        {
            var span = children[childIndex].Span.Slice(tileStart, tileLength);
            var maskBase = childIndex * TileWords;
            var wordIdx = 0;

            if (Vector256.IsHardwareAccelerated && fullWords > 0)
            {
                fixed (float* pSrc = span)
                {
                    for (; wordIdx < fullWords; wordIdx++)
                    {
                        var rowOff = wordIdx * BitsPerWord;
                        var word = 0UL;
                        for (var chunk = 0; chunk < lanes; chunk++)
                        {
                            var finite = MathBlockBatchRowKernels.FiniteMask(Vector256.Load(pSrc + rowOff + (chunk * lanes)));
                            word |= (ulong)Vector256.ExtractMostSignificantBits(Vector256.AsSingle(finite)) << (chunk * lanes);
                        }

                        masks[maskBase + wordIdx] = word;
                    }
                }
            }
            else
            {
                for (; wordIdx < fullWords; wordIdx++)
                {
                    var rowOff = wordIdx * BitsPerWord;
                    var word = 0UL;
                    for (var bit = 0; bit < BitsPerWord; bit++)
                    {
                        if (float.IsFinite(span[rowOff + bit]))
                            word |= 1UL << bit;
                    }

                    masks[maskBase + wordIdx] = word;
                }
            }

            if (tailRows > 0)
            {
                var rowOff = fullWords * BitsPerWord;
                var word = 0UL;
                for (var bit = 0; bit < tailRows; bit++)
                {
                    if (float.IsFinite(span[rowOff + bit]))
                        word |= 1UL << bit;
                }

                masks[maskBase + fullWords] = word;
            }
        }
    }

    private static int EvaluatePairTile(
        MathBlockSharedPairOperation operation,
        MathBlockBatchComparisonSide side,
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        ReadOnlySpan<ulong> leftMask,
        ReadOnlySpan<ulong> rightMask,
        float cutoff,
        Span<ulong> outputWords)
    {
        var hits = 0;
        if (!float.IsFinite(cutoff))
        {
            var words = RequiredBitsetWords(left.Length);
            outputWords[..words].Clear();
        }
        else
        {
            hits = operation switch
            {
                MathBlockSharedPairOperation.Add => DispatchSide<AddPairOp>(side, left, right, leftMask, rightMask, cutoff, outputWords),
                MathBlockSharedPairOperation.Subtract => DispatchSide<SubtractPairOp>(side, left, right, leftMask, rightMask, cutoff, outputWords),
                MathBlockSharedPairOperation.Multiply => DispatchSide<MultiplyPairOp>(side, left, right, leftMask, rightMask, cutoff, outputWords),
                MathBlockSharedPairOperation.Divide => DispatchSide<DividePairOp>(side, left, right, leftMask, rightMask, cutoff, outputWords),
                MathBlockSharedPairOperation.Minimum => DispatchSide<MinimumPairOp>(side, left, right, leftMask, rightMask, cutoff, outputWords),
                MathBlockSharedPairOperation.Maximum => DispatchSide<MaximumPairOp>(side, left, right, leftMask, rightMask, cutoff, outputWords),
                MathBlockSharedPairOperation.GreaterThan => DispatchSide<GreaterThanPairOp>(side, left, right, leftMask, rightMask, cutoff, outputWords),
                MathBlockSharedPairOperation.LessThan => DispatchSide<LessThanPairOp>(side, left, right, leftMask, rightMask, cutoff, outputWords),
                MathBlockSharedPairOperation.Equal => DispatchSide<EqualPairOp>(side, left, right, leftMask, rightMask, cutoff, outputWords),
                _ => throw new ArgumentOutOfRangeException(nameof(operation), $"Unknown shared-pair operation '{operation}'.")
            };
        }

        return hits;
    }

    private static int DispatchSide<TOp>(
        MathBlockBatchComparisonSide side,
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        ReadOnlySpan<ulong> leftMask,
        ReadOnlySpan<ulong> rightMask,
        float cutoff,
        Span<ulong> outputWords)
        where TOp : struct, IPairOp => side switch
        {
            MathBlockBatchComparisonSide.GreaterOrEqual => EvaluatePairTileCore<TOp, GeSide>(left, right, leftMask, rightMask, cutoff, outputWords),
            MathBlockBatchComparisonSide.GreaterThan => EvaluatePairTileCore<TOp, GtSide>(left, right, leftMask, rightMask, cutoff, outputWords),
            MathBlockBatchComparisonSide.LessOrEqual => EvaluatePairTileCore<TOp, LeSide>(left, right, leftMask, rightMask, cutoff, outputWords),
            MathBlockBatchComparisonSide.LessThan => EvaluatePairTileCore<TOp, LtSide>(left, right, leftMask, rightMask, cutoff, outputWords),
            _ => throw new ArgumentOutOfRangeException(nameof(side), $"Unknown comparison side '{side}'.")
        };

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int EvaluatePairTileCore<TOp, TSide>(
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        ReadOnlySpan<ulong> leftMask,
        ReadOnlySpan<ulong> rightMask,
        float cutoff,
        Span<ulong> outputWords)
        where TOp : struct, IPairOp
        where TSide : struct, IPairSide
    {
        var fullWords = left.Length / BitsPerWord;
        var tailRows = left.Length - (fullWords * BitsPerWord);
        var lanes = Vector256<float>.Count;
        var hits = 0;

        if (Vector256.IsHardwareAccelerated && fullWords > 0)
        {
            var cutoffVec = Vector256.Create(cutoff);
            var expMask = Vector256.Create(MathBlockBatchRowKernels.ExponentMask);
            fixed (float* pLeft = left)
            fixed (float* pRight = right)
            fixed (ulong* pLMask = leftMask)
            fixed (ulong* pRMask = rightMask)
            fixed (ulong* pOut = outputWords)
            {
                for (var wordIdx = 0; wordIdx < fullWords; wordIdx++)
                {
                    var rowBase = wordIdx * BitsPerWord;
                    var word = 0UL;
                    for (var chunk = 0; chunk < lanes; chunk++)
                    {
                        var off = rowBase + (chunk * lanes);
                        var r = TOp.ApplyVector(Vector256.Load(pLeft + off), Vector256.Load(pRight + off));
                        var finiteR = ~Vector256.Equals(Vector256.AsUInt32(r) & expMask, expMask);
                        var fire = TSide.CompareVector(r, cutoffVec) & Vector256.AsSingle(finiteR);
                        word |= (ulong)Vector256.ExtractMostSignificantBits(fire) << (chunk * lanes);
                    }

                    word &= pLMask[wordIdx] & pRMask[wordIdx];
                    pOut[wordIdx] = word;
                    hits += BitOperations.PopCount(word);
                }
            }
        }
        else
        {
            hits += EvaluatePairTileScalarWords<TOp, TSide>(left, right, leftMask, rightMask, cutoff, fullWords, outputWords);
        }

        if (tailRows > 0)
            hits += EvaluatePairTileTailWord<TOp, TSide>(left, right, leftMask, rightMask, cutoff, fullWords, tailRows, outputWords);

        return hits;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int EvaluatePairTileScalarWords<TOp, TSide>(
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        ReadOnlySpan<ulong> leftMask,
        ReadOnlySpan<ulong> rightMask,
        float cutoff,
        int fullWords,
        Span<ulong> outputWords)
        where TOp : struct, IPairOp
        where TSide : struct, IPairSide
    {
        var hits = 0;
        for (var wordIdx = 0; wordIdx < fullWords; wordIdx++)
        {
            var rowBase = wordIdx * BitsPerWord;
            var word = 0UL;
            for (var bit = 0; bit < BitsPerWord; bit++)
            {
                var r = TOp.ApplyScalar(left[rowBase + bit], right[rowBase + bit]);
                if (float.IsFinite(r) && TSide.CompareScalar(r, cutoff))
                    word |= 1UL << bit;
            }

            word &= leftMask[wordIdx] & rightMask[wordIdx];
            outputWords[wordIdx] = word;
            hits += BitOperations.PopCount(word);
        }

        return hits;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static int EvaluatePairTileTailWord<TOp, TSide>(
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        ReadOnlySpan<ulong> leftMask,
        ReadOnlySpan<ulong> rightMask,
        float cutoff,
        int fullWords,
        int tailRows,
        Span<ulong> outputWords)
        where TOp : struct, IPairOp
        where TSide : struct, IPairSide
    {
        var rowBase = fullWords * BitsPerWord;
        var word = 0UL;
        for (var bit = 0; bit < tailRows; bit++)
        {
            var r = TOp.ApplyScalar(left[rowBase + bit], right[rowBase + bit]);
            if (float.IsFinite(r) && TSide.CompareScalar(r, cutoff))
                word |= 1UL << bit;
        }

        word &= leftMask[fullWords] & rightMask[fullWords];
        outputWords[fullWords] = word;
        return BitOperations.PopCount(word);
    }

    private interface IPairOp
    {
        static abstract Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b);
        static abstract float ApplyScalar(float a, float b);
    }

    private interface IPairSide
    {
        static abstract Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff);
        static abstract bool CompareScalar(float value, float cutoff);
    }

    private readonly struct AddPairOp : IPairOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => a + b;
        public static float ApplyScalar(float a, float b) => a + b;
    }

    private readonly struct SubtractPairOp : IPairOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => a - b;
        public static float ApplyScalar(float a, float b) => a - b;
    }

    private readonly struct MultiplyPairOp : IPairOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => a * b;
        public static float ApplyScalar(float a, float b) => a * b;
    }

    private readonly struct DividePairOp : IPairOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => a / b;
        public static float ApplyScalar(float a, float b) => a / b;
    }

    private readonly struct MinimumPairOp : IPairOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b)
        {
            var tie = Vector256.AsSingle(Vector256.AsUInt32(a) | Vector256.AsUInt32(b));
            return Vector256.ConditionalSelect(
                Vector256.LessThan(a, b),
                a,
                Vector256.ConditionalSelect(Vector256.GreaterThan(a, b), b, tie));
        }

        public static float ApplyScalar(float a, float b) => Math.Min(a, b);
    }

    private readonly struct MaximumPairOp : IPairOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b)
        {
            var tie = Vector256.AsSingle(Vector256.AsUInt32(a) & Vector256.AsUInt32(b));
            return Vector256.ConditionalSelect(
                Vector256.GreaterThan(a, b),
                a,
                Vector256.ConditionalSelect(Vector256.LessThan(a, b), b, tie));
        }

        public static float ApplyScalar(float a, float b) => Math.Max(a, b);
    }

    private readonly struct GreaterThanPairOp : IPairOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) =>
            Vector256.ConditionalSelect(Vector256.GreaterThan(a, b), Vector256.Create(MathBlockBounds.UnitMaximum), Vector256<float>.Zero);
        public static float ApplyScalar(float a, float b) => a > b ? MathBlockBounds.UnitMaximum : 0f;
    }

    private readonly struct LessThanPairOp : IPairOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) =>
            Vector256.ConditionalSelect(Vector256.LessThan(a, b), Vector256.Create(MathBlockBounds.UnitMaximum), Vector256<float>.Zero);
        public static float ApplyScalar(float a, float b) => a < b ? MathBlockBounds.UnitMaximum : 0f;
    }

    private readonly struct EqualPairOp : IPairOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) =>
            Vector256.ConditionalSelect(Vector256.Equals(a, b), Vector256.Create(MathBlockBounds.UnitMaximum), Vector256<float>.Zero);
        public static float ApplyScalar(float a, float b) => a == b ? MathBlockBounds.UnitMaximum : 0f;
    }

    private readonly struct GeSide : IPairSide
    {
        public static Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff) =>
            Vector256.GreaterThanOrEqual(value, cutoff);
        public static bool CompareScalar(float value, float cutoff) => value >= cutoff;
    }

    private readonly struct GtSide : IPairSide
    {
        public static Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff) =>
            Vector256.GreaterThan(value, cutoff);
        public static bool CompareScalar(float value, float cutoff) => value > cutoff;
    }

    private readonly struct LeSide : IPairSide
    {
        public static Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff) =>
            Vector256.LessThanOrEqual(value, cutoff);
        public static bool CompareScalar(float value, float cutoff) => value <= cutoff;
    }

    private readonly struct LtSide : IPairSide
    {
        public static Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff) =>
            Vector256.LessThan(value, cutoff);
        public static bool CompareScalar(float value, float cutoff) => value < cutoff;
    }
}
