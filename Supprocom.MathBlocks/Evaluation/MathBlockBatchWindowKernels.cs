using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// Bit-identical SIMD sliding window kernels for MathBlockBatchEvaluator.
// Eight, sixteen or thirty-two consecutive output rows are accumulated side-by-side in Vector256<float>
// using the exact same operation order as the CPU/CUDA definitions, so every finite row is
// bit-identical while running 8x-32x faster with zero heap allocations.
internal static unsafe class MathBlockBatchWindowKernels
{
    private const float Half = MathBlockBounds.UnitMaximum / MathBlockSampleSizes.Pair;
    private const float Quarter = MathBlockBounds.UnitMaximum / MathBlockSampleSizes.CubicCoefficients;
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
        if (!AllFiniteFast(series[..count]))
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
    private static bool AllFiniteFast(ReadOnlySpan<float> values)
    {
        var count = values.Length;
        var index = 0;
        if (Vector256.IsHardwareAccelerated)
        {
            var lanes = Vector256<float>.Count;
            var lanes2 = lanes * MathBlockSampleSizes.Pair;
            var lanes3 = lanes * MathBlockSampleSizes.Triangle;
            var lanes4 = lanes * MathBlockSampleSizes.CubicCoefficients;
            var mask = Vector256.Create(MathBlockBatchRowKernels.ExponentMask);
            var anyBad = Vector256<uint>.Zero;
            fixed (float* p = values)
            {
                var limit32 = count - lanes4;
                for (; index <= limit32; index += lanes4)
                {
                    var b0 = Vector256.Equals(Vector256.AsUInt32(Vector256.Load(p + index)) & mask, mask);
                    var b1 = Vector256.Equals(Vector256.AsUInt32(Vector256.Load(p + index + lanes)) & mask, mask);
                    var b2 = Vector256.Equals(Vector256.AsUInt32(Vector256.Load(p + index + lanes2)) & mask, mask);
                    var b3 = Vector256.Equals(Vector256.AsUInt32(Vector256.Load(p + index + lanes3)) & mask, mask);
                    anyBad |= (b0 | b1) | (b2 | b3);
                }

                var limit8 = count - lanes;
                for (; index <= limit8; index += lanes)
                    anyBad |= Vector256.Equals(Vector256.AsUInt32(Vector256.Load(p + index)) & mask, mask);
            }

            if (anyBad != Vector256<uint>.Zero)
                return false;
        }

        for (; index < count; index++)
        {
            if (!float.IsFinite(values[index]))
                return false;
        }

        return true;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void NeumaierStep(ref Vector256<float> sum, ref Vector256<float> corr, Vector256<float> value)
    {
        var next = sum + value;
        var cmp = Vector256.GreaterThanOrEqual(Vector256.Abs(sum), Vector256.Abs(value));
        var hi = Vector256.ConditionalSelect(cmp, sum, value);
        var lo = Vector256.ConditionalSelect(cmp, value, sum);
        corr += (hi - next) + lo;
        sum = next;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSumOrMeanVector(float* pDst, Vector256<float> sum, Vector256<float> corr, Vector256<float> widthVec, bool divideByWidth)
    {
        var r = divideByWidth ? (sum + corr) / widthVec : sum + corr;
        Vector256.Store(MathBlockBatchRowKernels.SelectFinite(MathBlockBatchRowKernels.FiniteMask(r), r), pDst);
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
        row = RunSumOrMeanVector32(pSrc, pDst, row, count, width, firstFull, divideByWidth);
        row = RunSumOrMeanVector16(pSrc, pDst, row, count, width, firstFull, divideByWidth);
        return RunSumOrMeanVector8(pSrc, pDst, row, count, width, firstFull, divideByWidth);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int RunSumOrMeanVector32(float* pSrc, float* pDst, int row, int count, int width, int firstFull, bool divideByWidth)
    {
        var lanes = Vector256<float>.Count;
        var lanes2 = lanes * MathBlockSampleSizes.Pair;
        var lanes3 = lanes * MathBlockSampleSizes.Triangle;
        var lanes4 = lanes * MathBlockSampleSizes.CubicCoefficients;
        var widthVec = Vector256.Create((float)width);
        var limit = count - lanes4;
        for (; row <= limit; row += lanes4)
        {
            var pBase = pSrc + row - firstFull;
            var pEnd = pBase + width;
            var sum0 = Vector256<float>.Zero;
            var corr0 = Vector256<float>.Zero;
            var sum1 = Vector256<float>.Zero;
            var corr1 = Vector256<float>.Zero;
            var sum2 = Vector256<float>.Zero;
            var corr2 = Vector256<float>.Zero;
            var sum3 = Vector256<float>.Zero;
            var corr3 = Vector256<float>.Zero;
            for (var p = pBase; p < pEnd; p++)
            {
                NeumaierStep(ref sum0, ref corr0, Vector256.Load(p));
                NeumaierStep(ref sum1, ref corr1, Vector256.Load(p + lanes));
                NeumaierStep(ref sum2, ref corr2, Vector256.Load(p + lanes2));
                NeumaierStep(ref sum3, ref corr3, Vector256.Load(p + lanes3));
            }

            StoreSumOrMeanVector(pDst + row, sum0, corr0, widthVec, divideByWidth);
            StoreSumOrMeanVector(pDst + row + lanes, sum1, corr1, widthVec, divideByWidth);
            StoreSumOrMeanVector(pDst + row + lanes2, sum2, corr2, widthVec, divideByWidth);
            StoreSumOrMeanVector(pDst + row + lanes3, sum3, corr3, widthVec, divideByWidth);
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int RunSumOrMeanVector16(float* pSrc, float* pDst, int row, int count, int width, int firstFull, bool divideByWidth)
    {
        var lanes = Vector256<float>.Count;
        var lanes2 = lanes * MathBlockSampleSizes.Pair;
        var widthVec = Vector256.Create((float)width);
        var limit = count - lanes2;
        for (; row <= limit; row += lanes2)
        {
            var pBase = pSrc + row - firstFull;
            var pEnd = pBase + width;
            var sum0 = Vector256<float>.Zero;
            var corr0 = Vector256<float>.Zero;
            var sum1 = Vector256<float>.Zero;
            var corr1 = Vector256<float>.Zero;
            for (var p = pBase; p < pEnd; p++)
            {
                NeumaierStep(ref sum0, ref corr0, Vector256.Load(p));
                NeumaierStep(ref sum1, ref corr1, Vector256.Load(p + lanes));
            }

            StoreSumOrMeanVector(pDst + row, sum0, corr0, widthVec, divideByWidth);
            StoreSumOrMeanVector(pDst + row + lanes, sum1, corr1, widthVec, divideByWidth);
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int RunSumOrMeanVector8(float* pSrc, float* pDst, int row, int count, int width, int firstFull, bool divideByWidth)
    {
        var lanes = Vector256<float>.Count;
        var widthVec = Vector256.Create((float)width);
        var limit = count - lanes;
        for (; row <= limit; row += lanes)
        {
            var pBase = pSrc + row - firstFull;
            var pEnd = pBase + width;
            var sum = Vector256<float>.Zero;
            var corr = Vector256<float>.Zero;
            for (var p = pBase; p < pEnd; p++)
                NeumaierStep(ref sum, ref corr, Vector256.Load(p));

            StoreSumOrMeanVector(pDst + row, sum, corr, widthVec, divideByWidth);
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
        row = RunVarianceVector32(pSrc, pDst, row, count, width, firstFull, sample, squareRoot);
        return RunVarianceVector8(pSrc, pDst, row, count, width, firstFull, sample, squareRoot);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int RunVarianceVector32(
        float* pSrc,
        float* pDst,
        int row,
        int count,
        int width,
        int firstFull,
        bool sample,
        bool squareRoot)
    {
        var lanes = Vector256<float>.Count;
        var lanes4 = lanes * MathBlockSampleSizes.CubicCoefficients;
        var allLanesMask = (1u << lanes) - 1u;
        var widthVec = Vector256.Create((float)width);
        var denomVec = Vector256.Create((float)firstFull);
        var lowVec = Vector256.Create(UnitScaleLow);
        var highVec = Vector256.Create(UnitScaleHigh);
        var limit = count - lanes4;
        for (; row <= limit; row += lanes4)
        {
            var pBase = pSrc + row - firstFull;
            VarianceFirstPass32(
                pBase,
                width,
                out var largest0,
                out var largest1,
                out var largest2,
                out var largest3,
                out var total0,
                out var total1,
                out var total2,
                out var total3);

            var fastOk = VarianceFastOk(largest0, total0, lowVec, highVec)
                & VarianceFastOk(largest1, total1, lowVec, highVec)
                & VarianceFastOk(largest2, total2, lowVec, highVec)
                & VarianceFastOk(largest3, total3, lowVec, highVec);
            if (Vector256.ExtractMostSignificantBits(fastOk) == allLanesMask)
            {
                VarianceSecondPass32AndStore(
                    pBase,
                    pDst + row,
                    width,
                    sample,
                    squareRoot,
                    widthVec,
                    denomVec,
                    total0 / widthVec,
                    total1 / widthVec,
                    total2 / widthVec,
                    total3 / widthVec);
            }
            else
            {
                ScalarVarianceFallback(pBase, pDst + row, lanes4, width, sample, squareRoot);
            }
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int RunVarianceVector8(
        float* pSrc,
        float* pDst,
        int row,
        int count,
        int width,
        int firstFull,
        bool sample,
        bool squareRoot)
    {
        var lanes = Vector256<float>.Count;
        var allLanesMask = (1u << lanes) - 1u;
        var widthVec = Vector256.Create((float)width);
        var denomVec = Vector256.Create((float)firstFull);
        var lowVec = Vector256.Create(UnitScaleLow);
        var highVec = Vector256.Create(UnitScaleHigh);
        var limit = count - lanes;
        for (; row <= limit; row += lanes)
        {
            var pBase = pSrc + row - firstFull;
            var pEnd = pBase + width;
            var largest = Vector256<float>.Zero;
            var sum = Vector256<float>.Zero;
            var corr = Vector256<float>.Zero;
            for (var p = pBase; p < pEnd; p++)
                VarianceFirstPassStep(ref largest, ref sum, ref corr, Vector256.Load(p));

            var total = sum + corr;
            var fastOk = VarianceFastOk(largest, total, lowVec, highVec);
            if (Vector256.ExtractMostSignificantBits(fastOk) == allLanesMask)
            {
                var mean = total / widthVec;
                var sq = Vector256<float>.Zero;
                for (var p = pBase; p < pEnd; p++)
                {
                    var diff = Vector256.Load(p) - mean;
                    sq += diff * diff;
                }

                StoreVarianceVector(pDst + row, sq, widthVec, denomVec, sample, squareRoot);
            }
            else
            {
                ScalarVarianceFallback(pBase, pDst + row, lanes, width, sample, squareRoot);
            }
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining | MethodImplOptions.AggressiveOptimization)]
    private static void VarianceFirstPass32(
        float* pBase,
        int width,
        out Vector256<float> largest0,
        out Vector256<float> largest1,
        out Vector256<float> largest2,
        out Vector256<float> largest3,
        out Vector256<float> total0,
        out Vector256<float> total1,
        out Vector256<float> total2,
        out Vector256<float> total3)
    {
        var lanes = Vector256<float>.Count;
        var lanes2 = lanes * MathBlockSampleSizes.Pair;
        var lanes3 = lanes * MathBlockSampleSizes.Triangle;
        largest0 = Vector256<float>.Zero;
        largest1 = Vector256<float>.Zero;
        largest2 = Vector256<float>.Zero;
        largest3 = Vector256<float>.Zero;
        var sum0 = Vector256<float>.Zero;
        var corr0 = Vector256<float>.Zero;
        var sum1 = Vector256<float>.Zero;
        var corr1 = Vector256<float>.Zero;
        var sum2 = Vector256<float>.Zero;
        var corr2 = Vector256<float>.Zero;
        var sum3 = Vector256<float>.Zero;
        var corr3 = Vector256<float>.Zero;
        var pEnd = pBase + width;
        for (var p = pBase; p < pEnd; p++)
        {
            VarianceFirstPassStep(ref largest0, ref sum0, ref corr0, Vector256.Load(p));
            VarianceFirstPassStep(ref largest1, ref sum1, ref corr1, Vector256.Load(p + lanes));
            VarianceFirstPassStep(ref largest2, ref sum2, ref corr2, Vector256.Load(p + lanes2));
            VarianceFirstPassStep(ref largest3, ref sum3, ref corr3, Vector256.Load(p + lanes3));
        }

        total0 = sum0 + corr0;
        total1 = sum1 + corr1;
        total2 = sum2 + corr2;
        total3 = sum3 + corr3;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void VarianceFirstPassStep(
        ref Vector256<float> largest,
        ref Vector256<float> sum,
        ref Vector256<float> corr,
        Vector256<float> value)
    {
        var mag = Vector256.Abs(value);
        largest = Vector256.MaxNative(mag, largest);
        var next = sum + value;
        var cmp = Vector256.GreaterThanOrEqual(Vector256.Abs(sum), mag);
        var hi = Vector256.ConditionalSelect(cmp, sum, value);
        var lo = Vector256.ConditionalSelect(cmp, value, sum);
        corr += (hi - next) + lo;
        sum = next;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<float> VarianceFastOk(
        Vector256<float> largest,
        Vector256<float> total,
        Vector256<float> lowVec,
        Vector256<float> highVec) =>
        Vector256.GreaterThanOrEqual(largest, lowVec)
        & Vector256.LessThan(largest, highVec)
        & Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(total));

    [MethodImpl(MethodImplOptions.AggressiveInlining | MethodImplOptions.AggressiveOptimization)]
    private static void VarianceSecondPass32AndStore(
        float* pBase,
        float* pDst,
        int width,
        bool sample,
        bool squareRoot,
        Vector256<float> widthVec,
        Vector256<float> denomVec,
        Vector256<float> mean0,
        Vector256<float> mean1,
        Vector256<float> mean2,
        Vector256<float> mean3)
    {
        var lanes = Vector256<float>.Count;
        var lanes2 = lanes * MathBlockSampleSizes.Pair;
        var lanes3 = lanes * MathBlockSampleSizes.Triangle;
        var sq0 = Vector256<float>.Zero;
        var sq1 = Vector256<float>.Zero;
        var sq2 = Vector256<float>.Zero;
        var sq3 = Vector256<float>.Zero;
        var pEnd = pBase + width;
        for (var p = pBase; p < pEnd; p++)
        {
            var d0 = Vector256.Load(p) - mean0;
            var d1 = Vector256.Load(p + lanes) - mean1;
            var d2 = Vector256.Load(p + lanes2) - mean2;
            var d3 = Vector256.Load(p + lanes3) - mean3;
            sq0 += d0 * d0;
            sq1 += d1 * d1;
            sq2 += d2 * d2;
            sq3 += d3 * d3;
        }

        StoreVarianceVector(pDst, sq0, widthVec, denomVec, sample, squareRoot);
        StoreVarianceVector(pDst + lanes, sq1, widthVec, denomVec, sample, squareRoot);
        StoreVarianceVector(pDst + lanes2, sq2, widthVec, denomVec, sample, squareRoot);
        StoreVarianceVector(pDst + lanes3, sq3, widthVec, denomVec, sample, squareRoot);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreVarianceVector(
        float* pDst,
        Vector256<float> sq,
        Vector256<float> widthVec,
        Vector256<float> denomVec,
        bool sample,
        bool squareRoot)
    {
        var value = sq / widthVec;
        if (sample)
            value = (value * widthVec) / denomVec;
        if (squareRoot)
            value = Vector256.Sqrt(value);
        Vector256.Store(MathBlockBatchRowKernels.SelectFinite(MathBlockBatchRowKernels.FiniteMask(value), value), pDst);
    }

    private static void ScalarVarianceFallback(float* pBase, float* pDst, int count, int width, bool sample, bool squareRoot)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        for (var lane = 0; lane < count; lane++)
        {
            var r = ScalarVarianceOrStd(pBase + lane, width, sample, squareRoot);
            pDst[lane] = float.IsFinite(r) ? r : quietNaN;
        }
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
            return squareRoot ? MathBlockPrimitives.Sqrt(sampleVar) / scale : sampleVar / scale / scale;
        }

        return squareRoot ? MathBlockPrimitives.Sqrt(scaledVar) / scale : scaledVar / scale / scale;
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
        var lanes2 = lanes * MathBlockSampleSizes.Pair;
        var limit16 = count - lanes2;
        for (; row <= limit16; row += lanes2)
            RunPairMomentSixteenRows(opCode, pX, pY, pDst, row, row - firstFull, width);

        var limit8 = count - lanes;
        for (; row <= limit8; row += lanes)
            RunPairMomentEightRows(opCode, pX, pY, pDst, row, row - firstFull, width);

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunPairMomentSixteenRows(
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
        var lanes2 = lanes * MathBlockSampleSizes.Pair;
        var allLanesMask = (1u << lanes) - 1u;
        var widthVec = Vector256.Create((float)width);
        var pairMeanHighVec = Vector256.Create(PairMeanHigh);
        var infVec = Vector256.Create(float.PositiveInfinity);

        PairSeriesFirstPass16(pX + baseIdx, width, infVec, out var xMost0, out var xMost1, out var xLeast0, out var xLeast1, out var xSum0, out var xSum1);
        PairSeriesFirstPass16(pY + baseIdx, width, infVec, out var yMost0, out var yMost1, out var yLeast0, out var yLeast1, out var ySum0, out var ySum1);

        var fastRange = PairFastRange(xMost0, yMost0, xSum0, ySum0, pairMeanHighVec)
            & PairFastRange(xMost1, yMost1, xSum1, ySum1, pairMeanHighVec);
        if (Vector256.ExtractMostSignificantBits(fastRange) != allLanesMask)
        {
            for (var lane = 0; lane < lanes2; lane++)
            {
                var r = ScalarPairMoment(opCode, pX + baseIdx + lane, pY + baseIdx + lane, width);
                pDst[row + lane] = float.IsFinite(r) ? r : quietNaN;
            }
        }
        else
        {
            RunPairMomentSecondPass16AndStore(
                opCode,
                pX + baseIdx,
                pY + baseIdx,
                pDst + row,
                width,
                widthVec,
                xMost0,
                xMost1,
                yMost0,
                yMost1,
                xLeast0,
                xLeast1,
                yLeast0,
                yLeast1,
                xSum0,
                xSum1,
                ySum0,
                ySum1);
        }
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

        PairSeriesFirstPass8(pX + baseIdx, width, infVec, out var xMost, out var xLeast, out var xSum);
        PairSeriesFirstPass8(pY + baseIdx, width, infVec, out var yMost, out var yLeast, out var ySum);

        var fastRange = PairFastRange(xMost, yMost, xSum, ySum, pairMeanHighVec);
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
                xSum / widthVec,
                ySum / widthVec);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<float> PairFastRange(
        Vector256<float> xMost,
        Vector256<float> yMost,
        Vector256<float> xSum,
        Vector256<float> ySum,
        Vector256<float> pairMeanHighVec) =>
        Vector256.LessThan(xMost, pairMeanHighVec)
        & Vector256.LessThan(yMost, pairMeanHighVec)
        & Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(xSum) & MathBlockBatchRowKernels.FiniteMask(ySum));

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StorePairVectors(float* dst, int offset, Vector256<float> first, Vector256<float> second)
    {
        Vector256.Store(first, dst);
        Vector256.Store(second, dst + offset);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunPairMomentSecondPass16AndStore(
        MathBlockBatchOpCode opCode,
        float* pX,
        float* pY,
        float* pDst,
        int width,
        Vector256<float> widthVec,
        Vector256<float> xMost0,
        Vector256<float> xMost1,
        Vector256<float> yMost0,
        Vector256<float> yMost1,
        Vector256<float> xLeast0,
        Vector256<float> xLeast1,
        Vector256<float> yLeast0,
        Vector256<float> yLeast1,
        Vector256<float> xSum0,
        Vector256<float> xSum1,
        Vector256<float> ySum0,
        Vector256<float> ySum1)
    {
        var lanes = Vector256<float>.Count;
        var lanes2 = lanes * MathBlockSampleSizes.Pair;
        var xLargestBuf = stackalloc float[lanes2];
        var yLargestBuf = stackalloc float[lanes2];
        var xSmallestBuf = stackalloc float[lanes2];
        var ySmallestBuf = stackalloc float[lanes2];
        var xSumBuf = stackalloc float[lanes2];
        var ySumBuf = stackalloc float[lanes2];
        var xMeanBuf = stackalloc float[lanes2];
        var yMeanBuf = stackalloc float[lanes2];
        var xScaleBuf = stackalloc float[lanes2];
        var yScaleBuf = stackalloc float[lanes2];
        var xPowerBuf = stackalloc int[lanes2];
        var yPowerBuf = stackalloc int[lanes2];
        StorePairVectors(xLargestBuf, lanes, xMost0, xMost1);
        StorePairVectors(yLargestBuf, lanes, yMost0, yMost1);
        StorePairVectors(xSmallestBuf, lanes, xLeast0, xLeast1);
        StorePairVectors(ySmallestBuf, lanes, yLeast0, yLeast1);
        StorePairVectors(xSumBuf, lanes, xSum0, xSum1);
        StorePairVectors(ySumBuf, lanes, ySum0, ySum1);
        StorePairVectors(xMeanBuf, lanes, xSum0 / widthVec, xSum1 / widthVec);
        StorePairVectors(yMeanBuf, lanes, ySum0 / widthVec, ySum1 / widthVec);
        PreparePairScales(lanes2, xLargestBuf, yLargestBuf, xPowerBuf, yPowerBuf, xScaleBuf, yScaleBuf);

        PairSecondPassVector16(
            pX, pY, width, xMeanBuf, yMeanBuf, xScaleBuf, yScaleBuf,
            out var products0, out var products1, out var xSquares0, out var xSquares1,
            out var ySquares0, out var ySquares1, out var lostMask);

        var sumsFinite0 = PairSumsFiniteMask(products0, xSquares0, ySquares0);
        var sumsFinite1 = PairSumsFiniteMask(products1, xSquares1, ySquares1);
        var covBuf = stackalloc float[lanes2];
        var xVarBuf = stackalloc float[lanes2];
        var yVarBuf = stackalloc float[lanes2];
        StorePairVectors(covBuf, lanes, products0 / widthVec, products1 / widthVec);
        StorePairVectors(xVarBuf, lanes, xSquares0 / widthVec, xSquares1 / widthVec);
        StorePairVectors(yVarBuf, lanes, ySquares0 / widthVec, ySquares1 / widthVec);

        StorePairMomentLanes(
            opCode, pX, pY, pDst, width, lanes2, lostMask, sumsFinite0 | (sumsFinite1 << lanes),
            xLargestBuf, yLargestBuf, xSmallestBuf, ySmallestBuf, xSumBuf, ySumBuf,
            xMeanBuf, yMeanBuf, xPowerBuf, yPowerBuf, xScaleBuf, yScaleBuf, covBuf, xVarBuf, yVarBuf);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static uint PairSumsFiniteMask(Vector256<float> products, Vector256<float> xSquares, Vector256<float> ySquares) =>
        Vector256.ExtractMostSignificantBits(
            Vector256.AsSingle(
                MathBlockBatchRowKernels.FiniteMask(products)
                & MathBlockBatchRowKernels.FiniteMask(xSquares)
                & MathBlockBatchRowKernels.FiniteMask(ySquares)));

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
            xMeanBuf,
            yMeanBuf,
            xScaleBuf,
            yScaleBuf,
            out var products,
            out var xSquares,
            out var ySquares,
            out var lostMask);

        var sumsFinite = PairSumsFiniteMask(products, xSquares, ySquares);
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
    private static void PairSeriesFirstPassStep(
        ref Vector256<float> most,
        ref Vector256<float> least,
        ref Vector256<float> total,
        ref Vector256<float> corr,
        Vector256<float> value)
    {
        var mag = Vector256.Abs(value);
        most = Vector256.MaxNative(mag, most);
        least = Vector256.ConditionalSelect(
            Vector256.LessThan(mag, least) & Vector256.GreaterThan(mag, Vector256<float>.Zero),
            mag,
            least);
        var next = total + value;
        var cmp = Vector256.GreaterThanOrEqual(Vector256.Abs(total), mag);
        var hi = Vector256.ConditionalSelect(cmp, total, value);
        var lo = Vector256.ConditionalSelect(cmp, value, total);
        corr += (hi - next) + lo;
        total = next;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining | MethodImplOptions.AggressiveOptimization)]
    private static void PairSeriesFirstPass16(
        float* pSrc,
        int width,
        Vector256<float> infVec,
        out Vector256<float> most0,
        out Vector256<float> most1,
        out Vector256<float> least0,
        out Vector256<float> least1,
        out Vector256<float> sum0,
        out Vector256<float> sum1)
    {
        var lanes = Vector256<float>.Count;
        most0 = Vector256<float>.Zero;
        most1 = Vector256<float>.Zero;
        least0 = infVec;
        least1 = infVec;
        var total0 = Vector256<float>.Zero;
        var corr0 = Vector256<float>.Zero;
        var total1 = Vector256<float>.Zero;
        var corr1 = Vector256<float>.Zero;
        var pEnd = pSrc + width;
        for (var p = pSrc; p < pEnd; p++)
        {
            PairSeriesFirstPassStep(ref most0, ref least0, ref total0, ref corr0, Vector256.Load(p));
            PairSeriesFirstPassStep(ref most1, ref least1, ref total1, ref corr1, Vector256.Load(p + lanes));
        }

        sum0 = total0 + corr0;
        sum1 = total1 + corr1;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining | MethodImplOptions.AggressiveOptimization)]
    private static void PairSeriesFirstPass8(
        float* pSrc,
        int width,
        Vector256<float> infVec,
        out Vector256<float> most,
        out Vector256<float> least,
        out Vector256<float> sum)
    {
        most = Vector256<float>.Zero;
        least = infVec;
        var total = Vector256<float>.Zero;
        var corr = Vector256<float>.Zero;
        var pEnd = pSrc + width;
        for (var p = pSrc; p < pEnd; p++)
            PairSeriesFirstPassStep(ref most, ref least, ref total, ref corr, Vector256.Load(p));

        sum = total + corr;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void PairSecondPassStep(
        float* pX,
        float* pY,
        float* pXMean,
        float* pYMean,
        float* pXScale,
        float* pYScale,
        Vector256<float> smallestFactorVec,
        ref Vector256<float> products,
        ref Vector256<float> xSquares,
        ref Vector256<float> ySquares,
        ref Vector256<float> lostVec)
    {
        var xDev = Vector256.Load(pX) - Vector256.Load(pXMean);
        var yDev = Vector256.Load(pY) - Vector256.Load(pYMean);
        var dx = xDev * Vector256.Load(pXScale);
        var dy = yDev * Vector256.Load(pYScale);
        products += dx * dy;
        xSquares += dx * dx;
        ySquares += dy * dy;
        var xLost = ~Vector256.Equals(xDev, Vector256<float>.Zero) & Vector256.LessThan(Vector256.Abs(dx), smallestFactorVec);
        var yLost = ~Vector256.Equals(yDev, Vector256<float>.Zero) & Vector256.LessThan(Vector256.Abs(dy), smallestFactorVec);
        lostVec |= xLost | yLost;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining | MethodImplOptions.AggressiveOptimization)]
    private static void PairSecondPassVector16(
        float* pX,
        float* pY,
        int width,
        float* xMeanBuf,
        float* yMeanBuf,
        float* xScaleBuf,
        float* yScaleBuf,
        out Vector256<float> products0,
        out Vector256<float> products1,
        out Vector256<float> xSquares0,
        out Vector256<float> xSquares1,
        out Vector256<float> ySquares0,
        out Vector256<float> ySquares1,
        out uint lostMask)
    {
        var lanes = Vector256<float>.Count;
        var smallestFactorVec = Vector256.Create(SmallestFactor);
        products0 = Vector256<float>.Zero;
        products1 = Vector256<float>.Zero;
        xSquares0 = Vector256<float>.Zero;
        xSquares1 = Vector256<float>.Zero;
        ySquares0 = Vector256<float>.Zero;
        ySquares1 = Vector256<float>.Zero;
        var lostVec0 = Vector256<float>.Zero;
        var lostVec1 = Vector256<float>.Zero;
        for (var k = 0; k < width; k++)
        {
            var px = pX + k;
            var py = pY + k;
            PairSecondPassStep(
                px, py, xMeanBuf, yMeanBuf, xScaleBuf, yScaleBuf,
                smallestFactorVec, ref products0, ref xSquares0, ref ySquares0, ref lostVec0);
            PairSecondPassStep(
                px + lanes, py + lanes, xMeanBuf + lanes, yMeanBuf + lanes, xScaleBuf + lanes, yScaleBuf + lanes,
                smallestFactorVec, ref products1, ref xSquares1, ref ySquares1, ref lostVec1);
        }

        lostMask = Vector256.ExtractMostSignificantBits(lostVec0) | (Vector256.ExtractMostSignificantBits(lostVec1) << lanes);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining | MethodImplOptions.AggressiveOptimization)]
    private static void PairSecondPassVector(
        float* pX,
        float* pY,
        int width,
        float* xMeanBuf,
        float* yMeanBuf,
        float* xScaleBuf,
        float* yScaleBuf,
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
            PairSecondPassStep(
                pX + k, pY + k, xMeanBuf, yMeanBuf, xScaleBuf, yScaleBuf,
                smallestFactorVec, ref products, ref xSquares, ref ySquares, ref lostVec);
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

    private static bool IsLost(float value, float scale) => value != 0f && MathBlockPrimitives.Abs(value * scale) < SmallestFactor;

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
                    var value = covariance / (MathBlockPrimitives.Sqrt(leftVariance) * MathBlockPrimitives.Sqrt(rightVariance));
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
                    var magnitude = MathBlockPrimitives.Abs(difference);
                    if (magnitude > maxNumerator)
                        maxNumerator = magnitude;
                }

                var checkedNumerator = float.IsNaN(variance) ? float.NaN : maxNumerator;
                var deviation = MathBlockPrimitives.Sqrt(variance / width);
                var last = (window[^MathBlockSampleSizes.Single] * scale - mean) / deviation;
                dst[end] = MathBlockVectorMath.StandardizedFinite(checkedNumerator, deviation) && float.IsFinite(last) ? last : quietNaN;
            }
        }

        InvalidateNonFiniteWindows(src, count, width, dst);
    }

    private static void RunAutocorrelation(ReadOnlySpan<float> src, int count, int width, float parameter, Span<float> dst)
    {
        var quietNaN = MathBlockBatchRowKernels.QuietNaN;
        if (!(parameter == MathBlockPrimitives.Truncate(parameter) && parameter > 0f && parameter < width))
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
                sum += quadratic ? diff * diff : MathBlockPrimitives.Abs(diff);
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
