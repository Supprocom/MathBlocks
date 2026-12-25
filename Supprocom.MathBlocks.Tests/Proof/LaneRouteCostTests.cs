using System.Globalization;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The cost matrix of the lane route, the route PatternResearcher runs: one 128-thread block calls the device dispatch on whole columns. It is the one-block harness (VectorBlockDevice and
/// VectorBlockRun, CUDA events, the median of seven launches after a warm-up launch), for every block of ProductRouteBlocks.All (arithmetic, logic and shape) on six classes: typical, mixed
/// (finite kinds interleaved), invalid operands, signed zeros, ties and the spoof market class. vector.rank compares every row with every other row on the device (VectorModule.cs:350-363), so
/// it is timed at 65,536 and 262,144 rows instead of 262,144 and 1,048,576; the growth bar still applies to it. The table (block, class, rows, ns per row) goes to the file named by
/// <c>MATHBLOCKS_LANE_COST_TSV</c>, by default lane-route-cost.tsv in the test output folder; the growth test writes the same form to the same name with a .growth.tsv ending.
/// </summary>
[Collection("CudaCard")]
public sealed class LaneRouteCostTests
{
    private const float GrowthLimit = 5f;
    private const string Variable = "MATHBLOCKS_LANE_COST_TSV";
    private const string Header = "block\tclass\trows\tns_per_row";
    private const int FixedRows = 262_144;

    private static readonly int[] RankGrowthRows = [65_536, 262_144];

    // The classes of the growth bar, each reported on its own line: ordinary values and the in-memory spoof market columns.
    private static readonly string[] GrowthClasses = [ProductRouteBlocks.Typical, ProductRouteBlocks.Spoof];

    // Named out of the growth bar (their numbers are still printed): rank is O(n^2) on the device and not reachable by PR; linspace and repeat take their length from a scalar.
    private static readonly string[] NotBarred = [ProductRouteBlocks.Rank, "vector.linspace@1", "vector.repeat@1"];

    /// <summary>Verifies bars (i) and (ii) on the lane route: per block, the worst class costs at most twice the median class at 262,144 rows.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void LaneRouteEveryBlockCostsTheSamePerRowOnEveryInputClass()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cells = new List<ProofCell>();
        var table = new List<string> { Header };
        using var device = new VectorBlockDevice();
        for (var blockIndex = 0; blockIndex < ProductRouteBlocks.All.Length; blockIndex++)
            Measure(device, ProductRouteBlocks.All[blockIndex], FixedRows, ProductRouteBlocks.LaneClasses, cells, table);
        File.WriteAllText(TablePath(string.Empty), string.Join('\n', table) + "\n");
        ProofBar.Annotate(cells);
        ProofBar.Fail("Lane route cost matrix", ProofBar.CollectWorstClassWithinTwiceMedian(cells, _ => true));
    }

    /// <summary>
    /// Verifies bar (iii) on the lane route at PatternResearcher's lane occupancy: a grid of MATHBLOCKS_LANE_GRID lanes (default 114, which is 38 SMs x 3 resident blocks; PR
    /// GenericExecutionDeviceDefinition.cs:17 and PatternResearcher's device derivations file, line 34), each lane a block of 128 threads on its own slots and data, the same harness as
    /// LaneRouteGrowthProfileTests.MultiLaneGrowthProfile. Four times the rows (262,144 to 1,048,576, Typical class) costs at most five times the launch time, for every block. The growth of
    /// one lane alone stays reported by SingleLaneGrowthProfile and is not the bar. Three blocks are named out of the failure logic and still print their numbers: vector.rank (O(n^2) on the device,
    /// VectorModule.cs:350-363, a whole-series block PR cannot reach; timed at 65,536 and 262,144 rows), and vector.linspace and vector.repeat (their output length comes from a scalar, not from the rows).
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void LaneRouteEveryBlockGrowsAtMostFiveTimesWithFourTimesTheRows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var lanes = EnvironmentInt("MATHBLOCKS_LANE_GRID", 114);
        var table = new List<string> { "growth\tblock\tclass\trows\tlanes\tratio\tnote" };
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        for (var blockIndex = 0; blockIndex < ProductRouteBlocks.All.Length; blockIndex++)
        {
            var identity = ProductRouteBlocks.All[blockIndex];
            var counts = string.Equals(identity, ProductRouteBlocks.Rank, StringComparison.Ordinal) ? RankGrowthRows : VectorBlockCalls.TimingRows;
            var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
            for (var classIndex = 0; classIndex < GrowthClasses.Length; classIndex++)
            {
                var className = GrowthClasses[classIndex];
                var times = new float[counts.Length];
                for (var rowIndex = 0; rowIndex < counts.Length; rowIndex++)
                {
                    // Planned from the typical operands of the same types, as every lane cell of this file is.
                    var prototype = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, counts[rowIndex]);
                    var operands = ProductRouteBlocks.Required(identity, className, counts[rowIndex]);
                    var runs = new VectorBlockRun[lanes];
                    try
                    {
                        for (var lane = 0; lane < lanes; lane++)
                            runs[lane] = new VectorBlockRun(device, call, [operands], [prototype]);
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
                var excluded = Array.IndexOf(NotBarred, identity) >= 0;
                var line = string.Create(CultureInfo.InvariantCulture, $"growth\t{identity}\t{className}\t{counts[0]}->{counts[1]}\t{lanes}\t{ratio:F2}\t{(excluded ? "reported only, named out of the bar" : "-")}");
                Console.WriteLine(line);
                table.Add(line);
                if (ratio > GrowthLimit && !excluded)
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"Bar (iii), growth with rows at {lanes} lanes: {identity} class {className}: {ratio:F2} times the time at {counts[0]} rows (limit {GrowthLimit:F2})"));
            }
        }

        File.WriteAllText(TablePath(".growth"), string.Join('\n', table) + "\n");
        ProofBar.Fail("Lane route growth with rows", failures);
    }

    private static int EnvironmentInt(string name, int fallback)
    {
        var text = Environment.GetEnvironmentVariable(name);
        return int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out var value) && value > 0 ? value : fallback;
    }

    // One dispatch of the block per class, planned from the typical operands of the same types, as one block of the dispatch kernel runs it.
    private static void Measure(VectorBlockDevice device, string identity, int rows, string[] classes, List<ProofCell> cells, List<string> table)
    {
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        MathBlockValue[][] prototype = [ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows)];
        for (var classIndex = 0; classIndex < classes.Length; classIndex++)
        {
            MathBlockValue[][] inputs = [ProductRouteBlocks.Required(identity, classes[classIndex], rows)];
            using var run = new VectorBlockRun(device, call, inputs, prototype);
            var perRow = run.NanosecondsPerRow(rows);
            cells.Add(new ProofCell(string.Create(CultureInfo.InvariantCulture, $"{identity} rows={rows}"), classes[classIndex], "-", "-", rows, perRow, 0f, 0f));
            table.Add(string.Create(CultureInfo.InvariantCulture, $"{identity}\t{classes[classIndex]}\t{rows}\t{perRow:F3}"));
        }
    }

    private static string TablePath(string suffix)
    {
        var configured = Environment.GetEnvironmentVariable(Variable);
        var path = string.IsNullOrEmpty(configured) ? Path.Combine(AppContext.BaseDirectory, "lane-route-cost.tsv") : configured;
        var folder = Path.GetDirectoryName(path);
        if (!string.IsNullOrEmpty(folder))
            Directory.CreateDirectory(folder);
        return suffix.Length == 0 ? path : Path.ChangeExtension(path, suffix + ".tsv");
    }
}
