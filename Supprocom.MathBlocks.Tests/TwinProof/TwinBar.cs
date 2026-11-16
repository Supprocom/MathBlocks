using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The approved bar over a twin timing table: the ratios to the median class and to the same-class reference, and the assertions. Each assertion collects every failing cell and
/// fails once with the list. The subnormal classes are reported against the median class but never asserted against it; they pass or fail on the same-class reference alone.
/// </summary>
internal static class TwinBar
{
    private const double WorstClassFactor = 2d;
    private const double ReferenceFactor = 2d;
    private const double ScalingFactor = 5d;

    /// <summary>Gets whether the class name is one of the two subnormal classes (subnormal inputs, subnormal results).</summary>
    internal static bool IsSubnormal(string className) => className.StartsWith("Subnormal", StringComparison.Ordinal);

    /// <summary>Fills in the median over the classes of each operation, route and size, and the ratios of every cell.</summary>
    internal static void Annotate(List<TwinCell> cells)
    {
        var groups = new Dictionary<string, List<double>>(StringComparer.Ordinal);
        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            if (!groups.TryGetValue(cell.GroupKey, out var list))
            {
                list = [];
                groups.Add(cell.GroupKey, list);
            }

            list.Add(cell.NanosecondsPerRow);
        }

        var medians = new Dictionary<string, double>(StringComparer.Ordinal);
        foreach (var pair in groups)
            medians[pair.Key] = TwinTiming.Median(pair.Value.ToArray());
        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            cell.MedianNanosecondsPerRow = medians[cell.GroupKey];
            cell.MedianRatio = cell.NanosecondsPerRow / cell.MedianNanosecondsPerRow;
            cell.ReferenceRatio = cell.ReferenceNanosecondsPerRow > 0d ? cell.NanosecondsPerRow / cell.ReferenceNanosecondsPerRow : 0d;
        }
    }

    /// <summary>Renders the table as tab-separated text, one row per cell.</summary>
    internal static string Render(List<TwinCell> cells)
    {
        var text = new StringBuilder("operation\troute\tclass\tparameter\trows\tns_per_row\tratio_to_median_class\treference\treference_ns_per_row\tratio_to_reference\n");
        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            text.Append(
                CultureInfo.InvariantCulture,
                $"{cell.Operation}\t{cell.Counts}\t{cell.ClassName}\t{cell.Parameter}\t{cell.Width:R}\t{cell.NanosecondsPerRow:F3}\t{cell.MedianRatio:F3}\t{cell.ReferenceName}\t{cell.ReferenceNanosecondsPerRow:F3}\t{cell.ReferenceRatio:F3}\n");
        }

        return text.ToString();
    }

    /// <summary>Writes the table, led by an optional comment line, to the output and to the report folder, and returns the path of the file.</summary>
    internal static string Publish(string fileName, List<TwinCell> cells, string note = "")
    {
        var text = note + Render(cells);
        Console.WriteLine(text);
        return TwinReport.WriteText(fileName, text);
    }

    /// <summary>Bar (i): per operation, route and size, every class but the subnormal ones costs at most twice the median class.</summary>
    internal static List<string> CheckWorstClassWithinTwiceMedian(List<TwinCell> cells)
    {
        var failures = new List<string>();
        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            if (!IsSubnormal(cell.ClassName) && cell.MedianRatio > WorstClassFactor)
                failures.Add(Describe(cell, "median class", cell.MedianRatio, WorstClassFactor));
        }

        return Labelled("Bar (i), worst class against the median class", failures);
    }

    /// <summary>Bar (ii): on the device, the mixed warp costs at most twice the median class.</summary>
    internal static List<string> CheckMixedWarpWithinTwiceMedian(List<TwinCell> cells)
    {
        var failures = new List<string>();
        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            if (string.Equals(cell.ClassName, nameof(TwinClass.Mixed), StringComparison.Ordinal) && cell.MedianRatio > WorstClassFactor)
                failures.Add(Describe(cell, "median class", cell.MedianRatio, WorstClassFactor));
        }

        return Labelled("Bar (ii), mixed warp against the median class", failures);
    }

    /// <summary>
    /// Bar (iv): in every class, the twin costs at most twice the comparable 0.6.1-era operation on the same route and the same class, measured in the same run. For the
    /// subnormal classes this is the only assertion.
    /// </summary>
    internal static List<string> CheckWithinTwiceReference(List<TwinCell> cells)
    {
        var failures = new List<string>();
        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            if (cell.ReferenceNanosecondsPerRow > 0d && cell.ReferenceRatio > ReferenceFactor)
                failures.Add(Describe(cell, cell.ReferenceName, cell.ReferenceRatio, ReferenceFactor));
        }

        return Labelled("Bar (iv), against the comparable 0.6.1-era operation of the same class", failures);
    }

    /// <summary>
    /// Bar (iii): total cost grows at most linearly in the row count. For every operation, route and class measured at two sizes, the total time at the larger size
    /// is at most 5 times the total at the smaller (4 times the rows, with 25 percent allowed for noise).
    /// </summary>
    internal static List<string> CheckLinearInRows(List<TwinCell> cells)
    {
        var failures = new List<string>();
        var smaller = new Dictionary<string, TwinCell>(StringComparer.Ordinal);
        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            if (!smaller.TryGetValue(cell.SeriesKey, out var known) || cell.Width < known.Width)
                smaller[cell.SeriesKey] = cell;
        }

        for (var index = 0; index < cells.Count; index++)
        {
            var cell = cells[index];
            var baseline = smaller[cell.SeriesKey];
            if (cell.Width <= baseline.Width)
                continue;
            var ratio = cell.NanosecondsPerRow * cell.Width / (baseline.NanosecondsPerRow * baseline.Width);
            if (ratio > ScalingFactor)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{cell.Operation} {cell.Counts} class {cell.ClassName}: the total at {cell.Width:F0} rows is {ratio:F2} times the total at {baseline.Width:F0} rows (limit {ScalingFactor:F2})"));
        }

        return Labelled("Bar (iii), growth with the row count", failures);
    }

    // The failures of one bar, each line led by the bar's name.
    private static List<string> Labelled(string bar, List<string> failures)
    {
        var labelled = new List<string>(failures.Count);
        for (var index = 0; index < failures.Count; index++)
            labelled.Add(bar + ": " + failures[index]);
        return labelled;
    }

    /// <summary>Fails the test with the collected failures, or passes when there are none.</summary>
    internal static void Fail(string bar, List<string> failures) =>
        Assert.True(failures.Count == 0, bar + ": " + failures.Count.ToString(CultureInfo.InvariantCulture) + " item(s) over the limit:\n" + string.Join("\n", failures));

    private static string Describe(TwinCell cell, string against, double ratio, double limit) =>
        string.Create(
            CultureInfo.InvariantCulture,
            $"{cell.Operation} {cell.Counts} class {cell.ClassName} size {cell.Parameter}: {cell.NanosecondsPerRow:F3} ns/row is {ratio:F2} times the {against} (limit {limit:F2})");
}
