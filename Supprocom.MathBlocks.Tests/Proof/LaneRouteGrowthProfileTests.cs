using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Report-only profile of how the time of every block grows with the rows on the lane route, to find where the cliff is (the hypothesis: the L2 to DRAM boundary, with one 128-thread block that
/// cannot hide DRAM latency). The first Fact is the one-block harness as LaneRouteCostTests uses it; the second launches a grid of independent lanes (MATHBLOCKS_LANE_GRID, default 38, blocks
/// of MATHBLOCKS_LANE_BLOCK threads, default 128), each lane on its own slots and data, as the persistent kernel does. Typical class at 16,384, 65,536, 262,144 and 1,048,576 rows; vector.rank is
/// O(n^2) on the device (VectorModule.cs:350-363) and stops at 262,144. Neither Fact fails on a ratio: only a harness error, or a bit mismatch of the spot check, fails. The tables go to the
/// file named by <c>MATHBLOCKS_LANE_PROFILE_TSV</c> (default lane-route-profile.tsv in the test output folder) with .single or .multi before the extension; the first lines are the load average at the
/// start and the end. Columns: variant, block, rows, lanes, median_ns (the whole launch), ns_per_row (median over the rows of one lane), growth_vs_previous (median_ns over the previous row count's).
/// </summary>
[Collection("CudaCard")]
public sealed class LaneRouteGrowthProfileTests
{
    private const string Variable = "MATHBLOCKS_LANE_PROFILE_TSV";
    private const string Header = "variant\tblock\trows\tlanes\tmedian_ns\tns_per_row\tgrowth_vs_previous";

    private static readonly int[] Rows = [16_384, 65_536, 262_144, 1_048_576];

    private static readonly string[] SpotBlocks = ["vector.add@1", "boolean-vector.any@1", "vector.slice@1"];

    /// <summary>Reports the growth of the one-block harness for every block (no bar).</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void SingleLaneGrowthProfile()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var table = new List<string>();
        var start = LoadAverage();
        using var device = new VectorBlockDevice();
        for (var blockIndex = 0; blockIndex < ProductRouteBlocks.All.Length; blockIndex++)
        {
            var identity = ProductRouteBlocks.All[blockIndex];
            var previous = 0f;
            for (var rowIndex = 0; rowIndex < Rows.Length; rowIndex++)
            {
                var rows = Rows[rowIndex];
                if (string.Equals(identity, ProductRouteBlocks.Rank, StringComparison.Ordinal) && rows > 262_144)
                    continue;
                var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
                MathBlockValue[][] inputs = [ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows)];
                using var run = new VectorBlockRun(device, call, inputs, inputs);
                var median = run.NanosecondsPerRow(rows) * rows;
                table.Add(Line("single", identity, rows, 1, median, previous));
                previous = median;
            }
        }

        Write("single", start, table);
    }

    /// <summary>Reports the growth of a grid of independent lanes for every block (no bar), and checks lane 0 and the last lane of add, any and slice at 65,536 rows against CoreCLR, bit for bit.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void MultiLaneGrowthProfile()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var lanes = EnvironmentInt("MATHBLOCKS_LANE_GRID", 38);
        var blockSize = EnvironmentInt("MATHBLOCKS_LANE_BLOCK", 128);
        var table = new List<string>();
        var failures = new List<string>();
        var start = LoadAverage();
        using var device = new VectorBlockDevice();
        for (var blockIndex = 0; blockIndex < ProductRouteBlocks.All.Length; blockIndex++)
        {
            var identity = ProductRouteBlocks.All[blockIndex];
            var previous = 0f;
            for (var rowIndex = 0; rowIndex < Rows.Length; rowIndex++)
            {
                var rows = Rows[rowIndex];
                if (string.Equals(identity, ProductRouteBlocks.Rank, StringComparison.Ordinal) && rows > 262_144)
                    continue;
                var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
                var operands = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows);
                var runs = new VectorBlockRun[lanes];
                try
                {
                    for (var lane = 0; lane < lanes; lane++)
                        runs[lane] = new VectorBlockRun(device, call, [operands], [operands]);
                    using var grid = new LaneGrid(device, runs, 1, blockSize);
                    var median = grid.Nanoseconds();
                    table.Add(Line("multi", identity, rows, lanes, median, previous));
                    previous = median;
                    if (rows == 65_536 && Array.IndexOf(SpotBlocks, identity) >= 0)
                        SpotCheck(identity, operands, runs, failures);
                }
                finally
                {
                    for (var lane = 0; lane < lanes; lane++)
                        runs[lane]?.Dispose();
                }
            }
        }

        Write("multi", start, table);
        ProofBar.Fail("Lane grid spot check", failures);
    }

    // Lane 0 and the last lane, after the grid ran, against CoreCLR.
    private static void SpotCheck(string identity, MathBlockValue[] operands, VectorBlockRun[] runs, List<string> failures)
    {
        var expected = MathBlockCudaDeviceModule.GetOperation(identity).EvaluateCoreCLR(operands);
        int[] checkedLanes = [0, runs.Length - 1];
        for (var index = 0; index < checkedLanes.Length; index++)
        {
            var difference = LogicBlocks.Difference(expected, runs[checkedLanes[index]].Download()[0]);
            if (difference is not null)
                failures.Add($"{identity} lane {checkedLanes[index].ToString(CultureInfo.InvariantCulture)}: {difference}");
        }
    }

    private static string Line(string variant, string identity, int rows, int lanes, float median, float previous) =>
        string.Create(
            CultureInfo.InvariantCulture,
            $"{variant}\t{identity}\t{rows}\t{lanes}\t{median:F0}\t{median / rows:F3}\t{(previous > 0f ? (median / previous).ToString("F2", CultureInfo.InvariantCulture) : "-")}");

    private static int EnvironmentInt(string name, int fallback)
    {
        var text = Environment.GetEnvironmentVariable(name);
        return int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out var value) && value > 0 ? value : fallback;
    }

    // The first three fields of /proc/loadavg, or a dash where the system has none.
    private static string LoadAverage()
    {
        try
        {
            return string.Join(' ', File.ReadAllText("/proc/loadavg").Split(' ').Take(3));
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
        {
            return "-";
        }
    }

    private static void Write(string variant, string loadAtStart, List<string> table)
    {
        var configured = Environment.GetEnvironmentVariable(Variable);
        var path = string.IsNullOrEmpty(configured) ? Path.Combine(AppContext.BaseDirectory, "lane-route-profile.tsv") : configured;
        var folder = Path.GetDirectoryName(path);
        if (!string.IsNullOrEmpty(folder))
            Directory.CreateDirectory(folder);
        var name = Path.ChangeExtension(path, "." + variant + ".tsv");
        List<string> lines = [$"# loadavg_start {loadAtStart}", $"# loadavg_end {LoadAverage()}", Header, .. table];
        File.WriteAllText(name, string.Join('\n', lines) + "\n");
        for (var index = 0; index < table.Count; index++)
            Console.WriteLine(table[index]);
    }
}
