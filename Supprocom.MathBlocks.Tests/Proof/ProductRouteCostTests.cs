using System.Globalization;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The cost matrix of the product route: every vector arithmetic and logic block, built and run through the public MathBlocksCUDAProgram (the route consumers use, with the grid that
/// program launches), on five input classes (typical finite, invalid operands, a mixed row-by-row class, signed zeros, ties). One launch of the resident graph is timed from the launch to its
/// synchronization (the graph holds the upload copy, the kernels and the download copy; the host's writing of the operands is not timed), as the median of seven launches after one warm-up launch.
/// The table (block, class, rows, median ns, ns per row) goes to the file named by <c>MATHBLOCKS_PRODUCT_COST_TSV</c>, by default product-route-cost.tsv in the test output folder; the growth
/// test writes the same table form to the same name with a .growth.tsv ending.
/// </summary>
[Collection("CudaCard")]
public sealed class ProductRouteCostTests
{
    private const int Samples = 7;
    private const float GrowthLimit = 5f;
    private const string Variable = "MATHBLOCKS_PRODUCT_COST_TSV";
    private const string Header = "block\tclass\trows\tmedian_ns\tns_per_row";

    /// <summary>Verifies bars (i) and (ii) on the product route: per block and row count, the worst class costs at most twice the median class.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void EveryBlockCostsTheSamePerRowOnEveryInputClassThroughTheProgram()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cells = new List<ProofCell>();
        var table = new List<string> { Header };
        for (var blockIndex = 0; blockIndex < ProductRouteBlocks.CostBlocks.Length; blockIndex++)
        {
            for (var rowIndex = 0; rowIndex < VectorBlockCalls.TimingRows.Length; rowIndex++)
                Measure(ProductRouteBlocks.CostBlocks[blockIndex], VectorBlockCalls.TimingRows[rowIndex], ProductRouteBlocks.Classes, cells, table);
        }

        File.WriteAllText(TablePath(string.Empty), string.Join('\n', table) + "\n");
        ProofBar.Annotate(cells);
        ProofBar.Fail("Product route cost matrix", ProofBar.CollectWorstClassWithinTwiceMedian(cells, _ => true));
    }

    /// <summary>Verifies bar (iii) on the product route, for arithmetic and logic blocks alike: 1,048,576 rows cost at most five times the time at 262,144 rows, on the typical class.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void EveryBlockGrowsAtMostFiveTimesWithFourTimesTheRowsThroughTheProgram()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cells = new List<ProofCell>();
        var table = new List<string> { Header };
        for (var blockIndex = 0; blockIndex < ProductRouteBlocks.CostBlocks.Length; blockIndex++)
        {
            for (var rowIndex = 0; rowIndex < VectorBlockCalls.TimingRows.Length; rowIndex++)
                Measure(ProductRouteBlocks.CostBlocks[blockIndex], VectorBlockCalls.TimingRows[rowIndex], [ProductRouteBlocks.Typical], cells, table);
        }

        var failures = new List<string>();
        for (var blockIndex = 0; blockIndex < ProductRouteBlocks.CostBlocks.Length; blockIndex++)
        {
            var identity = ProductRouteBlocks.CostBlocks[blockIndex];
            var small = cells.First(cell => string.Equals(cell.Operation, Operation(identity, VectorBlockCalls.TimingRows[0]), StringComparison.Ordinal));
            var large = cells.First(cell => string.Equals(cell.Operation, Operation(identity, VectorBlockCalls.TimingRows[1]), StringComparison.Ordinal));
            var ratio = large.NanosecondsPerRow * VectorBlockCalls.TimingRows[1] / (small.NanosecondsPerRow * VectorBlockCalls.TimingRows[0]);
            var line = string.Create(CultureInfo.InvariantCulture, $"growth\t{identity}\t{ratio:F2}");
            Console.WriteLine(line);
            table.Add(line);
            if (ratio > GrowthLimit)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"Bar (iii), growth with rows: {identity}: {ratio:F2} times the time at {VectorBlockCalls.TimingRows[0]} rows (limit {GrowthLimit:F2})"));
        }

        File.WriteAllText(TablePath(".growth"), string.Join('\n', table) + "\n");
        ProofBar.Fail("Product route growth with rows", failures);
    }

    private static string Operation(string identity, int rows) => string.Create(CultureInfo.InvariantCulture, $"{identity} rows={rows}");

    // One program per block and row count; every class is uploaded to it and timed.
    private static void Measure(string identity, int rows, string[] classes, List<ProofCell> cells, List<string> table)
    {
        using var run = new ProductRouteRun(identity, ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows), chained: false);
        for (var classIndex = 0; classIndex < classes.Length; classIndex++)
        {
            var inputs = ProductRouteBlocks.Required(identity, classes[classIndex], rows);
            _ = run.TimeLaunch(inputs);
            var times = new float[Samples];
            for (var sample = 0; sample < Samples; sample++)
                times[sample] = run.TimeLaunch(inputs);
            var median = ProofTiming.Median(times);
            var perRow = median / rows;
            cells.Add(new ProofCell(Operation(identity, rows), classes[classIndex], "-", "-", rows, perRow, 0f, 0f));
            table.Add(string.Create(CultureInfo.InvariantCulture, $"{identity}\t{classes[classIndex]}\t{rows}\t{median:F0}\t{perRow:F3}"));
        }
    }

    private static string TablePath(string suffix)
    {
        var configured = Environment.GetEnvironmentVariable(Variable);
        var path = string.IsNullOrEmpty(configured) ? Path.Combine(AppContext.BaseDirectory, "product-route-cost.tsv") : configured;
        var folder = Path.GetDirectoryName(path);
        if (!string.IsNullOrEmpty(folder))
            Directory.CreateDirectory(folder);
        return suffix.Length == 0 ? path : Path.ChangeExtension(path, suffix + ".tsv");
    }
}
