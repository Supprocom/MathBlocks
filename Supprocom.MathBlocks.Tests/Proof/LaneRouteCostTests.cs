using System.Globalization;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The cost matrix of the lane route, the route PatternResearcher runs: one 128-thread block calls the device dispatch on whole columns. It is the one-block harness (VectorBlockDevice and
/// VectorBlockRun, CUDA events, the median of seven launches after a warm-up launch), for every block of ProductRouteBlocks.All (arithmetic, logic and shape) on six classes: typical, mixed
/// (finite kinds interleaved), invalid operands, signed zeros, ties and the spoof market class. vector.rank compares every row with every other row on the device (VectorModule.cs:350-363), so
/// it is timed at 65,536 and 262,144 rows instead of 262,144 and 1,048,576; the growth bar still applies to it. The table (block, class, rows, ns per row) goes to the file named by
/// <c>MATHBLOCKS_LANE_COST_TSV</c>, by default lane-route-cost.tsv in the test output folder; the growth test writes the same form to the same name with a .growth.tsv ending.
/// </summary>
public sealed class LaneRouteCostTests
{
    private const float GrowthLimit = 5f;
    private const string Variable = "MATHBLOCKS_LANE_COST_TSV";
    private const string Header = "block\tclass\trows\tns_per_row";
    private const int FixedRows = 262_144;

    private static readonly int[] RankGrowthRows = [65_536, 262_144];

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

    /// <summary>Verifies bar (iii) on the lane route: four times the rows costs at most five times the time, on the typical class, for every block (vector.rank at 65,536 and 262,144 rows).</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void LaneRouteEveryBlockGrowsAtMostFiveTimesWithFourTimesTheRows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var table = new List<string> { Header };
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        for (var blockIndex = 0; blockIndex < ProductRouteBlocks.All.Length; blockIndex++)
        {
            var identity = ProductRouteBlocks.All[blockIndex];
            var counts = string.Equals(identity, ProductRouteBlocks.Rank, StringComparison.Ordinal) ? RankGrowthRows : VectorBlockCalls.TimingRows;
            var cells = new List<ProofCell>();
            for (var rowIndex = 0; rowIndex < counts.Length; rowIndex++)
                Measure(device, identity, counts[rowIndex], [ProductRouteBlocks.Typical], cells, table);
            var ratio = cells[1].NanosecondsPerRow * counts[1] / (cells[0].NanosecondsPerRow * counts[0]);
            var line = string.Create(CultureInfo.InvariantCulture, $"growth\t{identity}\t{counts[0]}->{counts[1]}\t{ratio:F2}");
            Console.WriteLine(line);
            table.Add(line);
            if (ratio > GrowthLimit)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"Bar (iii), growth with rows: {identity}: {ratio:F2} times the time at {counts[0]} rows (limit {GrowthLimit:F2})"));
        }

        File.WriteAllText(TablePath(".growth"), string.Join('\n', table) + "\n");
        ProofBar.Fail("Lane route growth with rows", failures);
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
