using System.Globalization;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The per-row cost matrix of the logic blocks on the plain device route: every block on every input class of the proof matrix (typical, counts, extreme, near-overflow, subnormal,
/// invalid, domain edge, mixed, and the spoof market columns), timed with CUDA events as the median of seven launches after a warm-up launch. A vector block is timed in
/// nanoseconds per row at 262,144 and 1,048,576 rows. A scalar or Boolean block takes one value per dispatch, so it is timed in nanoseconds per dispatch over 2,048 dispatches of one class.
/// The scalar classes keep NaN and the infinities (such an operand is an invalid value); the vector classes replace them by zero, as the host does. The matrix goes to logic-blocks-cost.tsv.
/// boolean-vector.any and boolean-vector.all are whole-vector reducers with no window form.
/// </summary>
[Collection("CudaCard")]
public sealed class LogicBlockCostTests
{
    private const int Dispatches = 2048;
    private const string Reference = "vector.subtract@1";

    /// <summary>Verifies bars (i) and (ii): per block, the worst class (the mixed warp among them) costs at most twice the median class. Every class is measured at both row counts.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void TheLogicBlocksCostTheSamePerRowOnEveryInputClass()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cells = new List<ProofCell>();
        var table = new List<string> { "identity\tclass\trows\tns_per_row" };
        using var device = new VectorBlockDevice();
        for (var identityIndex = 0; identityIndex < LogicBlocks.All.Length; identityIndex++)
        {
            var identity = LogicBlocks.All[identityIndex];
            if (LogicBlocks.IsScalarKind(identity))
            {
                Measure(device, identity, Dispatches, scalar: true, cells, table);
                continue;
            }

            for (var rowIndex = 0; rowIndex < VectorBlockCalls.TimingRows.Length; rowIndex++)
                Measure(device, identity, VectorBlockCalls.TimingRows[rowIndex], scalar: false, cells, table);
        }

        _ = ProofReport.WriteText("logic-blocks-cost.tsv", string.Join('\n', table) + "\n");
        ProofBar.Annotate(cells);
        ProofBar.Fail("Logic block cost matrix", ProofBar.CollectWorstClassWithinTwiceMedian(cells, _ => true));
    }

    /// <summary>
    /// Verifies bar (iii) for the vector blocks at PatternResearcher's lane occupancy (MATHBLOCKS_LANE_GRID, default 114 = 38 SMs x 3 blocks): the time at 1,048,576 rows is at most five times
    /// the time at 262,144 rows across Typical and Spoof. The growth of vector.subtract@1 is measured in the same run and is reported only (console and logic-blocks-growth.tsv).
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void TheLogicBlocksGrowAtMostFiveTimesWithFourTimesTheRows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var lanes = EnvironmentInt("MATHBLOCKS_LANE_GRID", 114);
        var table = new List<string> { "growth\tidentity\tclass\trows\tlanes\tratio" };
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        string[] identities = [Reference, .. LogicBlocks.All.Where(identity => !LogicBlocks.IsScalarKind(identity))];
        string[] classes = [nameof(ProofClass.Typical), ProductRouteBlocks.Spoof];
        for (var identityIndex = 0; identityIndex < identities.Length; identityIndex++)
        {
            var identity = identities[identityIndex];
            for (var classIndex = 0; classIndex < classes.Length; classIndex++)
                MeasureGridGrowth(device, identity, classes[classIndex], lanes, table, failures);
        }

        _ = ProofReport.WriteText("logic-blocks-growth.tsv", string.Join('\n', table) + "\n");
        ProofBar.Fail("Logic block growth with rows", failures);
    }

    private static void MeasureGridGrowth(VectorBlockDevice device, string identity, string className, int lanes, List<string> table, List<string> failures)
    {
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        var times = new float[VectorBlockCalls.TimingRows.Length];
        for (var rowIndex = 0; rowIndex < VectorBlockCalls.TimingRows.Length; rowIndex++)
        {
            var rows = VectorBlockCalls.TimingRows[rowIndex];
            var set = ProofSets.ForRows(rows, includeSpoof: true).First(candidate => string.Equals(candidate.Name, className, StringComparison.Ordinal));
            var operands = LogicBlocks.VectorInputs(identity, VectorBlockCalls.Clean(set.First), VectorBlockCalls.Clean(set.Second));
            var runs = new VectorBlockRun[lanes];
            try
            {
                for (var lane = 0; lane < lanes; lane++)
                    runs[lane] = new VectorBlockRun(device, call, [operands], [operands]);
                using var grid = new LaneGrid(device, runs, 1, 128);
                times[rowIndex] = grid.Nanoseconds();
            }
            finally
            {
                for (var lane = 0; lane < lanes; lane++)
                    runs[lane]?.Dispose();
            }
        }

        var ratio = times[1] / times[0];
        var line = string.Create(CultureInfo.InvariantCulture, $"growth\t{identity}\t{className}\t{VectorBlockCalls.TimingRows[0]}->{VectorBlockCalls.TimingRows[1]}\t{lanes}\t{ratio:F2}");
        Console.WriteLine(line);
        table.Add(line);
        if (!string.Equals(identity, Reference, StringComparison.Ordinal) && ratio > 5f)
            failures.Add(string.Create(CultureInfo.InvariantCulture, $"Bar (iii), growth with rows at {lanes} lanes: {identity} class {className}: {ratio:F2} times the time at {VectorBlockCalls.TimingRows[0]} rows (limit 5.00)"));
    }

    private static int EnvironmentInt(string name, int fallback)
    {
        var text = Environment.GetEnvironmentVariable(name);
        return int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out var value) && value > 0 ? value : fallback;
    }

    private static void Measure(VectorBlockDevice device, string identity, int rows, bool scalar, List<ProofCell> cells, List<string> table)
    {
        var sets = ProofSets.ForRows(rows, includeSpoof: true);
        for (var setIndex = 0; setIndex < sets.Length; setIndex++)
        {
            var set = sets[setIndex];
            var inputs = scalar ? ScalarSteps(identity, set, rows) : [LogicBlocks.VectorInputs(identity, VectorBlockCalls.Clean(set.First), VectorBlockCalls.Clean(set.Second))];
            var steps = inputs.Length;
            var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [.. Enumerable.Repeat(identity, steps)], steps);
            using var run = new VectorBlockRun(device, call, inputs, LogicBlocks.Prototypes(inputs));
            var nanoseconds = run.NanosecondsPerRow(rows);
            var operation = string.Create(CultureInfo.InvariantCulture, $"{identity} rows={rows}");
            cells.Add(new ProofCell(operation, set.Name, "-", "-", rows, nanoseconds, 0f, 0f));
            table.Add(string.Create(CultureInfo.InvariantCulture, $"{identity}\t{set.Name}\t{rows}\t{nanoseconds:F3}"));
        }
    }

    // One dispatch per row of the class: the operands are the class values at the row (the second operand's third value is the next row's).
    private static MathBlockValue[][] ScalarSteps(string identity, ProofSet set, int steps)
    {
        var inputs = new MathBlockValue[steps][];
        for (var step = 0; step < steps; step++)
            inputs[step] = LogicBlocks.ScalarInputs(identity, set.First[step], set.Second[step], set.Second[(step + 1) % steps]);
        return inputs;
    }
}
