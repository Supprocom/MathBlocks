using System.Globalization;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The device speed proof of window.vector.standardize@1, vector.scale@1 and vector.subtract@1 on PatternResearcher's device route: every call (each window width and scale factor, each route)
/// on every input class and the spoof market columns at 262,144 and 1,048,576 rows, timed with CUDA events as the median of seven launches after a warm-up launch, in nanoseconds per row. The
/// full table goes to the test output and to vector-blocks-070.tsv. Bars (i) and (ii) are asserted here and the single-lane growth is only reported; bar (iv), the 0.6.1 regression bar, is the baseline console's compare step.
/// </summary>
public sealed class VectorBlockTimingTests
{
    private const float WorstClassFactor = 2f;

    /// <summary>
    /// Verifies bar (i): per identity, route, parameter and row count, every class (subnormal included) costs at most twice the Typical class; and bar (ii): the mixed warp costs at most twice the
    /// Typical class. A group without a Typical cell fails. The growth with rows is reported for a single lane, not asserted. All failures are listed; no bar is loosened.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void VectorBlocksAreConsistentlyFastOnTheDeviceRoute()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var measured = VectorBlockTable.Measure(VectorBlockCalls.All(includeLifted: true), VectorBlockCalls.TimingRows, Console.WriteLine);
        var table = VectorBlockTable.Render(measured);
        Console.WriteLine(table);
        _ = ProofReport.WriteText("vector-blocks-070.tsv", table);
        var cells = new List<ProofCell>();
        for (var index = 0; index < measured.Count; index++)
        {
            var cell = measured[index];
            var operation = string.Create(CultureInfo.InvariantCulture, $"{cell.Call.Name} rows={cell.Rows}");
            cells.Add(new ProofCell(operation, cell.ClassName, "-", cell.Call.Parameter, cell.Call.Width, cell.NanosecondsPerRow, 0f, 0f));
        }

        ProofBar.Annotate(cells);
        var failures = new List<string>();
        failures.AddRange(WorstClass(cells));
        ReportGrowth(measured);
        Assert.True(failures.Count == 0, string.Create(CultureInfo.InvariantCulture, $"{failures.Count} cell(s) over a bar:\n") + string.Join('\n', failures));
    }

    // Bars (i) and (ii): the cost of every class against the Typical class of the same operation (rows included) and parameter. A group without a Typical cell fails. The max/median class ratio of the
    // old bar is printed for every group as a reported figure only.
    private static List<string> WorstClass(List<ProofCell> cells)
    {
        var failures = new List<string>();
        var typical = new Dictionary<string, float>(StringComparer.Ordinal);
        var maxMedian = new Dictionary<string, float>(StringComparer.Ordinal);
        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            var group = GroupKey(cell);
            if (string.Equals(cell.ClassName, nameof(ProofClass.Typical), StringComparison.Ordinal))
                typical[group] = cell.NanosecondsPerRow;
            maxMedian[group] = maxMedian.TryGetValue(group, out var seen) ? Math.Max(seen, cell.MedianRatio) : cell.MedianRatio;
        }

        foreach (var pair in maxMedian)
            Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"max/median class ratio (reported, not a bar): {pair.Key.Replace('|', ' ')}: {pair.Value:F2}"));

        var missing = new HashSet<string>(StringComparer.Ordinal);
        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            var group = GroupKey(cell);
            if (!typical.TryGetValue(group, out var reference))
            {
                if (missing.Add(group))
                    failures.Add(string.Concat("Bar (i), no Typical reference: ", cell.Operation, " parameter ", cell.Parameter));
                continue;
            }

            var ratio = cell.NanosecondsPerRow / reference;
            if (ratio <= WorstClassFactor)
                continue;
            var bar = string.Equals(cell.ClassName, nameof(ProofClass.Mixed), StringComparison.Ordinal) ? "Bar (ii), mixed warp" : "Bar (i), worst class";
            failures.Add(string.Create(CultureInfo.InvariantCulture, $"{bar}: {cell.Operation} parameter {cell.Parameter} class {cell.ClassName}: {cell.NanosecondsPerRow:F3} ns/row, Typical {reference:F3} ns/row, {ratio:F2} times Typical (limit {WorstClassFactor:F2})"));
        }

        return failures;
    }

    private static string GroupKey(ProofCell cell) => string.Concat(cell.Operation, "|", cell.Parameter);

    // Single-lane growth, reported and not a bar: this harness launches one block, and the growth bar is gated elsewhere at 114 lanes. The whole launch time at 1,048,576 rows over the time at 262,144 rows
    // is printed and written to vector-blocks-070-single-lane-growth.tsv for every call and class, whatever its size.
    private static void ReportGrowth(List<VectorBlockCell> measured)
    {
        var small = new Dictionary<string, float>(StringComparer.Ordinal);
        for (var index = 0; index < measured.Count; index++)
        {
            if (measured[index].Rows == VectorBlockCalls.TimingRows[0])
                small[Key(measured[index])] = measured[index].NanosecondsPerRow * measured[index].Rows;
        }

        var report = new System.Text.StringBuilder("identity\troute\tparameter\tclass\trows_small\trows_large\tgrowth\n");
        for (var index = 0; index < measured.Count; index++)
        {
            var cell = measured[index];
            if (cell.Rows != VectorBlockCalls.TimingRows[1] || !small.TryGetValue(Key(cell), out var before))
                continue;
            var growth = cell.NanosecondsPerRow * cell.Rows / before;
            report.Append(string.Create(CultureInfo.InvariantCulture, $"{cell.Call.Identity}\t{cell.Call.Route}\t{cell.Call.Parameter}\t{cell.ClassName}\t{VectorBlockCalls.TimingRows[0]}\t{VectorBlockCalls.TimingRows[1]}\t{growth:F3}\n"));
        }

        var text = report.ToString();
        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Single-lane growth with rows, {VectorBlockCalls.TimingRows[0]} to {VectorBlockCalls.TimingRows[1]} rows (reported, not a bar; gated elsewhere at 114 lanes):"));
        Console.WriteLine(text);
        _ = ProofReport.WriteText("vector-blocks-070-single-lane-growth.tsv", text);
    }

    private static string Key(VectorBlockCell cell) => string.Concat(cell.Call.Name, "|", cell.Call.Parameter, "|", cell.ClassName);
}
