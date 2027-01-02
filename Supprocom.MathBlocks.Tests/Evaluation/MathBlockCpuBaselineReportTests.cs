using System.Diagnostics;
using System.Globalization;
using System.Runtime.InteropServices;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Reproducible single-threaded CPU baseline and MB-1 speed-bar report harness comparing
/// <see cref="MathBlockProgram"/> / <see cref="MathBlocksCoreCLRWorker"/> against
/// <see cref="MathBlockBatchEvaluator"/> and <see cref="MathBlockSharedPairEvaluator"/>.
/// </summary>
[Collection("SerialTiming")]
public sealed class MathBlockCpuBaselineReportTests(ITestOutputHelper output)
{
    private const int BaselineRows = 864_000;
    private const int SharedPairRows = 150_000;
    private const int SharedPairSideCount = 64;
    private const int WindowWidth = 89;
    private const int WarmupRows = 512;
    private const int TierWarmupCalls = 40;
    private const int TierPromotionDelayMs = 120;
    private const int TimedRuns = 3;
    private const double SpeedBar1TargetFormulasPerSecond = 25.0;
    private const double SpeedBar2TargetNsPerRowPerFormula = 1.0;
    private const double SpeedBar2TargetFormulasPerSecond = 6_000.0;

    [StructLayout(LayoutKind.Auto)]
    private readonly record struct TimingResult(
        double MedianSeconds,
        double MinSeconds,
        double MaxSeconds,
        long TotalAllocatedBytes);

    /// <summary>
    /// Measures single-threaded CPU baselines at 864,000 rows and window width 89 for
    /// <c>window.vector.mean@1</c>, <c>window.statistics.pearson-correlation@1</c>, and the
    /// MB-1 Speed Bar 1 8-operation workload (including two unshared width-89 windows),
    /// verifying exact IEEE 754 bit parity and zero steady-state heap allocations.
    /// </summary>
    [Fact]
    [Trait("Category", "MB1Baseline")]
    public void MeasureSingleThreadedWindowBaselinesAt864kWidth89()
    {
        const int expectedValidRows = BaselineRows - (WindowWidth - 1);
        var a = CreateSeries(BaselineRows, seed: 1001, min: 0.5f, max: 50.0f);
        var b = CreateSeries(BaselineRows, seed: 1002, min: 0.5f, max: 50.0f);
        var c = CreateSeries(BaselineRows, seed: 1003, min: 0.5f, max: 50.0f);
        var d = CreateSeries(BaselineRows, seed: 1004, min: 0.5f, max: 50.0f);

        var worker = new MathBlocksCoreCLRWorker(maximumConcurrency: 1);
        var meanProgram = BuildWindowMeanProgram(WindowWidth);
        var pearsonProgram = BuildWindowPearsonProgram(WindowWidth);
        var meanFormula = BuildWindowMeanFormula(WindowWidth);
        var pearsonFormula = BuildWindowPearsonFormula(WindowWidth);
        var speedBar1Formula = BuildSpeedBar1Formula(WindowWidth);

        var evaluator = new MathBlockBatchEvaluator();
        evaluator.EnsureCapacity(BaselineRows, speedBar1Formula.StepCount);
        var batchValues = new float[BaselineRows];
        var batchValidBits = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(BaselineRows)];

        WarmUpWindowBaselinesTier1(
            worker,
            meanProgram,
            pearsonProgram,
            evaluator,
            meanFormula,
            pearsonFormula,
            speedBar1Formula,
            a,
            b,
            c,
            d,
            batchValues,
            batchValidBits);

        var meanInputs = CreateNamedInputs("a", MathBlockValue.Vector(a));
        var pearsonInputs = CreateNamedPairInputs("a", MathBlockValue.Vector(a), "b", MathBlockValue.Vector(b));
        ReadOnlyMemory<float>[] meanColumns = [a];
        ReadOnlyMemory<float>[] pearsonColumns = [a, b];
        ReadOnlyMemory<float>[] speedBar1Columns = [a, b, c, d];

        var meanProgramOutput = worker.Execute(meanProgram, meanInputs).Outputs["out"].AsVector();
        var meanBatchValid = evaluator.Evaluate(meanFormula, meanColumns, BaselineRows, batchValues, batchValidBits);
        Assert.Equal(expectedValidRows, meanBatchValid);
        AssertExactValidRowsBitParity(meanProgramOutput.ToArray(), batchValues, batchValidBits, WindowWidth - 1, BaselineRows);

        var meanProgramTiming = MeasureMedian(TimedRuns, () => _ = worker.Execute(meanProgram, meanInputs));
        var meanBatchTiming = MeasureMedian(TimedRuns, () =>
            _ = evaluator.Evaluate(meanFormula, meanColumns, BaselineRows, batchValues, batchValidBits));

        var pearsonProgramOutput = worker.Execute(pearsonProgram, pearsonInputs).Outputs["out"].AsVector();
        var pearsonBatchValid = evaluator.Evaluate(pearsonFormula, pearsonColumns, BaselineRows, batchValues, batchValidBits);
        Assert.Equal(expectedValidRows, pearsonBatchValid);
        AssertExactValidRowsBitParity(pearsonProgramOutput.ToArray(), batchValues, batchValidBits, WindowWidth - 1, BaselineRows);

        var pearsonProgramTiming = MeasureMedian(TimedRuns, () => _ = worker.Execute(pearsonProgram, pearsonInputs));
        var pearsonBatchTiming = MeasureMedian(TimedRuns, () =>
            _ = evaluator.Evaluate(pearsonFormula, pearsonColumns, BaselineRows, batchValues, batchValidBits));

        var speedBar1Valid = evaluator.Evaluate(speedBar1Formula, speedBar1Columns, BaselineRows, batchValues, batchValidBits);
        Assert.Equal(expectedValidRows, speedBar1Valid);
        var speedBar1Timing = MeasureMedian(TimedRuns, () =>
            _ = evaluator.Evaluate(speedBar1Formula, speedBar1Columns, BaselineRows, batchValues, batchValidBits));

        LogWindowBaselineReport(
            meanProgramTiming,
            meanBatchTiming,
            pearsonProgramTiming,
            pearsonBatchTiming,
            speedBar1Timing);

        Assert.Equal(0L, meanBatchTiming.TotalAllocatedBytes);
        Assert.Equal(0L, pearsonBatchTiming.TotalAllocatedBytes);
        Assert.Equal(0L, speedBar1Timing.TotalAllocatedBytes);

        var speedBar1FormulasPerSecond = 1.0 / speedBar1Timing.MedianSeconds;
        Assert.True(
            speedBar1FormulasPerSecond >= SpeedBar1TargetFormulasPerSecond,
            string.Format(
                CultureInfo.InvariantCulture,
                "MB-1 Speed Bar 1 expected >= {0:F1} formulas/s on 1 thread, measured {1:F2} formulas/s ({2:F2} ms/formula).",
                SpeedBar1TargetFormulasPerSecond,
                speedBar1FormulasPerSecond,
                speedBar1Timing.MedianSeconds * 1e3));
    }

    /// <summary>
    /// Measures single-threaded 64x64 shared-child pair evaluation at 150,000 rows (4,096 pairs)
    /// for <see cref="MathBlockSharedPairEvaluator"/> (<c>EvaluatePairsToFireBits</c> and
    /// <c>EvaluateWindowPairAll</c> at window width 89), verifying the MB-1 Speed Bar 2 target
    /// and zero steady-state heap allocations.
    /// </summary>
    [Fact]
    [Trait("Category", "MB1Baseline")]
    public void MeasureSharedPair64x64At150kRows()
    {
        const int pairCount = SharedPairSideCount * SharedPairSideCount;
        const float cutoff = 0.25f;

        var leftArrays = CreateSeriesGrid(SharedPairSideCount, SharedPairRows, seedBase: 2000, min: 0.5f, max: 20.5f);
        var rightArrays = CreateSeriesGrid(SharedPairSideCount, SharedPairRows, seedBase: 3000, min: 0.5f, max: 20.5f);
        var left = WrapSeriesMemories(leftArrays);
        var right = WrapSeriesMemories(rightArrays);

        var words = MathBlockBatchEvaluator.RequiredBitsetWords(SharedPairRows);
        var fireBits = CreateBitsetGrid(pairCount, words);
        var fireCounts = new int[pairCount];
        var cutoffs = CreateFilledArray(pairCount, cutoff);
        var sides = CreateFilledArray(pairCount, MathBlockBatchComparisonSide.GreaterOrEqual);

        var statCount = MathBlockSharedPairEvaluator.WindowPairStatisticCount;
        var fullStatArrays = CreateSeriesBufferGrid(statCount, SharedPairRows);
        var fullStatMemories = WrapMutableMemories(fullStatArrays);
        var amortizedStatArrays = CreateSeriesBufferGrid(statCount, SharedPairRows);
        var amortizedStatMemories = WrapMutableMemories(amortizedStatArrays);

        var leftKeptSums = new float[SharedPairRows];
        var leftKeptVariances = new float[SharedPairRows];
        var rightKeptSums = new float[SharedPairRows];
        var rightKeptVariances = new float[SharedPairRows];

        var evaluator = new MathBlockSharedPairEvaluator();
        evaluator.EnsureCapacity(SharedPairSideCount, SharedPairSideCount);

        WarmUpSharedPairTier1(
            evaluator,
            left,
            right,
            cutoffs,
            sides,
            fireBits,
            fireCounts,
            leftKeptSums,
            leftKeptVariances,
            rightKeptSums,
            rightKeptVariances,
            fullStatMemories);

        // Full-scale warmup before timed runs
        evaluator.EvaluatePairsToFireBits(MathBlockSharedPairOperation.Subtract, left, right, SharedPairRows, cutoffs, sides, fireBits, fireCounts);
        EvaluateWindowPairWithPrecompute(leftArrays[0], rightArrays[0], SharedPairRows, WindowWidth, leftKeptSums, leftKeptVariances, rightKeptSums, rightKeptVariances, fullStatMemories);
        MathBlockSharedPairEvaluator.EvaluateWindowPairAll(leftArrays[0], rightArrays[0], SharedPairRows, WindowWidth, leftKeptSums, leftKeptVariances, rightKeptSums, rightKeptVariances, amortizedStatMemories);

        AssertWindowPairParityAndFiniteness(fullStatArrays, amortizedStatArrays, statCount, WindowWidth - 1, SharedPairRows);

        var fireBitsTiming = MeasureMedian(TimedRuns, () =>
            evaluator.EvaluatePairsToFireBits(MathBlockSharedPairOperation.Subtract, left, right, SharedPairRows, cutoffs, sides, fireBits, fireCounts));

        var precomputeTiming = MeasureMedian(TimedRuns, () =>
            MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(leftArrays[0], SharedPairRows, WindowWidth, leftKeptSums, leftKeptVariances));

        var windowPairFullTiming = MeasureMedian(TimedRuns, () =>
            EvaluateWindowPairWithPrecompute(leftArrays[0], rightArrays[0], SharedPairRows, WindowWidth, leftKeptSums, leftKeptVariances, rightKeptSums, rightKeptVariances, fullStatMemories));

        var windowPairAmortizedTiming = MeasureMedian(TimedRuns, () =>
            MathBlockSharedPairEvaluator.EvaluateWindowPairAll(leftArrays[0], rightArrays[0], SharedPairRows, WindowWidth, leftKeptSums, leftKeptVariances, rightKeptSums, rightKeptVariances, amortizedStatMemories));

        var totalFires = SumCounts(fireCounts);
        LogSharedPairReport(
            pairCount,
            statCount,
            totalFires,
            fireBitsTiming,
            precomputeTiming,
            windowPairFullTiming,
            windowPairAmortizedTiming);

        Assert.True(totalFires > 0L, "Expected positive total fire count across 64x64 shared pairs.");
        Assert.Equal(0L, fireBitsTiming.TotalAllocatedBytes);
        Assert.Equal(0L, precomputeTiming.TotalAllocatedBytes);
        Assert.Equal(0L, windowPairFullTiming.TotalAllocatedBytes);
        Assert.Equal(0L, windowPairAmortizedTiming.TotalAllocatedBytes);

        var fireBitsNsPerRowPerFormula = (fireBitsTiming.MedianSeconds * 1e9) / ((double)SharedPairRows * pairCount);
        var fireBitsFormulasPerSecond = pairCount / fireBitsTiming.MedianSeconds;
        Assert.True(
            fireBitsNsPerRowPerFormula <= SpeedBar2TargetNsPerRowPerFormula && fireBitsFormulasPerSecond >= SpeedBar2TargetFormulasPerSecond,
            string.Format(
                CultureInfo.InvariantCulture,
                "MB-1 Speed Bar 2 expected <= {0:F2} ns/row/formula (>= {1:F0} formulas/s), measured {2:F3} ns/row/formula ({3:F0} formulas/s).",
                SpeedBar2TargetNsPerRowPerFormula,
                SpeedBar2TargetFormulasPerSecond,
                fireBitsNsPerRowPerFormula,
                fireBitsFormulasPerSecond));
    }

    private static MathBlockProgram BuildWindowMeanProgram(int width)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputA = builder.Input("a", MathBlockType.Vector());
        var widthNode = builder.Constant(MathBlockValue.Scalar(width));
        var fillNode = builder.Constant(MathBlockValue.Scalar(0f));
        var mean = builder.Apply("window.vector.mean", 1, inputA, widthNode, fillNode);
        return builder.Output("out", mean).Build();
    }

    private static MathBlockProgram BuildWindowPearsonProgram(int width)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputA = builder.Input("a", MathBlockType.Vector());
        var inputB = builder.Input("b", MathBlockType.Vector());
        var widthNode = builder.Constant(MathBlockValue.Scalar(width));
        var fillNode = builder.Constant(MathBlockValue.Scalar(0f));
        var pearson = builder.Apply("window.statistics.pearson-correlation", 1, inputA, inputB, widthNode, fillNode);
        return builder.Output("out", pearson).Build();
    }

    private static MathBlockBatchFormula BuildWindowMeanFormula(int width) =>
        new(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.WindowUnary("window.vector.mean@1", 0, width)
        ]);

    private static MathBlockBatchFormula BuildWindowPearsonFormula(int width) =>
        new(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.FromColumn(1),
            MathBlockBatchStep.WindowBinary("window.statistics.pearson-correlation@1", 0, 1, width)
        ]);

    private static MathBlockBatchFormula BuildSpeedBar1Formula(int width) =>
        new(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.FromColumn(1),
            MathBlockBatchStep.FromColumn(2),
            MathBlockBatchStep.FromColumn(3),
            MathBlockBatchStep.Binary("vector.subtract@1", 0, 1),
            MathBlockBatchStep.Unary("vector.absolute@1", 4),
            MathBlockBatchStep.WindowUnary("window.vector.mean@1", 5, width),
            MathBlockBatchStep.Binary("vector.add@1", 2, 3),
            MathBlockBatchStep.WindowUnary("window.statistics.population-standard-deviation@1", 7, width),
            MathBlockBatchStep.Binary("vector.divide@1", 6, 8),
            MathBlockBatchStep.UnaryWithScalar("vector.add-scalar@1", 9, 1.0f),
            MathBlockBatchStep.Unary("vector.square-root@1", 10)
        ]);

    private static void WarmUpWindowBaselinesTier1(
        MathBlocksCoreCLRWorker worker,
        MathBlockProgram meanProgram,
        MathBlockProgram pearsonProgram,
        MathBlockBatchEvaluator evaluator,
        MathBlockBatchFormula meanFormula,
        MathBlockBatchFormula pearsonFormula,
        MathBlockBatchFormula speedBar1Formula,
        float[] a,
        float[] b,
        float[] c,
        float[] d,
        float[] batchValues,
        ulong[] batchValidBits)
    {
        var warmA = a.AsSpan(0, WarmupRows).ToArray();
        var warmB = b.AsSpan(0, WarmupRows).ToArray();
        var warmMeanInputs = CreateNamedInputs("a", MathBlockValue.Vector(warmA));
        var warmPearsonInputs = CreateNamedPairInputs("a", MathBlockValue.Vector(warmA), "b", MathBlockValue.Vector(warmB));
        ReadOnlyMemory<float>[] warmMeanCols = [a.AsMemory(0, WarmupRows)];
        ReadOnlyMemory<float>[] warmPearsonCols = [a.AsMemory(0, WarmupRows), b.AsMemory(0, WarmupRows)];
        ReadOnlyMemory<float>[] warmSpeedBarCols =
        [
            a.AsMemory(0, WarmupRows),
            b.AsMemory(0, WarmupRows),
            c.AsMemory(0, WarmupRows),
            d.AsMemory(0, WarmupRows)
        ];

        for (var round = 0; round < 2; round++)
        {
            for (var call = 0; call < TierWarmupCalls; call++)
            {
                _ = worker.Execute(meanProgram, warmMeanInputs);
                _ = worker.Execute(pearsonProgram, warmPearsonInputs);
                _ = evaluator.Evaluate(meanFormula, warmMeanCols, WarmupRows, batchValues, batchValidBits);
                _ = evaluator.Evaluate(pearsonFormula, warmPearsonCols, WarmupRows, batchValues, batchValidBits);
                _ = evaluator.Evaluate(speedBar1Formula, warmSpeedBarCols, WarmupRows, batchValues, batchValidBits);
            }

            if (round == 0)
                Thread.Sleep(TierPromotionDelayMs);
        }
    }

    private static void WarmUpSharedPairTier1(
        MathBlockSharedPairEvaluator evaluator,
        ReadOnlyMemory<float>[] left,
        ReadOnlyMemory<float>[] right,
        float[] cutoffs,
        MathBlockBatchComparisonSide[] sides,
        Memory<ulong>[] fireBits,
        int[] fireCounts,
        float[] leftKeptSums,
        float[] leftKeptVariances,
        float[] rightKeptSums,
        float[] rightKeptVariances,
        Memory<float>[] statOutputs)
    {
        const int warmSideCount = 4;
        const int warmPairCount = warmSideCount * warmSideCount;
        var warmLeft = left.AsSpan(0, warmSideCount);
        var warmRight = right.AsSpan(0, warmSideCount);
        var warmCutoffs = cutoffs.AsSpan(0, warmPairCount);
        var warmSides = sides.AsSpan(0, warmPairCount);
        var warmFireBits = fireBits.AsSpan(0, warmPairCount);
        var warmFireCounts = fireCounts.AsSpan(0, warmPairCount);
        var firstLeft = left[0].Span[..WarmupRows];
        var firstRight = right[0].Span[..WarmupRows];

        for (var round = 0; round < 2; round++)
        {
            for (var call = 0; call < TierWarmupCalls; call++)
            {
                evaluator.EvaluatePairsToFireBits(
                    MathBlockSharedPairOperation.Subtract,
                    warmLeft,
                    warmRight,
                    WarmupRows,
                    warmCutoffs,
                    warmSides,
                    warmFireBits,
                    warmFireCounts);
                EvaluateWindowPairWithPrecompute(
                    firstLeft,
                    firstRight,
                    WarmupRows,
                    WindowWidth,
                    leftKeptSums,
                    leftKeptVariances,
                    rightKeptSums,
                    rightKeptVariances,
                    statOutputs);
            }

            if (round == 0)
                Thread.Sleep(TierPromotionDelayMs);
        }
    }

    private static void EvaluateWindowPairWithPrecompute(
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        int rowCount,
        int width,
        Span<float> firstKeptSums,
        Span<float> firstKeptVariances,
        Span<float> secondKeptSums,
        Span<float> secondKeptVariances,
        ReadOnlySpan<Memory<float>> outputs)
    {
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(first, rowCount, width, firstKeptSums, firstKeptVariances);
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(second, rowCount, width, secondKeptSums, secondKeptVariances);
        MathBlockSharedPairEvaluator.EvaluateWindowPairAll(
            first,
            second,
            rowCount,
            width,
            firstKeptSums,
            firstKeptVariances,
            secondKeptSums,
            secondKeptVariances,
            outputs);
    }

    private void LogWindowBaselineReport(
        TimingResult meanProgram,
        TimingResult meanBatch,
        TimingResult pearsonProgram,
        TimingResult pearsonBatch,
        TimingResult speedBar1)
    {
        output.WriteLine(string.Format(
            CultureInfo.InvariantCulture,
            "=== MB-1 Single-Threaded CPU Window Baselines (rows={0}, width={1}, concurrency=1, runs={2} median) ===",
            BaselineRows,
            WindowWidth,
            TimedRuns));
        WriteRowTimingLine("[1a] window.vector.mean@1 | CoreCLR MathBlockProgram(1T)", meanProgram, BaselineRows, speedup: null);
        WriteRowTimingLine("[1a] window.vector.mean@1 | MathBlockBatchEvaluator(1T)", meanBatch, BaselineRows, meanProgram.MedianSeconds / meanBatch.MedianSeconds);
        WriteRowTimingLine("[1b] window.statistics.pearson-correlation@1 | CoreCLR MathBlockProgram(1T)", pearsonProgram, BaselineRows, speedup: null);
        WriteRowTimingLine("[1b] window.statistics.pearson-correlation@1 | MathBlockBatchEvaluator(1T)", pearsonBatch, BaselineRows, pearsonProgram.MedianSeconds / pearsonBatch.MedianSeconds);

        var speedBar1Ms = speedBar1.MedianSeconds * 1e3;
        var speedBar1NsPerRow = (speedBar1.MedianSeconds * 1e9) / BaselineRows;
        var speedBar1FormulasPerSecond = 1.0 / speedBar1.MedianSeconds;
        output.WriteLine(string.Format(
            CultureInfo.InvariantCulture,
            "[1c] MB-1 Speed Bar 1 (8 ops incl. 2x width-{0} windows, 0 shared, 1T): {1:F2} ms (min={2:F2}, max={3:F2}) | {4:F2} ns/row | {5:F2} formulas/s (target >= {6:F1}) | alloc={7} B",
            WindowWidth,
            speedBar1Ms,
            speedBar1.MinSeconds * 1e3,
            speedBar1.MaxSeconds * 1e3,
            speedBar1NsPerRow,
            speedBar1FormulasPerSecond,
            SpeedBar1TargetFormulasPerSecond,
            speedBar1.TotalAllocatedBytes));
    }

    private void WriteRowTimingLine(string label, TimingResult timing, int rows, double? speedup)
    {
        var medianMs = timing.MedianSeconds * 1e3;
        var nsPerRow = (timing.MedianSeconds * 1e9) / rows;
        if (speedup is { } factor)
        {
            output.WriteLine(string.Format(
                CultureInfo.InvariantCulture,
                "{0}: {1:F2} ms (min={2:F2}, max={3:F2}) | {4:F2} ns/row | speedup={5:F2}x | alloc={6} B",
                label,
                medianMs,
                timing.MinSeconds * 1e3,
                timing.MaxSeconds * 1e3,
                nsPerRow,
                factor,
                timing.TotalAllocatedBytes));
            return;
        }

        output.WriteLine(string.Format(
            CultureInfo.InvariantCulture,
            "{0}: {1:F2} ms (min={2:F2}, max={3:F2}) | {4:F2} ns/row | alloc={5} B",
            label,
            medianMs,
            timing.MinSeconds * 1e3,
            timing.MaxSeconds * 1e3,
            nsPerRow,
            timing.TotalAllocatedBytes));
    }

    private void LogSharedPairReport(
        int pairCount,
        int statCount,
        long totalFires,
        TimingResult fireBitsTiming,
        TimingResult precomputeTiming,
        TimingResult windowPairFullTiming,
        TimingResult windowPairAmortizedTiming)
    {
        output.WriteLine(string.Format(
            CultureInfo.InvariantCulture,
            "=== MB-1 Shared-Pair 64x64 CPU Baselines (pairs={0}, rows={1}, width={2}, 1T, runs={3} median) ===",
            pairCount,
            SharedPairRows,
            WindowWidth,
            TimedRuns));

        var fireNsPerRowPerFormula = (fireBitsTiming.MedianSeconds * 1e9) / ((double)SharedPairRows * pairCount);
        var fireFormulasPerSecond = pairCount / fireBitsTiming.MedianSeconds;
        output.WriteLine(string.Format(
            CultureInfo.InvariantCulture,
            "[2a] EvaluatePairsToFireBits (64x64={0} pairs, Subtract >= 0.25): {1:F2} ms (min={2:F2}, max={3:F2}) | {4:F3} ns/row/formula (target <= {5:F2}) | {6:F0} formulas/s (target >= {7:F0}) | totalFires={8} | alloc={9} B",
            pairCount,
            fireBitsTiming.MedianSeconds * 1e3,
            fireBitsTiming.MinSeconds * 1e3,
            fireBitsTiming.MaxSeconds * 1e3,
            fireNsPerRowPerFormula,
            SpeedBar2TargetNsPerRowPerFormula,
            fireFormulasPerSecond,
            SpeedBar2TargetFormulasPerSecond,
            totalFires,
            fireBitsTiming.TotalAllocatedBytes));

        WriteRowTimingLine("[2b] PrecomputeSeriesWindows (1 series, width=89)", precomputeTiming, SharedPairRows, speedup: null);
        WriteWindowPairAllLine("[2c] EvaluateWindowPairAll (12 stats, incl. precompute, width=89)", windowPairFullTiming, statCount);
        WriteWindowPairAllLine("[2d] EvaluateWindowPairAll (12 stats, precomputed/amortized, width=89)", windowPairAmortizedTiming, statCount);
    }

    private void WriteWindowPairAllLine(string label, TimingResult timing, int statCount)
    {
        var totalMs = timing.MedianSeconds * 1e3;
        var msPerStat = totalMs / statCount;
        var nsPerRowPerStat = (timing.MedianSeconds * 1e9) / ((double)SharedPairRows * statCount);
        var statsPerSecond = statCount / timing.MedianSeconds;
        output.WriteLine(string.Format(
            CultureInfo.InvariantCulture,
            "{0}: {1:F2} ms (min={2:F2}, max={3:F2}) | {4:F2} ms/stat | {5:F2} ns/row/stat | {6:F1} stats/s | alloc={7} B",
            label,
            totalMs,
            timing.MinSeconds * 1e3,
            timing.MaxSeconds * 1e3,
            msPerStat,
            nsPerRowPerStat,
            statsPerSecond,
            timing.TotalAllocatedBytes));
    }

    private static TimingResult MeasureMedian(int runs, Action action)
    {
        var elapsedTicks = new long[runs];
        var totalAllocated = 0L;
        for (var run = 0; run < runs; run++)
        {
            var allocatedBefore = GC.GetAllocatedBytesForCurrentThread();
            var started = Stopwatch.GetTimestamp();
            action();
            elapsedTicks[run] = Stopwatch.GetTimestamp() - started;
            totalAllocated += GC.GetAllocatedBytesForCurrentThread() - allocatedBefore;
        }

        Array.Sort(elapsedTicks);
        var frequency = (double)Stopwatch.Frequency;
        return new TimingResult(
            elapsedTicks[runs / 2] / frequency,
            elapsedTicks[0] / frequency,
            elapsedTicks[runs - 1] / frequency,
            totalAllocated);
    }

    private static bool IsBitSet(ReadOnlySpan<ulong> bits, int row) =>
        ((bits[row >> 6] >> (row & 63)) & 1UL) != 0UL;

    private static T[] CreateFilledArray<T>(int length, T value)
    {
        var values = new T[length];
        Array.Fill(values, value);
        return values;
    }

    private static void AssertExactValidRowsBitParity(
        ReadOnlySpan<float> expectedValues,
        ReadOnlySpan<float> actualValues,
        ReadOnlySpan<ulong> actualValidBits,
        int firstValidRow,
        int rows)
    {
        for (var row = 0; row < firstValidRow; row++)
            Assert.False(IsBitSet(actualValidBits, row));

        for (var row = firstValidRow; row < rows; row++)
        {
            Assert.True(IsBitSet(actualValidBits, row));
            Assert.Equal(
                BitConverter.SingleToUInt32Bits(expectedValues[row]),
                BitConverter.SingleToUInt32Bits(actualValues[row]));
        }
    }

    private static void AssertWindowPairParityAndFiniteness(
        float[][] fullOutputs,
        float[][] amortizedOutputs,
        int statCount,
        int firstValidRow,
        int rows)
    {
        const uint quietNaNBits = 0x7fc0_0000u;
        for (var stat = 0; stat < statCount; stat++)
        {
            var full = fullOutputs[stat];
            var amortized = amortizedOutputs[stat];
            for (var row = 0; row < firstValidRow; row++)
            {
                Assert.Equal(quietNaNBits, BitConverter.SingleToUInt32Bits(full[row]));
                Assert.Equal(quietNaNBits, BitConverter.SingleToUInt32Bits(amortized[row]));
            }

            for (var row = firstValidRow; row < rows; row++)
            {
                Assert.True(float.IsFinite(full[row]));
                Assert.Equal(
                    BitConverter.SingleToUInt32Bits(full[row]),
                    BitConverter.SingleToUInt32Bits(amortized[row]));
            }
        }
    }

    private static Dictionary<string, MathBlockValue> CreateNamedInputs(string name, MathBlockValue value) =>
        new(StringComparer.Ordinal) { [name] = value };

    private static Dictionary<string, MathBlockValue> CreateNamedPairInputs(
        string firstName,
        MathBlockValue firstValue,
        string secondName,
        MathBlockValue secondValue) =>
        new(StringComparer.Ordinal)
        {
            [firstName] = firstValue,
            [secondName] = secondValue
        };

    private static float[] CreateSeries(int count, int seed, float min, float max)
    {
        var random = new Random(seed);
        var data = new float[count];
        var span = max - min;
        for (var index = 0; index < count; index++)
            data[index] = min + (random.NextSingle() * span);
        return data;
    }

    private static float[][] CreateSeriesGrid(int seriesCount, int rows, int seedBase, float min, float max)
    {
        var grid = new float[seriesCount][];
        for (var index = 0; index < seriesCount; index++)
            grid[index] = CreateSeries(rows, seedBase + index, min, max);
        return grid;
    }

    private static float[][] CreateSeriesBufferGrid(int bufferCount, int rows)
    {
        var grid = new float[bufferCount][];
        for (var index = 0; index < bufferCount; index++)
            grid[index] = new float[rows];
        return grid;
    }

    private static ReadOnlyMemory<float>[] WrapSeriesMemories(float[][] arrays)
    {
        var memories = new ReadOnlyMemory<float>[arrays.Length];
        for (var index = 0; index < arrays.Length; index++)
            memories[index] = arrays[index];
        return memories;
    }

    private static Memory<float>[] WrapMutableMemories(float[][] arrays)
    {
        var memories = new Memory<float>[arrays.Length];
        for (var index = 0; index < arrays.Length; index++)
            memories[index] = arrays[index];
        return memories;
    }

    private static Memory<ulong>[] CreateBitsetGrid(int pairCount, int words)
    {
        var grid = new Memory<ulong>[pairCount];
        for (var index = 0; index < pairCount; index++)
            grid[index] = new ulong[words];
        return grid;
    }

    private static long SumCounts(int[] counts)
    {
        var total = 0L;
        for (var index = 0; index < counts.Length; index++)
            total += counts[index];
        return total;
    }
}
