using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// The speed table of the proof, as Markdown, from cost-matrix TSVs: per operation, Single against Double native against Double soft on the device (one table per device target), and Single against Double
/// on CoreCLR (one per CPU). Each is given twice, as the slowest class (the cost a consumer must plan for) and as the Typical class, in nanoseconds per row of the fastest evaluation.
/// A missing cell (the combination was skipped, for example Double before it is supported) shows n/a. Only rows of one candidate are used (default ref, the shipped implementation).
/// </summary>
internal static class SpeedTable
{
    private const string NotAvailable = "n/a";
    private const string TypicalClass = "Typical";

    /// <summary>Renders the tables of the TSV files.</summary>
    internal static string Render(string[] paths, string candidate)
    {
        var cells = new Dictionary<(string Target, string Route, string Operation, string Precision), Dictionary<string, double>>();
        for (var file = 0; file < paths.Length; file++)
            Collect(TsvTable.Read(paths[file]), paths[file], candidate, cells);

        var text = new StringBuilder("# Speed table: Single, Double native, Double soft\n\nNanoseconds per row of the fastest evaluation, candidate `").Append(candidate).Append("`.\n");
        var targets = new SortedSet<(string Target, string Route)>();
        foreach (var key in cells.Keys)
            targets.Add((key.Target, key.Route));
        foreach (var (target, route) in targets)
        {
            if (string.Equals(route, CostRoutes.Name(CostRoute.DeviceSoft), StringComparison.Ordinal))
                continue;
            var soft = string.Equals(route, CostRoutes.Name(CostRoute.Device), StringComparison.Ordinal);
            AppendTable(text, cells, target, route, soft, "slowest class", Slowest);
            AppendTable(text, cells, target, route, soft, TypicalClass + " class", static classes => classes.TryGetValue(TypicalClass, out var value) ? value : double.NaN);
        }

        return text.ToString();
    }

    private static void Collect(TsvTable table, string source, string candidate, Dictionary<(string Target, string Route, string Operation, string Precision), Dictionary<string, double>> cells)
    {
        table.Require(source, "op", "precision", "route", "class", "ns_per_row", "target", "candidate");
        for (var index = 0; index < table.Rows.Count; index++)
        {
            var row = table.Rows[index];
            if (!string.Equals(table.Get(row, "candidate"), candidate, StringComparison.Ordinal))
                continue;
            var key = (table.Get(row, "target"), table.Get(row, "route"), table.Get(row, "op"), table.Get(row, "precision"));
            if (!cells.TryGetValue(key, out var classes))
                cells[key] = classes = new Dictionary<string, double>(StringComparer.Ordinal);
            classes[table.Get(row, "class")] = table.Number(row, "ns_per_row");
        }
    }

    private static void AppendTable(
        StringBuilder text,
        Dictionary<(string Target, string Route, string Operation, string Precision), Dictionary<string, double>> cells,
        string target,
        string route,
        bool withSoft,
        string metric,
        Func<Dictionary<string, double>, double> pick)
    {
        text.Append("\n## ").Append(target).Append(" (").Append(route).Append("), ").Append(metric).Append("\n\n");
        text.Append(withSoft
            ? "| op | Single | Double native | Double soft | native / Single | soft / native |\n|---|---:|---:|---:|---:|---:|\n"
            : "| op | Single | Double | Double / Single |\n|---|---:|---:|---:|\n");
        var operations = new SortedSet<string>(StringComparer.Ordinal);
        foreach (var key in cells.Keys)
        {
            if (string.Equals(key.Target, target, StringComparison.Ordinal) && string.Equals(key.Route, route, StringComparison.Ordinal))
                operations.Add(key.Operation);
        }

        foreach (var operation in operations)
        {
            var single = Value(cells, target, route, operation, "Single", pick);
            var native = Value(cells, target, route, operation, "Double", pick);
            text.Append("| ").Append(operation).Append(" | ").Append(Show(single)).Append(" | ").Append(Show(native)).Append(" | ");
            if (withSoft)
            {
                var soft = Value(cells, target, CostRoutes.Name(CostRoute.DeviceSoft), operation, "Double", pick);
                text.Append(Show(soft)).Append(" | ").Append(Ratio(native, single)).Append(" | ").Append(Ratio(soft, native)).Append(" |\n");
            }
            else
            {
                text.Append(Ratio(native, single)).Append(" |\n");
            }
        }
    }

    private static double Value(
        Dictionary<(string Target, string Route, string Operation, string Precision), Dictionary<string, double>> cells,
        string target,
        string route,
        string operation,
        string precision,
        Func<Dictionary<string, double>, double> pick) =>
        cells.TryGetValue((target, route, operation, precision), out var classes) ? pick(classes) : double.NaN;

    private static double Slowest(Dictionary<string, double> classes)
    {
        var slowest = double.NegativeInfinity;
        foreach (var value in classes.Values)
        {
            if (double.IsNaN(value))
                return double.NaN;
            slowest = Math.Max(slowest, value);
        }

        return double.IsNegativeInfinity(slowest) ? double.NaN : slowest;
    }

    private static string Show(double value) => double.IsNaN(value) ? NotAvailable : value.ToString("F3", CultureInfo.InvariantCulture);

    private static string Ratio(double numerator, double denominator) =>
        double.IsNaN(numerator) || double.IsNaN(denominator) || denominator <= 0d ? NotAvailable : (numerator / denominator).ToString("F2", CultureInfo.InvariantCulture) + "x";
}
