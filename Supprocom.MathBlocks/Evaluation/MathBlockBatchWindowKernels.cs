using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// Bit-identical SIMD sliding window kernels for MathBlockBatchEvaluator.
// Eight or sixteen consecutive output rows are accumulated side-by-side in Vector256<float>
// using the exact same operation order as the CPU/CUDA definitions, so every finite row is
// bit-identical while running 8x-16x faster with zero heap allocations.
internal static unsafe class MathBlockBatchWindowKernels
{
    private static readonly float Half = MathBlockBounds.UnitMaximum / MathBlockSampleSizes.Pair;
    private static readonly float Quarter = MathBlockBounds.UnitMaximum / MathBlockSampleSizes.CubicCoefficients;
    private static readonly float UnitScaleLow = MathBlockScale.ScaleByPowerOfTwo(MathBlockBounds.UnitMaximum, MathBlockScale.LowExponent);
    private static readonly float UnitScaleHigh = MathBlockScale.ScaleByPowerOfTwo(MathBlockBounds.UnitMaximum, MathBlockScale.HighExponent);
    private static readonly float WeightedScaleHigh = MathBlockScale.ScaleByPowerOfTwo(MathBlockBounds.UnitMaximum, MathBlockScale.WeightedHighExponent);
    private static readonly float PairMeanHigh = MathBlockScale.ScaleByPowerOfTwo(
        MathBlockBounds.UnitMaximum,
        MathBlockScale.HighExponent * MathBlockSampleSizes.Pair * MathBlockSampleSizes.Triangle);
    private static readonly float SmallestFactor = MathBlockScale.ScaleByPowerOfTwo(
        MathBlockBounds.UnitMaximum,
        -(MathBlockSampleSizes.Pair * MathBlockSampleSizes.Triangle * MathBlockSampleSizes.Triangle * MathBlockSampleSizes.Triangle));

    internal static void Execute(
        MathBlockBatchOpCode opCode,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        int count,
        int width,
        float parameter,
        float secondaryParameter,
        Span<float> dst,
        ref float[] spearmanRing,
        ref int[] spearmanRanks)
    {
        if (width > count)
        {
            dst[..count].Fill(MathBlockBatchRowKernels.QuietNaN);
        }
        else if (!TryExecuteReductionWindow(opCode, first, second, count, width, dst)
            && !TryExecuteOrderOrAccurateWindow(opCode, first, second, count, width, parameter, dst, ref spearmanRing, ref spearmanRanks))
        {
            ExecuteAuxiliaryWindow(opCode, first, count, width, parameter, secondaryParameter, dst);
        }
    }

    private static bool TryExecuteReductionWindow(
        MathBlockBatchOpCode opCode,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        int count,
        int width,
        Span<float> dst)
    {
        switch (opCode)
        {
            case MathBlockBatchOpCode.WindowSum:
                RunSumOrMean(first, count, width, divideByWidth: false, dst);
                return true;
            case MathBlockBatchOpCode.WindowMean:
                RunSumOrMean(first, count, width, divideByWidth: true, dst);
                return true;
            case MathBlockBatchOpCode.WindowPopulationVariance:
                RunVarianceOrStd(first, count, width, sample: false, squareRoot: false, dst);
                return true;
            case MathBlockBatchOpCode.WindowSampleVariance:
                RunVarianceOrStd(first, count, width, sample: true, squareRoot: false, dst);
                return true;
            case MathBlockBatchOpCode.WindowPopulationStandardDeviation:
                RunVarianceOrStd(first, count, width, sample: false, squareRoot: true, dst);
                return true;
            case MathBlockBatchOpCode.WindowSampleStandardDeviation:
                RunVarianceOrStd(first, count, width, sample: true, squareRoot: true, dst);
                return true;
            case MathBlockBatchOpCode.WindowMinimum:
                RunExtreme(first, count, width, maximum: false, position: false, dst);
                return true;
            case MathBlockBatchOpCode.WindowMaximum:
                RunExtreme(first, count, width, maximum: true, position: false, dst);
                return true;
            case MathBlockBatchOpCode.WindowArgMinimum:
                RunExtreme(first, count, width, maximum: false, position: true, dst);
                return true;
            case MathBlockBatchOpCode.WindowArgMaximum:
                RunExtreme(first, count, width, maximum: true, position: true, dst);
                return true;
            case MathBlockBatchOpCode.WindowPearsonCorrelation:
            case MathBlockBatchOpCode.WindowLinearRSquared:
            case MathBlockBatchOpCode.WindowPopulationCovariance:
            case MathBlockBatchOpCode.WindowSampleCovariance:
            case MathBlockBatchOpCode.WindowLinearSlope:
            case MathBlockBatchOpCode.WindowLinearIntercept:
                RunPairMoment(opCode, first, second, count, width, dst);
                return true;
            case MathBlockBatchOpCode.WindowWeightedMean:
                RunWeighted(first, second, count, width, variance: false, dst);
                return true;
            case MathBlockBatchOpCode.WindowWeightedPopulationVariance:
                RunWeighted(first, second, count, width, variance: true, dst);
                return true;
            default:
                return false;
        }
    }

    private static bool TryExecuteOrderOrAccurateWindow(
        MathBlockBatchOpCode opCode,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        int count,
        int width,
        float parameter,
        Span<float> dst,
        ref float[] spearmanRing,
        ref int[] spearmanRanks)
    {
        switch (opCode)
        {
            case MathBlockBatchOpCode.WindowMedian:
                RunOrderStatistic(MathBlockOrderStatistic.Quantile, first, count, width, Half, dst);
                return true;
            case MathBlockBatchOpCode.WindowQuantile:
                RunOrderStatistic(MathBlockOrderStatistic.Quantile, first, count, width, parameter, dst);
                return true;
            case MathBlockBatchOpCode.WindowInterquartileRange:
                RunOrderStatistic(MathBlockOrderStatistic.InterquartileRange, first, count, width, Half, dst);
                return true;
            case MathBlockBatchOpCode.WindowMedianAbsoluteDeviation:
                RunOrderStatistic(MathBlockOrderStatistic.MedianAbsoluteDeviation, first, count, width, Half, dst);
                return true;
            case MathBlockBatchOpCode.WindowPseudomedian:
                RunOrderStatistic(MathBlockOrderStatistic.Pseudomedian, first, count, width, Half, dst);
                return true;
            case MathBlockBatchOpCode.WindowRank:
                RunOrderStatistic(MathBlockOrderStatistic.Rank, first, count, width, Half, dst);
                return true;
            case MathBlockBatchOpCode.WindowSpearmanCorrelation:
                RunSpearman(first, second, count, width, dst, ref spearmanRing, ref spearmanRanks);
                return true;
            case MathBlockBatchOpCode.WindowDistanceCorrelation:
                RunDistanceCorrelation(first, second, count, width, dst);
                return true;
            case MathBlockBatchOpCode.WindowTheilSenSlope:
                RunTheilSen(first, second, count, width, dst);
                return true;
            case MathBlockBatchOpCode.WindowAccurateSum:
                RunAccurate(first, count, width, MathBlockWindowAccurateStatistic.Sum, dst);
                return true;
            case MathBlockBatchOpCode.WindowAccurateMean:
                RunAccurate(first, count, width, MathBlockWindowAccurateStatistic.Mean, dst);
                return true;
            case MathBlockBatchOpCode.WindowAccuratePopulationVariance:
                RunAccurate(first, count, width, MathBlockWindowAccurateStatistic.PopulationVariance, dst);
                return true;
            case MathBlockBatchOpCode.WindowAccurateSampleVariance:
                RunAccurate(first, count, width, MathBlockWindowAccurateStatistic.SampleVariance, dst);
                return true;
            case MathBlockBatchOpCode.WindowAccuratePopulationStandardDeviation:
                RunAccurate(first, count, width, MathBlockWindowAccurateStatistic.PopulationStandardDeviation, dst);
                return true;
            case MathBlockBatchOpCode.WindowAccurateSampleStandardDeviation:
                RunAccurate(first, count, width, MathBlockWindowAccurateStatistic.SampleStandardDeviation, dst);
                return true;
            default:
                return false;
        }
    }

    private static void ExecuteAuxiliaryWindow(
        MathBlockBatchOpCode opCode,
        ReadOnlySpan<float> first,
        int count,
        int width,
        float parameter,
        float secondaryParameter,
        Span<float> dst)
    {
        switch (opCode)
        {
            case MathBlockBatchOpCode.WindowL1Norm:
                RunUnarySlice<L1NormSliceOp>(first, count, width, dst);
                break;
            case MathBlockBatchOpCode.WindowL2Norm:
                RunUnarySlice<L2NormSliceOp>(first, count, width, dst);
                break;
            case MathBlockBatchOpCode.WindowRootMeanSquare:
                RunUnarySlice<RootMeanSquareSliceOp>(first, count, width, dst);
                break;
            case MathBlockBatchOpCode.WindowStandardize:
                RunStandardize(first, count, width, dst);
                break;
            case MathBlockBatchOpCode.WindowAutocorrelation:
                RunAutocorrelation(first, count, width, parameter, dst);
                break;
            case MathBlockBatchOpCode.WindowGeometricMean:
                RunGeometricMean(first, count, width, dst);
                break;
            case MathBlockBatchOpCode.WindowTotalVariation:
                RunPathVariation(first, count, width, quadratic: false, dst);
                break;
            case MathBlockBatchOpCode.WindowQuadraticVariation:
                RunPathVariation(first, count, width, quadratic: true, dst);
                break;
            case MathBlockBatchOpCode.WindowMaximumDecline:
                RunUnarySlice<MaximumDeclineSliceOp>(first, count, width, dst);
                break;
            case MathBlockBatchOpCode.WindowTurningPointCount:
                RunUnarySlice<TurningPointCountSliceOp>(first, count, width, dst);
                break;
            case MathBlockBatchOpCode.WindowZeroCrossingCount:
                RunUnarySlice<ZeroCrossingCountSliceOp>(first, count, width, dst);
                break;
            case MathBlockBatchOpCode.WindowFirstPassageIndex:
                RunFirstPassageIndex(first, count, width, parameter, secondaryParameter > 0f, dst);
                break;
            default:
                throw new ArgumentOutOfRangeException(nameof(opCode), $"OpCode '{opCode}' is not a window operation.");
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void InvalidateNonFiniteWindows(ReadOnlySpan<float> series, int count, int width, Span<float> dst)
    {
        if (!MathBlockSimd.AllFinite(series[..count]))
        {
            var quietNaN = MathBlockBatchRowKernels.QuietNaN;
            var firstFull = width - MathBlockSampleSizes.Single;
            var nonFiniteInWindow = 0;
            for (var row = 0; row < count; row++)
            {
                if (!float.IsFinite(series[row]))
                    nonFiniteInWindow++;
                if (row >= width && !float.IsFinite(series[row - width]))
                    nonFiniteInWindow--;
                if (row >= firstFull && nonFiniteInWindow > 0)
                    dst[row] = quietNaN;
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunSumOrMean(ReadOnlySpan<float> src, int count, int width, bool divideByWidth, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        dst[..firstFull].Fill(quietNaN);

        var row = firstFull;
        if (Vector256.IsHardwareAccelerated)
        {
            fixed (float* pSrc = src)
            fixed (float* pDst = dst)
                row = RunSumOrMeanVector(pSrc, pDst, row, count, width, firstFull, divideByWidth);
        }

        for (; row < count; row++)
        {
            var total = MathBlockVectorMath.SumSpan(src.Slice(row - firstFull, width));
            var value = divideByWidth ? total / width : total;
            dst[row] = float.IsFinite(value) ? value : quietNaN;
        }

        InvalidateNonFiniteWindows(src, count, width, dst);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int RunSumOrMeanVector(float* pSrc, float* pDst, int row, int count, int width, int firstFull, bool divideByWidth)
    {
        var lanes = Vector256<float>.Count;
        var doubleLanes = lanes * MathBlockSampleSizes.Pair;
        var widthVec = Vector256.Create((float)width);
        var limit16 = count - doubleLanes;
        for (; row <= limit16; row += doubleLanes)
        {
            var baseIdx = row - firstFull;
            var sum0 = Vector256<float>.Zero;
            var corr0 = Vector256<float>.Zero;
            var sum1 = Vector256<float>.Zero;
            var corr1 = Vector256<float>.Zero;
            for (var k = 0; k < width; k++)
            {
                var v0 = Vector256.Load(pSrc + baseIdx + k);
                var v1 = Vector256.Load(pSrc + baseIdx + lanes + k);
                var next0 = sum0 + v0;
                var next1 = sum1 + v1;
                var cmp0 = Vector256.GreaterThanOrEqual(Vector256.Abs(sum0), Vector256.Abs(v0));
                var cmp1 = Vector256.GreaterThanOrEqual(Vector256.Abs(sum1), Vector256.Abs(v1));
                corr0 += Vector256.ConditionalSelect(cmp0, (sum0 - next0) + v0, (v0 - next0) + sum0);
                corr1 += Vector256.ConditionalSelect(cmp1, (sum1 - next1) + v1, (v1 - next1) + sum1);
                sum0 = next0;
                sum1 = next1;
            }

            var r0 = divideByWidth ? (sum0 + corr0) / widthVec : sum0 + corr0;
            var r1 = divideByWidth ? (sum1 + corr1) / widthVec : sum1 + corr1;
            Vector256.Store(MathBlockBatchRowKernels.SelectFinite(MathBlockBatchRowKernels.FiniteMask(r0), r0), pDst + row);
            Vector256.Store(MathBlockBatchRowKernels.SelectFinite(MathBlockBatchRowKernels.FiniteMask(r1), r1), pDst + row + lanes);
        }

        var limit8 = count - lanes;
        for (; row <= limit8; row += lanes)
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

            var r = divideByWidth ? (sum + corr) / widthVec : sum + corr;
            Vector256.Store(MathBlockBatchRowKernels.SelectFinite(MathBlockBatchRowKernels.FiniteMask(r), r), pDst + row);
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunVarianceOrStd(ReadOnlySpan<float> src, int count, int width, bool sample, bool squareRoot, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        if (sample && width <= MathBlockSampleSizes.Single)
        {
            dst[..count].Fill(quietNaN);
        }
        else
        {
            dst[..firstFull].Fill(quietNaN);
            var row = firstFull;
            fixed (float* pSrc = src)
            fixed (float* pDst = dst)
            {
                if (Vector256.IsHardwareAccelerated)
                    row = RunVarianceVector(pSrc, pDst, row, count, width, firstFull, sample, squareRoot);

                for (; row < count; row++)
                {
                    var r = ScalarVarianceOrStd(pSrc + row - firstFull, width, sample, squareRoot);
                    pDst[row] = float.IsFinite(r) ? r : quietNaN;
                }
            }

            InvalidateNonFiniteWindows(src, count, width, dst);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int RunVarianceVector(float* pSrc, float* pDst, int row, int count, int width, int firstFull, bool sample, bool squareRoot)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var lanes = Vector256<float>.Count;
        var allLanesMask = (1u << lanes) - 1u;
        var widthVec = Vector256.Create((float)width);
        var denomVec = Vector256.Create((float)firstFull);
        var lowVec = Vector256.Create(UnitScaleLow);
        var highVec = Vector256.Create(UnitScaleHigh);
        var limit = count - lanes;
        for (; row <= limit; row += lanes)
        {
            var baseIdx = row - firstFull;
            var largest = Vector256<float>.Zero;
            var sum = Vector256<float>.Zero;
            var corr = Vector256<float>.Zero;
            for (var k = 0; k < width; k++)
            {
                var v = Vector256.Load(pSrc + baseIdx + k);
                var mag = Vector256.Abs(v);
                largest = Vector256.ConditionalSelect(Vector256.GreaterThan(mag, largest), mag, largest);
                var next = sum + v;
                var cmp = Vector256.GreaterThanOrEqual(Vector256.Abs(sum), mag);
                corr += Vector256.ConditionalSelect(cmp, (sum - next) + v, (v - next) + sum);
                sum = next;
            }

            var total = sum + corr;
            var unitScale = Vector256.GreaterThanOrEqual(largest, lowVec) & Vector256.LessThan(largest, highVec);
            var fastOk = unitScale & Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(total));
            if (Vector256.ExtractMostSignificantBits(fastOk) == allLanesMask)
            {
                var mean = total / widthVec;
                var sq = Vector256<float>.Zero;
                for (var k = 0; k < width; k++)
                {
                    var diff = Vector256.Load(pSrc + baseIdx + k) - mean;
                    sq += diff * diff;
                }

                var value = sq / widthVec;
                if (sample)
                    value = (value * widthVec) / denomVec;
                if (squareRoot)
                    value = Vector256.Sqrt(value);
                Vector256.Store(MathBlockBatchRowKernels.SelectFinite(MathBlockBatchRowKernels.FiniteMask(value), value), pDst + row);
            }
            else
            {
                for (var lane = 0; lane < lanes; lane++)
                {
                    var r = ScalarVarianceOrStd(pSrc + baseIdx + lane, width, sample, squareRoot);
                    pDst[row + lane] = float.IsFinite(r) ? r : quietNaN;
                }
            }
        }

        return row;
    }

    private static float ScalarVarianceOrStd(float* x, int width, bool sample, bool squareRoot)
    {
        float largest;
        float smallest;
        float sum;
        MathBlockPairMoments.LargestAndSum(x, width, &largest, &smallest, &sum);
        var scale = MathBlockScale.Of(largest);
        var mean = (scale == MathBlockBounds.UnitMaximum ? sum : MathBlockScale.ScaledSum(x, width, scale)) / width;
        var scaledVar = MathBlockScale.ScaledVariance(x, width, scale, mean);
        if (sample)
        {
            var sampleVar = MathBlockStatistics.SampleVarianceFromPopulation(scaledVar, width);
            return squareRoot ? Math.Sqrt(sampleVar) / scale : sampleVar / scale / scale;
        }

        return squareRoot ? Math.Sqrt(scaledVar) / scale : scaledVar / scale / scale;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunExtreme(ReadOnlySpan<float> src, int count, int width, bool maximum, bool position, Span<float> dst)
    {
        MathBlockWindowSelection.RunExtreme(src, count, width, MathBlockBatchRowKernels.QuietNaN, maximum, position, dst, default);
        InvalidateNonFiniteWindows(src, count, width, dst);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunPairMoment(
        MathBlockBatchOpCode opCode,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        int count,
        int width,
        Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        if (opCode == MathBlockBatchOpCode.WindowSampleCovariance && width <= MathBlockSampleSizes.Single)
        {
            dst[..count].Fill(quietNaN);
        }
        else
        {
            dst[..firstFull].Fill(quietNaN);
            var row = firstFull;
            fixed (float* pX = first)
            fixed (float* pY = second)
            fixed (float* pDst = dst)
            {
                if (Vector256.IsHardwareAccelerated)
                    row = RunPairMomentVector(opCode, pX, pY, pDst, row, count, width, firstFull);

                for (; row < count; row++)
                {
                    var value = ScalarPairMoment(opCode, pX + row - firstFull, pY + row - firstFull, width);
                    pDst[row] = float.IsFinite(value) ? value : quietNaN;
                }
            }

            InvalidateNonFiniteWindows(first, count, width, dst);
            InvalidateNonFiniteWindows(second, count, width, dst);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int RunPairMomentVector(
        MathBlockBatchOpCode opCode,
        float* pX,
        float* pY,
        float* pDst,
        int row,
        int count,
        int width,
        int firstFull)
    {
        var lanes = Vector256<float>.Count;
        var limit = count - lanes;
        for (; row <= limit; row += lanes)
            RunPairMomentEightRows(opCode, pX, pY, pDst, row, row - firstFull, width);
        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunPairMomentEightRows(
        MathBlockBatchOpCode opCode,
        float* pX,
        float* pY,
        float* pDst,
        int row,
        int baseIdx,
        int width)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var lanes = Vector256<float>.Count;
        var allLanesMask = (1u << lanes) - 1u;
        var widthVec = Vector256.Create((float)width);
        var pairMeanHighVec = Vector256.Create(PairMeanHigh);
        var infVec = Vector256.Create(float.PositiveInfinity);

        PairFirstPassVector(pX + baseIdx, pY + baseIdx, width, infVec, out var xMost, out var yMost, out var xLeast, out var yLeast, out var xSum, out var ySum);

        var fastRange = Vector256.LessThan(xMost, pairMeanHighVec) & Vector256.LessThan(yMost, pairMeanHighVec)
            & Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(xSum) & MathBlockBatchRowKernels.FiniteMask(ySum));
        if (Vector256.ExtractMostSignificantBits(fastRange) != allLanesMask)
        {
            for (var lane = 0; lane < lanes; lane++)
            {
                var r = ScalarPairMoment(opCode, pX + baseIdx + lane, pY + baseIdx + lane, width);
                pDst[row + lane] = float.IsFinite(r) ? r : quietNaN;
            }
        }
        else
        {
            var xMean = xSum / widthVec;
            var yMean = ySum / widthVec;
            RunPairMomentSecondPassAndStore(
                opCode,
                pX + baseIdx,
                pY + baseIdx,
                pDst + row,
                width,
                widthVec,
                xMost,
                yMost,
                xLeast,
                yLeast,
                xSum,
                ySum,
                xMean,
                yMean);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunPairMomentSecondPassAndStore(
        MathBlockBatchOpCode opCode,
        float* pX,
        float* pY,
        float* pDst,
        int width,
        Vector256<float> widthVec,
        Vector256<float> xMost,
        Vector256<float> yMost,
        Vector256<float> xLeast,
        Vector256<float> yLeast,
        Vector256<float> xSum,
        Vector256<float> ySum,
        Vector256<float> xMean,
        Vector256<float> yMean)
    {
        var lanes = Vector256<float>.Count;
        var xLargestBuf = stackalloc float[lanes];
        var yLargestBuf = stackalloc float[lanes];
        var xSmallestBuf = stackalloc float[lanes];
        var ySmallestBuf = stackalloc float[lanes];
        var xSumBuf = stackalloc float[lanes];
        var ySumBuf = stackalloc float[lanes];
        var xMeanBuf = stackalloc float[lanes];
        var yMeanBuf = stackalloc float[lanes];
        var xScaleBuf = stackalloc float[lanes];
        var yScaleBuf = stackalloc float[lanes];
        var xPowerBuf = stackalloc int[lanes];
        var yPowerBuf = stackalloc int[lanes];
        Vector256.Store(xMost, xLargestBuf);
        Vector256.Store(yMost, yLargestBuf);
        Vector256.Store(xLeast, xSmallestBuf);
        Vector256.Store(yLeast, ySmallestBuf);
        Vector256.Store(xSum, xSumBuf);
        Vector256.Store(ySum, ySumBuf);
        Vector256.Store(xMean, xMeanBuf);
        Vector256.Store(yMean, yMeanBuf);
        PreparePairScales(lanes, xLargestBuf, yLargestBuf, xPowerBuf, yPowerBuf, xScaleBuf, yScaleBuf);

        PairSecondPassVector(
            pX,
            pY,
            width,
            xMean,
            yMean,
            Vector256.Load(xScaleBuf),
            Vector256.Load(yScaleBuf),
            out var products,
            out var xSquares,
            out var ySquares,
            out var lostMask);

        var sumsFinite = Vector256.ExtractMostSignificantBits(
            Vector256.AsSingle(
                MathBlockBatchRowKernels.FiniteMask(products)
                & MathBlockBatchRowKernels.FiniteMask(xSquares)
                & MathBlockBatchRowKernels.FiniteMask(ySquares)));
        var covBuf = stackalloc float[lanes];
        var xVarBuf = stackalloc float[lanes];
        var yVarBuf = stackalloc float[lanes];
        Vector256.Store(products / widthVec, covBuf);
        Vector256.Store(xSquares / widthVec, xVarBuf);
        Vector256.Store(ySquares / widthVec, yVarBuf);

        StorePairMomentLanes(
            opCode, pX, pY, pDst, width, lanes, lostMask, sumsFinite,
            xLargestBuf, yLargestBuf, xSmallestBuf, ySmallestBuf, xSumBuf, ySumBuf,
            xMeanBuf, yMeanBuf, xPowerBuf, yPowerBuf, xScaleBuf, yScaleBuf, covBuf, xVarBuf, yVarBuf);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void PreparePairScales(
        int lanes,
        float* xLargestBuf,
        float* yLargestBuf,
        int* xPowerBuf,
        int* yPowerBuf,
        float* xScaleBuf,
        float* yScaleBuf)
    {
        for (var lane = 0; lane < lanes; lane++)
        {
            var xp = MathBlockPairMoments.FramePower(xLargestBuf[lane]);
            var yp = MathBlockPairMoments.FramePower(yLargestBuf[lane]);
            xPowerBuf[lane] = xp;
            yPowerBuf[lane] = yp;
            xScaleBuf[lane] = MathBlockScale.ScaleByPowerOfTwo(MathBlockBounds.UnitMaximum, xp);
            yScaleBuf[lane] = MathBlockScale.ScaleByPowerOfTwo(MathBlockBounds.UnitMaximum, yp);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StorePairMomentLanes(
        MathBlockBatchOpCode opCode,
        float* pX,
        float* pY,
        float* pDst,
        int width,
        int lanes,
        uint lostMask,
        uint sumsFinite,
        float* xLargestBuf,
        float* yLargestBuf,
        float* xSmallestBuf,
        float* ySmallestBuf,
        float* xSumBuf,
        float* ySumBuf,
        float* xMeanBuf,
        float* yMeanBuf,
        int* xPowerBuf,
        int* yPowerBuf,
        float* xScaleBuf,
        float* yScaleBuf,
        float* covBuf,
        float* xVarBuf,
        float* yVarBuf)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        for (var lane = 0; lane < lanes; lane++)
        {
            var laneBit = 1u << lane;
            var secondPassOk = (lostMask & laneBit) == 0u
                && (sumsFinite & laneBit) != 0u
                && MathBlockPairMoments.MeanHolds(xSumBuf[lane], xMeanBuf[lane])
                && MathBlockPairMoments.MeanHolds(ySumBuf[lane], yMeanBuf[lane])
                && MathBlockPairMoments.ResultHolds(covBuf[lane], 0);
            var value = FinishPairMomentLane(
                opCode, pX + lane, pY + lane, width, secondPassOk,
                xLargestBuf[lane], yLargestBuf[lane], xSmallestBuf[lane], ySmallestBuf[lane],
                xMeanBuf[lane], yMeanBuf[lane], xPowerBuf[lane], yPowerBuf[lane],
                xScaleBuf[lane], yScaleBuf[lane], covBuf[lane], xVarBuf[lane], yVarBuf[lane]);
            pDst[lane] = float.IsFinite(value) ? value : quietNaN;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void PairFirstPassVector(
        float* pX,
        float* pY,
        int width,
        Vector256<float> infVec,
        out Vector256<float> xMost,
        out Vector256<float> yMost,
        out Vector256<float> xLeast,
        out Vector256<float> yLeast,
        out Vector256<float> xSum,
        out Vector256<float> ySum)
    {
        xMost = Vector256<float>.Zero;
        yMost = Vector256<float>.Zero;
        xLeast = infVec;
        yLeast = infVec;
        var xTotal = Vector256<float>.Zero;
        var xCorr = Vector256<float>.Zero;
        var yTotal = Vector256<float>.Zero;
        var yCorr = Vector256<float>.Zero;
        for (var k = 0; k < width; k++)
        {
            var vx = Vector256.Load(pX + k);
            var vy = Vector256.Load(pY + k);
            var mx = Vector256.Abs(vx);
            var my = Vector256.Abs(vy);
            xMost = Vector256.ConditionalSelect(Vector256.GreaterThan(mx, xMost), mx, xMost);
            yMost = Vector256.ConditionalSelect(Vector256.GreaterThan(my, yMost), my, yMost);
            xLeast = Vector256.ConditionalSelect(Vector256.LessThan(mx, xLeast) & ~Vector256.Equals(mx, Vector256<float>.Zero), mx, xLeast);
            yLeast = Vector256.ConditionalSelect(Vector256.LessThan(my, yLeast) & ~Vector256.Equals(my, Vector256<float>.Zero), my, yLeast);
            var nx = xTotal + vx;
            var ny = yTotal + vy;
            xCorr += Vector256.ConditionalSelect(Vector256.GreaterThanOrEqual(Vector256.Abs(xTotal), mx), (xTotal - nx) + vx, (vx - nx) + xTotal);
            yCorr += Vector256.ConditionalSelect(Vector256.GreaterThanOrEqual(Vector256.Abs(yTotal), my), (yTotal - ny) + vy, (vy - ny) + yTotal);
            xTotal = nx;
            yTotal = ny;
        }

        xSum = xTotal + xCorr;
        ySum = yTotal + yCorr;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void PairSecondPassVector(
        float* pX,
        float* pY,
        int width,
        Vector256<float> xMean,
        Vector256<float> yMean,
        Vector256<float> xScaleVec,
        Vector256<float> yScaleVec,
        out Vector256<float> products,
        out Vector256<float> xSquares,
        out Vector256<float> ySquares,
        out uint lostMask)
    {
        var smallestFactorVec = Vector256.Create(SmallestFactor);
        products = Vector256<float>.Zero;
        xSquares = Vector256<float>.Zero;
        ySquares = Vector256<float>.Zero;
        var lostVec = Vector256<float>.Zero;
        for (var k = 0; k < width; k++)
        {
            var xDev = Vector256.Load(pX + k) - xMean;
            var yDev = Vector256.Load(pY + k) - yMean;
            var dx = xDev * xScaleVec;
            var dy = yDev * yScaleVec;
            products += dx * dy;
            xSquares += dx * dx;
            ySquares += dy * dy;
            var xLost = ~Vector256.Equals(xDev, Vector256<float>.Zero) & Vector256.LessThan(Vector256.Abs(dx), smallestFactorVec);
            var yLost = ~Vector256.Equals(yDev, Vector256<float>.Zero) & Vector256.LessThan(Vector256.Abs(dy), smallestFactorVec);
            lostVec |= xLost | yLost;
        }

        lostMask = Vector256.ExtractMostSignificantBits(lostVec);
    }

    private static float FinishPairMomentLane(
        MathBlockBatchOpCode opCode,
        float* x,
        float* y,
        int width,
        bool holds,
        float xLargest,
        float yLargest,
        float xSmallest,
        float ySmallest,
        float xMean,
        float yMean,
        int xPower,
        int yPower,
        float xScale,
        float yScale,
        float cov,
        float xVar,
        float yVar)
    {
        if (holds)
        {
            switch (opCode)
            {
                case MathBlockBatchOpCode.WindowPopulationCovariance:
                    if (MathBlockPairMoments.ResultHolds(cov, -xPower - yPower))
                        return MathBlockScale.ScaleByPowerOfTwo(cov, -xPower - yPower);
                    break;
                case MathBlockBatchOpCode.WindowSampleCovariance:
                    if (MathBlockPairMoments.ResultHolds(cov, -xPower - yPower))
                        return MathBlockScale.ScaleByPowerOfTwo(cov, -xPower - yPower) * width / (width - MathBlockBounds.UnitMaximum);
                    break;
                case MathBlockBatchOpCode.WindowPearsonCorrelation:
                case MathBlockBatchOpCode.WindowLinearRSquared:
                    if (!IsLost(xSmallest, xScale) && !IsLost(ySmallest, yScale))
                    {
                        var corr = cov / (MathBlockSquareRoot.Of(xVar) * MathBlockSquareRoot.Of(yVar));
                        if (MathBlockPairMoments.CorrelationHolds(corr, cov, xVar, yVar, xLargest, yLargest, xPower, yPower))
                            return opCode == MathBlockBatchOpCode.WindowLinearRSquared ? corr * corr : corr;
                    }
                    break;
                case MathBlockBatchOpCode.WindowLinearSlope:
                    {
                        var quotient = cov / xVar;
                        var power = xPower - yPower;
                        if (MathBlockPairMoments.QuotientHolds(quotient, cov, xVar, xLargest, xPower, yPower)
                            && MathBlockPairMoments.ResultHolds(quotient, power))
                            return MathBlockScale.ScaleByPowerOfTwo(quotient, power);
                        break;
                    }
                case MathBlockBatchOpCode.WindowLinearIntercept:
                    {
                        var quotient = cov / xVar;
                        var scaledMean = MathBlockScale.ScaleByPowerOfTwo(xMean, xPower);
                        var product = quotient * scaledMean;
                        if (MathBlockPairMoments.QuotientHolds(quotient, cov, xVar, xLargest, xPower, yPower)
                            && MathBlockPairMoments.ProductHolds(product, quotient, scaledMean, xMean, cov, xLargest, xPower, yPower))
                            return yMean - MathBlockScale.ScaleByPowerOfTwo(product, -yPower);
                        break;
                    }
                default:
                    throw new ArgumentOutOfRangeException(nameof(opCode), $"Unexpected pair moment opCode '{opCode}'.");
            }
        }

        return ScalarPairMoment(opCode, x, y, width);
    }

    private static bool IsLost(float value, float scale) => value != 0f && Math.Abs(value * scale) < SmallestFactor;

    private static float ScalarPairMoment(MathBlockBatchOpCode opCode, float* x, float* y, int width) => opCode switch
    {
        MathBlockBatchOpCode.WindowPopulationCovariance => MathBlockPairMoments.Covariance(x, y, width),
        MathBlockBatchOpCode.WindowSampleCovariance => MathBlockPairMoments.Covariance(x, y, width) * width / (width - MathBlockBounds.UnitMaximum),
        MathBlockBatchOpCode.WindowPearsonCorrelation => MathBlockPairMoments.Correlation(x, y, width),
        MathBlockBatchOpCode.WindowLinearRSquared => Square(MathBlockPairMoments.Correlation(x, y, width)),
        MathBlockBatchOpCode.WindowLinearSlope => MathBlockPairMoments.Slope(x, y, width),
        MathBlockBatchOpCode.WindowLinearIntercept => MathBlockPairMoments.Intercept(x, y, width),
        _ => throw new ArgumentOutOfRangeException(nameof(opCode), $"Unexpected pair moment opCode '{opCode}'.")
    };

    private static float Square(float value) => value * value;

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunWeighted(ReadOnlySpan<float> values, ReadOnlySpan<float> weights, int count, int width, bool variance, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        dst[..firstFull].Fill(quietNaN);
        var row = firstFull;

        if (Vector256.IsHardwareAccelerated)
            row = RunWeightedVector(values, weights, row, count, width, firstFull, variance, dst);

        for (; row < count; row++)
        {
            var start = row - firstFull;
            var r = variance
                ? MathBlockStatistics.WeightedPopulationVarianceSpan(values.Slice(start, width), weights.Slice(start, width))
                : MathBlockStatistics.WeightedMeanSpan(values.Slice(start, width), weights.Slice(start, width));
            dst[row] = float.IsFinite(r) ? r : quietNaN;
        }

        InvalidateNonFiniteWindows(values, count, width, dst);
        InvalidateNonFiniteWindows(weights, count, width, dst);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int RunWeightedVector(
        ReadOnlySpan<float> values,
        ReadOnlySpan<float> weights,
        int row,
        int count,
        int width,
        int firstFull,
        bool variance,
        Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var lanes = Vector256<float>.Count;
        var allLanesMask = (1u << lanes) - 1u;
        var lowVec = Vector256.Create(UnitScaleLow);
        var highVec = Vector256.Create(WeightedScaleHigh);
        fixed (float* pVal = values)
        fixed (float* pW = weights)
        fixed (float* pDst = dst)
        {
            var limit = count - lanes;
            for (; row <= limit; row += lanes)
            {
                var baseIdx = row - firstFull;
                WeightedFirstPassVector(pVal + baseIdx, pW + baseIdx, width, out var maxVal, out var maxW, out var totalW, out var totalP);
                var unitVal = Vector256.GreaterThanOrEqual(maxVal, lowVec) & Vector256.LessThan(maxVal, highVec);
                var unitW = Vector256.GreaterThanOrEqual(maxW, lowVec) & Vector256.LessThan(maxW, highVec);
                var fastOk = unitVal & unitW & Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(totalW) & MathBlockBatchRowKernels.FiniteMask(totalP));

                if (Vector256.ExtractMostSignificantBits(fastOk) == allLanesMask)
                {
                    var mean = totalP / totalW;
                    var result = variance ? WeightedVarianceSecondPassVector(pVal + baseIdx, pW + baseIdx, width, mean, totalW) : mean;
                    Vector256.Store(MathBlockBatchRowKernels.SelectFinite(MathBlockBatchRowKernels.FiniteMask(result), result), pDst + row);
                }
                else
                {
                    for (var lane = 0; lane < lanes; lane++)
                    {
                        var start = baseIdx + lane;
                        var r = variance
                            ? MathBlockStatistics.WeightedPopulationVarianceSpan(values.Slice(start, width), weights.Slice(start, width))
                            : MathBlockStatistics.WeightedMeanSpan(values.Slice(start, width), weights.Slice(start, width));
                        pDst[row + lane] = float.IsFinite(r) ? r : quietNaN;
                    }
                }
            }
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void WeightedFirstPassVector(
        float* pVal,
        float* pW,
        int width,
        out Vector256<float> maxVal,
        out Vector256<float> maxW,
        out Vector256<float> totalW,
        out Vector256<float> totalP)
    {
        maxVal = Vector256<float>.Zero;
        maxW = Vector256<float>.Zero;
        var wSum = Vector256<float>.Zero;
        var wCorr = Vector256<float>.Zero;
        var pSum = Vector256<float>.Zero;
        var pCorr = Vector256<float>.Zero;
        for (var k = 0; k < width; k++)
        {
            var v = Vector256.Load(pVal + k);
            var w = Vector256.Load(pW + k);
            var nonZeroW = ~Vector256.Equals(w, Vector256<float>.Zero);
            var mv = Vector256.ConditionalSelect(nonZeroW, Vector256.Abs(v), Vector256<float>.Zero);
            var mw = Vector256.Abs(w);
            maxVal = Vector256.ConditionalSelect(Vector256.GreaterThan(mv, maxVal), mv, maxVal);
            maxW = Vector256.ConditionalSelect(Vector256.GreaterThan(mw, maxW), mw, maxW);
            var nw = wSum + w;
            wCorr += Vector256.ConditionalSelect(Vector256.GreaterThanOrEqual(Vector256.Abs(wSum), mw), (wSum - nw) + w, (w - nw) + wSum);
            wSum = nw;
            var prod = Vector256.ConditionalSelect(nonZeroW, v * w, Vector256<float>.Zero);
            var np = pSum + prod;
            pCorr += Vector256.ConditionalSelect(Vector256.GreaterThanOrEqual(Vector256.Abs(pSum), Vector256.Abs(prod)), (pSum - np) + prod, (prod - np) + pSum);
            pSum = np;
        }

        totalW = wSum + wCorr;
        totalP = pSum + pCorr;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<float> WeightedVarianceSecondPassVector(
        float* pVal,
        float* pW,
        int width,
        Vector256<float> mean,
        Vector256<float> totalW)
    {
        var num = Vector256<float>.Zero;
        for (var k = 0; k < width; k++)
        {
            var v = Vector256.Load(pVal + k);
            var w = Vector256.Load(pW + k);
            var diff = v - mean;
            num += Vector256.ConditionalSelect(~Vector256.Equals(w, Vector256<float>.Zero), (w * diff) * diff, Vector256<float>.Zero);
        }

        return num / totalW;
    }

    private static void RunOrderStatistic(int kind, ReadOnlySpan<float> src, int count, int width, float probability, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        if (kind == MathBlockOrderStatistic.Quantile && (probability < 0f || probability > MathBlockBounds.UnitMaximum || !float.IsFinite(probability)))
        {
            dst[..count].Fill(quietNaN);
        }
        else
        {
            MathBlockOrderRows.Window(kind, src, count, width, probability, quietNaN, dst, default);
            InvalidateNonFiniteWindows(src, count, width, dst);
        }
    }

    private static void RunAccurate(ReadOnlySpan<float> src, int count, int width, MathBlockWindowAccurateStatistic statistic, Span<float> dst)
    {
        fixed (float* pSrc = src)
        fixed (float* pDst = dst)
            MathBlockWindowAccurateSum.Run(pSrc, 0, count, width, (int)statistic, pDst, null);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunSpearman(
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        int count,
        int width,
        Span<float> dst,
        ref float[] ring,
        ref int[] ranks)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        dst[..firstFull].Fill(quietNaN);
        var lanes = Vector256<float>.Count;
        var slots = checked((width + lanes - MathBlockSampleSizes.Single) / lanes * lanes);
        var required = checked(MathBlockSampleSizes.Pair * slots);
        if (ring.Length < required)
            ring = new float[required];
        if (ranks.Length < required)
            ranks = new int[required];

        ring.AsSpan(0, required).Fill(float.NaN);
        ranks.AsSpan(0, required).Clear();

        var centerScalar = width + MathBlockSampleSizes.Single;
        var slot = 0;
        fixed (float* pRing = ring)
        fixed (int* pRanks = ranks)
        {
            var pX = pRing;
            var pY = pRing + slots;
            var pXR = pRanks;
            var pYR = pRanks + slots;
            for (var row = 0; row < count; row++)
            {
                var xOld = pX[slot];
                var yOld = pY[slot];
                var xNew = first[row];
                var yNew = second[row];
                pX[slot] = xNew;
                pY[slot] = yNew;

                SpearmanPass(pX, pY, pXR, pYR, slots, centerScalar, xNew, yNew, xOld, yOld,
                    out var xLess, out var xEqual, out var yLess, out var yEqual, out var xy, out var xx, out var yy);

                long xStale = pXR[slot] - centerScalar;
                long yStale = pYR[slot] - centerScalar;
                var xFresh = (MathBlockSampleSizes.Pair * xLess) + xEqual + MathBlockSampleSizes.Single;
                var yFresh = (MathBlockSampleSizes.Pair * yLess) + yEqual + MathBlockSampleSizes.Single;
                pXR[slot] = xFresh;
                pYR[slot] = yFresh;
                slot = slot + MathBlockSampleSizes.Single == width ? 0 : slot + MathBlockSampleSizes.Single;

                if (row >= firstFull)
                {
                    long xCentred = xFresh - centerScalar;
                    long yCentred = yFresh - centerScalar;
                    var covariance = (float)(xy - ((Int128)xStale * yStale) + ((Int128)xCentred * yCentred)) * Quarter / width;
                    var leftVariance = (float)(xx - ((Int128)xStale * xStale) + ((Int128)xCentred * xCentred)) * Quarter / width;
                    var rightVariance = (float)(yy - ((Int128)yStale * yStale) + ((Int128)yCentred * yCentred)) * Quarter / width;
                    var value = covariance / (Math.Sqrt(leftVariance) * Math.Sqrt(rightVariance));
                    dst[row] = float.IsFinite(value) ? value : quietNaN;
                }
            }
        }

        InvalidateNonFiniteWindows(first, count, width, dst);
        InvalidateNonFiniteWindows(second, count, width, dst);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void SpearmanPass(
        float* x,
        float* y,
        int* xRank,
        int* yRank,
        int slots,
        int center,
        float xEntering,
        float yEntering,
        float xLeaving,
        float yLeaving,
        out int xLess,
        out int xEqual,
        out int yLess,
        out int yEqual,
        out Int128 xySum,
        out Int128 xxSum,
        out Int128 yySum)
    {
        xLess = 0;
        xEqual = 0;
        yLess = 0;
        yEqual = 0;
        xySum = 0;
        xxSum = 0;
        yySum = 0;
        for (var index = 0; index < slots; index++)
        {
            var xv = x[index];
            var yv = y[index];
            var xr = xRank[index];
            var yr = yRank[index];
            if (xv < xEntering)
                xLess++;
            else if (xv == xEntering)
                xEqual++;
            xr += (MathBlockSampleSizes.Pair * (xEntering < xv ? MathBlockSampleSizes.Single : 0))
                + (xEntering == xv ? MathBlockSampleSizes.Single : 0)
                - (MathBlockSampleSizes.Pair * (xLeaving < xv ? MathBlockSampleSizes.Single : 0))
                - (xLeaving == xv ? MathBlockSampleSizes.Single : 0);
            xRank[index] = xr;

            if (yv < yEntering)
                yLess++;
            else if (yv == yEntering)
                yEqual++;
            yr += (MathBlockSampleSizes.Pair * (yEntering < yv ? MathBlockSampleSizes.Single : 0))
                + (yEntering == yv ? MathBlockSampleSizes.Single : 0)
                - (MathBlockSampleSizes.Pair * (yLeaving < yv ? MathBlockSampleSizes.Single : 0))
                - (yLeaving == yv ? MathBlockSampleSizes.Single : 0);
            yRank[index] = yr;

            if (!float.IsNaN(xv))
            {
                long xc = xr - center;
                long yc = yr - center;
                xySum += (Int128)xc * yc;
                xxSum += (Int128)xc * xc;
                yySum += (Int128)yc * yc;
            }
        }
    }

    private static void RunDistanceCorrelation(ReadOnlySpan<float> first, ReadOnlySpan<float> second, int count, int width, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        dst[..firstFull].Fill(quietNaN);
        fixed (float* pX = first)
        fixed (float* pY = second)
        {
            for (var end = firstFull; end < count; end++)
            {
                var start = end - firstFull;
                var value = MathBlockDistanceEstimate.Value(pX + start, pY + start, width);
                dst[end] = float.IsFinite(value) ? value : quietNaN;
            }
        }

        InvalidateNonFiniteWindows(first, count, width, dst);
        InvalidateNonFiniteWindows(second, count, width, dst);
    }

    private static void RunTheilSen(ReadOnlySpan<float> first, ReadOnlySpan<float> second, int count, int width, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        if (width < MathBlockSampleSizes.Pair)
        {
            dst[..count].Fill(quietNaN);
        }
        else
        {
            var firstFull = width - MathBlockSampleSizes.Single;
            dst[..firstFull].Fill(quietNaN);
            var held = stackalloc float[MathBlockTheilSen.FloatState];
            var tally = stackalloc int[MathBlockTheilSen.IntState];
            fixed (float* pX = first)
            fixed (float* pY = second)
            {
                for (var end = firstFull; end < count; end++)
                {
                    if (end == firstFull)
                        MathBlockTheilSen.Begin(pX, pY, end, width, held, tally);
                    else
                        MathBlockTheilSen.Advance(pX, pY, end, width, held, tally);
                    var result = 0f;
                    var computed = MathBlockTheilSen.Value(pX, pY, end, width, held, tally, &result);
                    dst[end] = computed && float.IsFinite(result) ? result : quietNaN;
                }
            }

            InvalidateNonFiniteWindows(first, count, width, dst);
            InvalidateNonFiniteWindows(second, count, width, dst);
        }
    }

    private static void RunUnarySlice<TOp>(ReadOnlySpan<float> src, int count, int width, Span<float> dst)
        where TOp : struct, IUnarySliceOp
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        dst[..firstFull].Fill(quietNaN);
        for (var end = firstFull; end < count; end++)
        {
            var value = TOp.Apply(src.Slice(end - firstFull, width));
            dst[end] = float.IsFinite(value) ? value : quietNaN;
        }

        InvalidateNonFiniteWindows(src, count, width, dst);
    }

    private static void RunStandardize(ReadOnlySpan<float> src, int count, int width, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        dst[..firstFull].Fill(quietNaN);
        fixed (float* pSrc = src)
        {
            for (var end = firstFull; end < count; end++)
            {
                var start = end - firstFull;
                var window = src.Slice(start, width);
                float largest;
                float smallest;
                float sum;
                MathBlockPairMoments.LargestAndSum(pSrc + start, width, &largest, &smallest, &sum);
                var scale = MathBlockScale.Of(largest);
                var mean = (scale == MathBlockBounds.UnitMaximum ? sum : MathBlockScale.ScaledSum(pSrc + start, width, scale)) / width;
                var variance = 0f;
                var maxNumerator = 0f;
                for (var index = 0; index < width; index++)
                {
                    var difference = window[index] * scale - mean;
                    variance += difference * difference;
                    var magnitude = Math.Abs(difference);
                    if (magnitude > maxNumerator)
                        maxNumerator = magnitude;
                }

                var checkedNumerator = float.IsNaN(variance) ? float.NaN : maxNumerator;
                var deviation = Math.Sqrt(variance / width);
                var last = (window[^MathBlockSampleSizes.Single] * scale - mean) / deviation;
                dst[end] = MathBlockVectorMath.StandardizedFinite(checkedNumerator, deviation) && float.IsFinite(last) ? last : quietNaN;
            }
        }

        InvalidateNonFiniteWindows(src, count, width, dst);
    }

    private static void RunAutocorrelation(ReadOnlySpan<float> src, int count, int width, float parameter, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        if (!(parameter == Math.Truncate(parameter) && parameter > 0f && parameter < width))
        {
            dst[..count].Fill(quietNaN);
        }
        else
        {
            var lag = (int)parameter;
            var firstFull = width - MathBlockSampleSizes.Single;
            var sliceLength = width - lag;
            dst[..firstFull].Fill(quietNaN);
            for (var end = firstFull; end < count; end++)
            {
                var start = end - firstFull;
                var value = MathBlockStatistics.PearsonCorrelationSpan(src.Slice(start, sliceLength), src.Slice(start + lag, sliceLength));
                dst[end] = float.IsFinite(value) ? value : quietNaN;
            }

            InvalidateNonFiniteWindows(src, count, width, dst);
        }
    }

    private static void RunGeometricMean(ReadOnlySpan<float> src, int count, int width, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        dst[..firstFull].Fill(quietNaN);
        var logs = MathBlockWindowScratch.Logarithms(width);
        for (var end = firstFull; end < count; end++)
        {
            var window = src.Slice(end - firstFull, width);
            var valid = true;
            for (var index = 0; index < width; index++)
            {
                var log = MathBlockScalar.NaturalLogarithm(window[index]);
                if (!float.IsFinite(log))
                {
                    valid = false;
                    break;
                }

                logs[index] = log;
            }

            if (valid)
            {
                var value = MathBlockScalar.Exponential(MathBlockVectorMath.SumSpan(logs) / width);
                dst[end] = float.IsFinite(value) ? value : quietNaN;
            }
            else
            {
                dst[end] = quietNaN;
            }
        }

        InvalidateNonFiniteWindows(src, count, width, dst);
    }

    private static void RunPathVariation(ReadOnlySpan<float> src, int count, int width, bool quadratic, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        var firstFull = width - MathBlockSampleSizes.Single;
        dst[..firstFull].Fill(quietNaN);
        for (var end = firstFull; end < count; end++)
        {
            var start = end - firstFull;
            var sum = 0f;
            for (var index = start + MathBlockSampleSizes.Single; index <= end; index++)
            {
                var diff = src[index] - src[index - MathBlockSampleSizes.Single];
                sum += quadratic ? diff * diff : Math.Abs(diff);
            }

            dst[end] = float.IsFinite(sum) ? sum : quietNaN;
        }

        InvalidateNonFiniteWindows(src, count, width, dst);
    }

    private static void RunFirstPassageIndex(ReadOnlySpan<float> src, int count, int width, float threshold, bool atOrAbove, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        if (!float.IsFinite(threshold))
        {
            dst[..count].Fill(quietNaN);
        }
        else
        {
            var firstFull = width - MathBlockSampleSizes.Single;
            dst[..firstFull].Fill(quietNaN);
            for (var end = firstFull; end < count; end++)
            {
                var window = src.Slice(end - firstFull, width);
                var found = MathBlockBatchStep.UnusedIndex;
                for (var index = 0; index < width; index++)
                {
                    var hit = atOrAbove ? window[index] >= threshold : window[index] <= threshold;
                    if (hit)
                    {
                        found = index;
                        break;
                    }
                }

                dst[end] = found;
            }

            InvalidateNonFiniteWindows(src, count, width, dst);
        }
    }

    private interface IUnarySliceOp
    {
        static abstract float Apply(ReadOnlySpan<float> window);
    }

    private readonly struct L1NormSliceOp : IUnarySliceOp
    {
        public static float Apply(ReadOnlySpan<float> window) => MathBlockVectorMath.L1NormSpan(window);
    }

    private readonly struct L2NormSliceOp : IUnarySliceOp
    {
        public static float Apply(ReadOnlySpan<float> window) => MathBlockVectorMath.L2NormSpan(window, MathBlockWindowScratch.Products(window.Length));
    }

    private readonly struct RootMeanSquareSliceOp : IUnarySliceOp
    {
        public static float Apply(ReadOnlySpan<float> window) => MathBlockStatistics.RootMeanSquareSpan(window, MathBlockWindowScratch.Products(window.Length));
    }

    private readonly struct MaximumDeclineSliceOp : IUnarySliceOp
    {
        public static float Apply(ReadOnlySpan<float> window) => MathBlockPath.MaximumDeclineSpan(window);
    }

    private readonly struct TurningPointCountSliceOp : IUnarySliceOp
    {
        public static float Apply(ReadOnlySpan<float> window) => MathBlockPath.TurningPointCountSpan(window);
    }

    private readonly struct ZeroCrossingCountSliceOp : IUnarySliceOp
    {
        public static float Apply(ReadOnlySpan<float> window) => MathBlockPath.ZeroCrossingCountSpan(window);
    }
}
