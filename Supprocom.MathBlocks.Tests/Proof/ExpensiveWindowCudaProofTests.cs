using System.Diagnostics;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Device and CoreCLR proof of the six <c>CpuExpensive</c> window forms (<c>window.vector.rank@1</c>,
/// <c>window.statistics.pseudomedian@1</c>, <c>window.statistics.kendall-tau-b@1</c>,
/// <c>window.statistics.spearman-correlation@1</c>, <c>window.statistics.theil-sen-slope@1</c> and
/// <c>window.statistics.distance-correlation@1</c>): bit-for-bit parity and validity parity between CoreCLR and PatternResearcher's
/// CUDA lane route, zero-scratch pointer refusal for the four scratch-using forms, prefix causality across four cut fractions,
/// and per-class cost profile gating <c>Spoof &lt;= 2.0x Typical</c> on both CoreCLR and CUDA.
/// </summary>
#pragma warning disable MA0051
[Collection("CudaCard")]
public sealed class ExpensiveWindowCudaProofTests
{
    private const int BlockSize = 128;
    private const int ParityLanes = 16;
    private const int ParityLongRows = 768;
    private const int CostRows = 4_096;
    private const int CostLanes = 16;
    private const int CostRounds = 5;
    private const double SpoofCostLimit = 2.0;

    private static readonly (string Identity, int SeriesArity, bool UsesScratch)[] Forms =
    [
        ("window.vector.rank@1", 1, false),
        ("window.statistics.pseudomedian@1", 1, true),
        ("window.statistics.kendall-tau-b@1", 2, true),
        ("window.statistics.spearman-correlation@1", 2, true),
        ("window.statistics.theil-sen-slope@1", 2, true),
        ("window.statistics.distance-correlation@1", 2, true)
    ];

    private static readonly int[] ParityWidths = [3, 12, 36, 89];

    private static readonly string[] ParityClasses =
    [
        ProductRouteBlocks.Typical,
        ProductRouteBlocks.Spoof,
        ProductRouteBlocks.Ties,
        ProductRouteBlocks.SignedZeros,
        ProductRouteBlocks.Mixed,
        ProductRouteBlocks.Invalid,
        "Raw",
        "Subnormal",
        "NearOverflow"
    ];

    private static readonly float[] ParityFills = [VectorBlockCalls.Fill, float.NaN];
    private static readonly float[] CutFractions = [0.1f, 0.4f, 0.7f, 0.95f];
    private static readonly string[] CausalClasses = [ProductRouteBlocks.Typical, ProductRouteBlocks.Spoof, ProductRouteBlocks.Ties, "Subnormal"];
    private static readonly string[] CostClasses = [ProductRouteBlocks.Typical, ProductRouteBlocks.Spoof, ProductRouteBlocks.Ties, ProductRouteBlocks.SignedZeros, ProductRouteBlocks.Mixed];

    /// <summary>
    /// Verifies bit-for-bit value and validity parity between CoreCLR and the CUDA lane route for all six forms and their
    /// <c>window-valid.*</c> siblings across widths, classes, fills, raw non-finite injections, and zero-row refusals.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CudaLaneRouteMatchesCoreCLRForExpensiveWindowForms()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var compared = 0;
        var zeroRowRefusals = 0;
        using var device = new VectorBlockDevice();
        for (var formIndex = 0; formIndex < Forms.Length; formIndex++)
        {
            var form = Forms[formIndex];
            for (var widthIndex = 0; widthIndex < ParityWidths.Length; widthIndex++)
            {
                var width = ParityWidths[widthIndex];
                zeroRowRefusals += CheckZeroRows(device, form.Identity, form.SeriesArity, width, failures);
                compared++;
                for (var classIndex = 0; classIndex < ParityClasses.Length; classIndex++)
                {
                    for (var fillIndex = 0; fillIndex < ParityFills.Length; fillIndex++)
                    {
                        CompareParityCell(
                            device,
                            form.Identity,
                            form.SeriesArity,
                            width,
                            ParityClasses[classIndex],
                            ParityFills[fillIndex],
                            (formIndex * 31) + (widthIndex * 7) + classIndex + fillIndex,
                            failures);
                        compared++;
                    }
                }
            }
        }

        Console.WriteLine(string.Create(
            CultureInfo.InvariantCulture,
            $"Expensive window CUDA parity: {compared} cells compared, {zeroRowRefusals} zero-row refusals pinned, {failures.Count} mismatches."));
        ProofBar.Fail("Expensive window CUDA parity", failures);
    }

    /// <summary>
    /// Verifies the scratch-pointer guard marks both the form and its <c>window-valid.*</c> sibling invalid without
    /// device fault when <c>scratch_pointer == 0</c> on the four scratch-using forms, while matching CoreCLR with the
    /// library's per-block scratch budget.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CudaLaneRouteRefusesZeroScratchPointerForScratchUsingExpensiveForms()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        var worker = new MathBlocksCUDAWorker();
        foreach (var (identity, arity, usesScratch) in Forms)
        {
            var perBlock = LibraryScratchBytesPerBlock(identity, arity, 21);
            var launchedPerBlock = CompiledLaunchScratchBytesPerBlock(worker, identity, arity, 21);
            if (perBlock != launchedPerBlock)
                failures.Add($"{identity}: PlanCUDA ScratchBytes ({perBlock}) != compiled launch ScratchBytesPerBlock ({launchedPerBlock}).");
            if (!usesScratch)
            {
                if (perBlock != 0)
                    failures.Add($"{identity}: expected 0 scratch bytes per block, got {perBlock}.");
                continue;
            }

            if (perBlock <= 0)
            {
                failures.Add($"{identity}: expected positive scratch bytes per block at width 21, got {perBlock}.");
                continue;
            }

            CheckZeroScratchCell(device, identity, arity, 21, perBlock, failures);
        }

        ProofBar.Fail("Expensive window zero-scratch guard", failures);
    }

    /// <summary>
    /// Verifies prefix causality on the CUDA lane route across four cut fractions for all six forms and their
    /// <c>window-valid.*</c> siblings.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CudaLaneRouteIsCausalForExpensiveWindowForms()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        foreach (var (identity, arity, _) in Forms)
        {
            foreach (var width in new[] { 5, 21 })
            {
                foreach (var className in CausalClasses)
                {
                    CheckCausalityCell(device, identity, arity, width, className, failures);
                }
            }
        }

        ProofBar.Fail("Expensive window CUDA causality", failures);
    }

    /// <summary>
    /// Measures per-row cost across classes on both CoreCLR (the allocation-free span route) and the CUDA lane route at
    /// widths 3 and 21, gating <c>Spoof &lt;= 2.0x Typical</c> on both routes.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void CoreCLRAndCudaSpoofCostStaysWithinTwiceTypicalForExpensiveWindowForms()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var table = new StringBuilder("route\tform\twidth\trows\tclass\tns_per_row\tratio_to_typical\n");
        using var device = new VectorBlockDevice();
        foreach (var (identity, arity, _) in Forms)
        {
            foreach (var width in new[] { 3, 21 })
            {
                MeasureCoreCLRCost(identity, arity, width, table, failures);
                MeasureCudaCost(device, identity, arity, width, table, failures);
            }
        }

        Console.WriteLine(table.ToString());
        ProofBar.Fail("Expensive window Spoof <= 2.0x Typical cost bar", failures);
    }

    private static string Sibling(string identity) => "window-valid." + identity["window.".Length..];

    private static VectorBlockCall Call(string identity, int width, bool withSibling) =>
        new(identity, "lane", identity, width, 0f, withSibling ? [identity, Sibling(identity)] : [identity], withSibling ? 2 : 1);

    private static MathBlockValue[][] BuildInputs(MathBlockValue[] series, int width, float fill, bool withSibling)
    {
        MathBlockValue[] formInputs = [.. series, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill)];
        if (!withSibling)
            return [formInputs];
        MathBlockValue[] siblingInputs = [.. series, MathBlockValue.Scalar(width)];
        return [formInputs, siblingInputs];
    }

    private static long LibraryScratchBytesPerBlock(string identity, int arity, int width)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var prototype = MathBlockValue.Vector(new float[BlockSize]);
        IReadOnlyList<MathBlockValue> inputs = arity == 2
            ? [prototype, prototype, MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]
            : [prototype, MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)];
        return contract.PlanCUDA(inputs, MathBlockDomainOptions.Default, BlockSize).ScratchBytes;
    }

    private static long CompiledLaunchScratchBytesPerBlock(MathBlocksCUDAWorker worker, string identity, int arity, int width)
    {
        var rows = Math.Max(width + 1, 512);
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = BuildColumn(ProductRouteBlocks.Typical, rows, 0, 0, secondOperand: false),
            ["fill"] = MathBlockValue.Scalar(0f)
        };
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = new List<int> { builder.Input("x", inputs["x"].Type) };
        if (arity == 2)
        {
            inputs["y"] = BuildColumn(ProductRouteBlocks.Typical, rows, 1, 1, secondOperand: true);
            nodes.Add(builder.Input("y", inputs["y"].Type));
        }

        nodes.Add(builder.Constant(MathBlockValue.Scalar(width)));
        nodes.Add(builder.Input("fill", MathBlockType.Scalar()));
        builder.Output("result", builder.Apply(contract.Identifier, contract.Version, nodes.ToArray()));
        using var program = worker.Compile(builder.Build(), inputs);
        var launch = Assert.Single(program.Launches, item => item.Operation.Contains(contract.Identifier, StringComparison.Ordinal));
        return launch.ScratchBytesPerBlock;
    }

    private static MathBlockValue[] BuildSeriesPair(string className, int arity, int rows, int lane, int seed)
    {
        var first = BuildColumn(className, rows, lane, seed, secondOperand: false);
        if (arity == 1)
            return [first];
        var second = BuildColumn(className, rows, lane + 5, seed + 17, secondOperand: true);
        return [first, second];
    }

    private static MathBlockValue BuildColumn(string className, int rows, int lane, int seed, bool secondOperand)
    {
        MathBlockValue source;
        if (string.Equals(className, "Subnormal", StringComparison.Ordinal))
        {
            source = MathBlockValue.Vector(VectorBlockCalls.Clean(ProofData.Series(ProofClass.Subnormal, rows, 104 + (secondOperand ? 20 : 0), 0, true)));
        }
        else if (string.Equals(className, "NearOverflow", StringComparison.Ordinal))
        {
            source = MathBlockValue.Vector(VectorBlockCalls.Clean(ProofData.Series(ProofClass.NearOverflow, rows, 103 + (secondOperand ? 20 : 0), 0, true)));
        }
        else if (string.Equals(className, ProductRouteBlocks.Spoof, StringComparison.Ordinal))
        {
            var spoof = ProofSpoofMarketData.Get();
            var raw = secondOperand ? spoof.Volume : spoof.Close;
            source = MathBlockValue.Vector(ProofSets.Tile(raw, rows, secondOperand ? 1 : 0));
        }
        else
        {
            var operands = ProductRouteBlocks.Required("vector.add@1", className, rows);
            source = operands[secondOperand ? 1 : 0];
        }

        if (!source.IsValid || rows == 0)
            return source;
        var values = source.AsVector().ToArray();
        var shifted = new float[rows];
        var offset = (int)((((long)lane * 37) + ((long)seed * 101)) % rows);
        var random = new Random((seed * 7919) + lane + (secondOperand ? 97 : 0));
        var noisy = string.Equals(className, ProductRouteBlocks.Typical, StringComparison.Ordinal)
            || string.Equals(className, ProductRouteBlocks.Spoof, StringComparison.Ordinal);
        for (var row = 0; row < rows; row++)
        {
            var value = values[(row + offset) % rows];
            shifted[row] = noisy ? value * (1f + ((random.NextSingle() - 0.5f) * 0.02f)) : value;
        }

        return MathBlockValue.Vector(shifted);
    }

    private static int LaneRowCount(int width, int index)
    {
        int[] edges = [1, Math.Max(1, width - 1), width, width + 1, ParityLongRows];
        var count = edges[index % edges.Length];
        return count == ParityLongRows ? ParityLongRows + ((index * 13) % 97) : count;
    }

    private static int CheckZeroRows(VectorBlockDevice device, string identity, int arity, int width, List<string> failures)
    {
        var call = Call(identity, width, withSibling: true);
        var emptySeries = BuildSeriesPair(ProductRouteBlocks.Typical, arity, 0, 0, 0);
        var inputs = BuildInputs(emptySeries, width, VectorBlockCalls.Fill, withSibling: true);
        MathBlockValue[] expected =
        [
            MathBlockCudaDeviceModule.GetOperation(call.Contracts[0]).EvaluateCoreCLR(inputs[0]),
            MathBlockCudaDeviceModule.GetOperation(call.Contracts[1]).EvaluateCoreCLR(inputs[1])
        ];
        try
        {
            using var run = new VectorBlockRun(device, call, inputs, inputs);
            var actual = run.Execute();
            for (var step = 0; step < actual.Length; step++)
            {
                var difference = LogicBlocks.Difference(expected[step], actual[step]);
                if (difference is not null)
                    failures.Add($"{identity} w={width} zero rows step={call.Contracts[step]}: {difference}");
            }

            return 0;
        }
        catch (InvalidOperationException exception) when (exception.Message.Contains("row authority", StringComparison.Ordinal))
        {
            return 1;
        }
    }

    private static void CompareParityCell(
        VectorBlockDevice device,
        string identity,
        int arity,
        int width,
        string className,
        float fill,
        int seed,
        List<string> failures)
    {
        var raw = string.Equals(className, "Raw", StringComparison.Ordinal);
        var call = Call(identity, width, withSibling: true);
        var perBlock = LibraryScratchBytesPerBlock(identity, arity, width);
        var runs = new VectorBlockRun[ParityLanes];
        var expected = new MathBlockValue[ParityLanes][];
        var counts = new int[ParityLanes];
        try
        {
            for (var lane = 0; lane < ParityLanes; lane++)
            {
                counts[lane] = LaneRowCount(width, lane + seed);
                var series = BuildSeriesPair(raw ? ProductRouteBlocks.Typical : className, arity, counts[lane], lane, seed);
                var prototype = BuildSeriesPair(ProductRouteBlocks.Typical, arity, counts[lane], 0, 0);
                var coreSeries = raw
                    ? series.Select((item, idx) => idx == 0 ? MathBlockValue.Invalid(item.Type, "A row is not finite.") : item).ToArray()
                    : series;
                var coreInputs = BuildInputs(coreSeries, width, fill, withSibling: true);
                expected[lane] =
                [
                    MathBlockCudaDeviceModule.GetOperation(call.Contracts[0]).EvaluateCoreCLR(coreInputs[0]),
                    MathBlockCudaDeviceModule.GetOperation(call.Contracts[1]).EvaluateCoreCLR(coreInputs[1])
                ];
                runs[lane] = new VectorBlockRun(
                    device,
                    call,
                    BuildInputs(series, width, fill, withSibling: true),
                    BuildInputs(prototype, width, VectorBlockCalls.Fill, withSibling: true),
                    [perBlock, perBlock]);
                if (raw)
                {
                    var badRow = new[] { 0, counts[lane] / 2, counts[lane] - 1 }[(lane + seed) % 3];
                    var badValue = ((lane + seed) & 1) == 0 ? float.NaN : float.PositiveInfinity;
                    runs[lane].SetInputRow(0, 0, badRow, badValue);
                    runs[lane].SetInputRow(1, 0, badRow, badValue);
                }
            }

            using var grid = new LaneGrid(device, runs, 2, BlockSize);
            grid.Execute();
            for (var lane = 0; lane < ParityLanes; lane++)
            {
                var actual = runs[lane].Download();
                for (var step = 0; step < 2; step++)
                {
                    var difference = LogicBlocks.Difference(expected[lane][step], actual[step]);
                    if (difference is not null)
                    {
                        failures.Add(string.Create(
                            CultureInfo.InvariantCulture,
                            $"{identity} w={width} class={className} fill={fill} lane={lane} rows={counts[lane]} step={call.Contracts[step]}: {difference}"));
                    }
                }
            }
        }
        finally
        {
            for (var lane = 0; lane < runs.Length; lane++)
                runs[lane]?.Dispose();
        }
    }

    private static void CheckZeroScratchCell(
        VectorBlockDevice device,
        string identity,
        int arity,
        int width,
        long perBlock,
        List<string> failures)
    {
        var call = Call(identity, width, withSibling: true);
        var series = BuildSeriesPair(ProductRouteBlocks.Typical, arity, 512, 0, 11);
        var inputs = BuildInputs(series, width, VectorBlockCalls.Fill, withSibling: true);
        var expectedForm = MathBlockCudaDeviceModule.GetOperation(call.Contracts[0]).EvaluateCoreCLR(inputs[0]);
        var expectedSibling = MathBlockCudaDeviceModule.GetOperation(call.Contracts[1]).EvaluateCoreCLR(inputs[1]);

        using (var control = new VectorBlockRun(device, call, inputs, inputs, [perBlock, perBlock]))
        using (var controlGrid = new LaneGrid(device, [control], 2, BlockSize))
        {
            controlGrid.Execute();
            var actual = control.Download();
            var formDiff = LogicBlocks.Difference(expectedForm, actual[0]);
            var siblingDiff = LogicBlocks.Difference(expectedSibling, actual[1]);
            if (formDiff is not null)
                failures.Add($"{identity} control form: {formDiff}");
            if (siblingDiff is not null)
                failures.Add($"{identity} control sibling: {siblingDiff}");
        }

        using (var zero = new VectorBlockRun(device, call, inputs, inputs, [0L, 0L]))
        using (var zeroGrid = new LaneGrid(device, [zero], 2, BlockSize))
        {
            zeroGrid.Execute();
            var actual = zero.Download();
            if (actual[0].IsValid || actual[1].IsValid)
                failures.Add($"{identity}: expected invalid outputs with 0 scratch bytes, got ({actual[0].IsValid}, {actual[1].IsValid}).");
        }
    }

    private static void CheckCausalityCell(
        VectorBlockDevice device,
        string identity,
        int arity,
        int width,
        string className,
        List<string> failures)
    {
        const int lanes = 8;
        const int rows = 512;
        var call = Call(identity, width, withSibling: true);
        var perBlock = LibraryScratchBytesPerBlock(identity, arity, width);
        var baseSeries = new MathBlockValue[lanes][];
        for (var lane = 0; lane < lanes; lane++)
            baseSeries[lane] = BuildSeriesPair(className, arity, rows, lane, width * 13);
        var baseline = ExecuteCausalGrid(device, call, baseSeries, width, perBlock);

        for (var cutIndex = 0; cutIndex < CutFractions.Length; cutIndex++)
        {
            var cut = Math.Clamp((int)((rows - 1) * CutFractions[cutIndex]), 0, rows - 2);
            var perturbed = new MathBlockValue[lanes][];
            for (var lane = 0; lane < lanes; lane++)
            {
                perturbed[lane] = new MathBlockValue[arity];
                for (var operand = 0; operand < arity; operand++)
                    perturbed[lane][operand] = PerturbAfter(baseSeries[lane][operand], cut, (cutIndex * 97) + (lane * 11) + operand);
            }

            var changed = ExecuteCausalGrid(device, call, perturbed, width, perBlock);
            for (var lane = 0; lane < lanes; lane++)
                ComparePrefix(baseline[lane], changed[lane], cut, $"{identity} w={width} class={className} lane={lane} cut={cut}", failures);
        }
    }

    private static MathBlockValue[][] ExecuteCausalGrid(
        VectorBlockDevice device,
        VectorBlockCall call,
        MathBlockValue[][] laneSeries,
        int width,
        long perBlock)
    {
        var runs = new VectorBlockRun[laneSeries.Length];
        try
        {
            var prototype = BuildSeriesPair(ProductRouteBlocks.Typical, laneSeries[0].Length, 512, 0, 0);
            for (var lane = 0; lane < runs.Length; lane++)
            {
                runs[lane] = new VectorBlockRun(
                    device,
                    call,
                    BuildInputs(laneSeries[lane], width, VectorBlockCalls.Fill, withSibling: true),
                    BuildInputs(prototype, width, VectorBlockCalls.Fill, withSibling: true),
                    [perBlock, perBlock]);
            }

            using var grid = new LaneGrid(device, runs, 2, BlockSize);
            grid.Execute();
            var outputs = new MathBlockValue[runs.Length][];
            for (var lane = 0; lane < runs.Length; lane++)
                outputs[lane] = runs[lane].Download();
            return outputs;
        }
        finally
        {
            for (var lane = 0; lane < runs.Length; lane++)
                runs[lane]?.Dispose();
        }
    }

    private static MathBlockValue PerturbAfter(MathBlockValue column, int cut, int seed)
    {
        var values = column.AsVector().ToArray();
        var random = new Random(seed);
        for (var row = cut + 1; row < values.Length; row++)
        {
            var updated = (values[row] * ((random.NextSingle() * 3f) - 1.5f)) + (random.NextSingle() * 5f) + 0.25f;
            values[row] = Math.Clamp(updated, -float.MaxValue, float.MaxValue);
        }

        return MathBlockValue.Vector(values);
    }

    private static void ComparePrefix(MathBlockValue[] before, MathBlockValue[] after, int cut, string label, List<string> failures)
    {
        if (!before[0].IsValid || !after[0].IsValid || !before[1].IsValid || !after[1].IsValid)
        {
            if (before[0].IsValid != after[0].IsValid || before[1].IsValid != after[1].IsValid)
                failures.Add($"{label}: whole-vector validity changed ({before[0].IsValid}/{before[1].IsValid} vs {after[0].IsValid}/{after[1].IsValid}).");
            return;
        }

        var v0 = before[0].AsVector().ToArray();
        var v1 = after[0].AsVector().ToArray();
        var f0 = before[1].AsBooleanVector().ToArray();
        var f1 = after[1].AsBooleanVector().ToArray();
        for (var row = 0; row <= cut; row++)
        {
            if (BitConverter.SingleToInt32Bits(v0[row]) != BitConverter.SingleToInt32Bits(v1[row]) || f0[row] != f1[row])
            {
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: row {row} changed after future perturbation."));
                return;
            }
        }
    }

    private static void MeasureCoreCLRCost(string identity, int arity, int width, StringBuilder table, List<string> failures)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var output = new float[CostRows];
        var domain = MathBlockDomainOptions.Default;
        var inputsByClass = new MathBlockValue[CostClasses.Length][];
        for (var index = 0; index < CostClasses.Length; index++)
        {
            var series = BuildSeriesPair(CostClasses[index], arity, CostRows, 0, 29);
            inputsByClass[index] = [.. series, MathBlockValue.Scalar(width), MathBlockValue.Scalar(VectorBlockCalls.Fill)];
            _ = contract.EvaluateCoreCLR(inputsByClass[index], output, domain);
        }

        var times = new double[CostClasses.Length][];
        for (var index = 0; index < CostClasses.Length; index++)
            times[index] = new double[CostRounds];
        for (var round = 0; round < CostRounds; round++)
        {
            for (var step = 0; step < CostClasses.Length; step++)
            {
                var classIndex = (round + step) % CostClasses.Length;
                var start = Stopwatch.GetTimestamp();
                _ = contract.EvaluateCoreCLR(inputsByClass[classIndex], output, domain);
                times[classIndex][round] = Stopwatch.GetElapsedTime(start).TotalNanoseconds / CostRows;
            }
        }

        RecordClassTimings("coreclr-span", identity, width, times, table, failures);
    }

    private static void MeasureCudaCost(
        VectorBlockDevice device,
        string identity,
        int arity,
        int width,
        StringBuilder table,
        List<string> failures)
    {
        var call = Call(identity, width, withSibling: false);
        var perBlock = LibraryScratchBytesPerBlock(identity, arity, width);
        var prototype = BuildSeriesPair(ProductRouteBlocks.Typical, arity, CostRows, 0, 0);
        var times = new double[CostClasses.Length][];
        for (var classIndex = 0; classIndex < CostClasses.Length; classIndex++)
        {
            var series = BuildSeriesPair(CostClasses[classIndex], arity, CostRows, 0, 29);
            var runs = new VectorBlockRun[CostLanes];
            try
            {
                for (var lane = 0; lane < CostLanes; lane++)
                {
                    runs[lane] = new VectorBlockRun(
                        device,
                        call,
                        BuildInputs(series, width, VectorBlockCalls.Fill, withSibling: false),
                        BuildInputs(prototype, width, VectorBlockCalls.Fill, withSibling: false),
                        [perBlock]);
                }

                using var grid = new LaneGrid(device, runs, 1, BlockSize);
                var perRow = grid.Nanoseconds() / CostRows;
                times[classIndex] = [perRow];
            }
            finally
            {
                for (var lane = 0; lane < runs.Length; lane++)
                    runs[lane]?.Dispose();
            }
        }

        RecordClassTimings("cuda-lane", identity, width, times, table, failures);
    }

    private static void RecordClassTimings(
        string route,
        string identity,
        int width,
        double[][] times,
        StringBuilder table,
        List<string> failures)
    {
        var medians = new double[CostClasses.Length];
        for (var index = 0; index < CostClasses.Length; index++)
        {
            Array.Sort(times[index]);
            medians[index] = times[index][times[index].Length / 2];
        }

        var typical = medians[0];
        for (var index = 0; index < CostClasses.Length; index++)
        {
            var ratio = medians[index] / typical;
            table.Append(string.Create(
                CultureInfo.InvariantCulture,
                $"{route}\t{identity}\t{width}\t{CostRows}\t{CostClasses[index]}\t{medians[index]:F3}\t{ratio:F2}\n"));
            if (string.Equals(CostClasses[index], ProductRouteBlocks.Spoof, StringComparison.Ordinal) && !(ratio <= SpoofCostLimit))
            {
                failures.Add(string.Create(
                    CultureInfo.InvariantCulture,
                    $"{route} {identity} w={width}: Spoof cost {medians[index]:F3} ns/row is {ratio:F2}x Typical ({typical:F3} ns/row), limit {SpoofCostLimit:F2}x."));
            }
        }
    }
}
#pragma warning restore MA0051
