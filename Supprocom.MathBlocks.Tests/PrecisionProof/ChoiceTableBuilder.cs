using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// Builds the choice table from two timing passes and a bit-parity file, with <see cref="ChoiceRule"/>. A timing file has the columns op, precision, route, target, candidate and ns_per_row
/// (the cost-matrix file has them, with more columns before them, and one row per input class: the time of a candidate is then the slowest class, so a choice does not depend on the data).
/// The reference is the candidate named <see cref="ChoiceRule.ReferenceName"/>. A parity file has op, precision, route, target, candidate and result; result is equal when the candidate equals the reference on every proof input,
/// anything else is a mismatch. A candidate without a parity row is not proven.
/// </summary>
internal static class ChoiceTableBuilder
{
    private static readonly string[] KeyColumns = ["op", "precision", "route", "target", "candidate"];

    /// <summary>The header of the rendered choice table.</summary>
    internal const string Header = "op\tprecision\troute\ttarget\tchosen\tmargin_a\tmargin_b\tspread\treason";

    /// <summary>Builds the entries from the files of pass A, the files of pass B and the parity files.</summary>
    internal static List<ChoiceEntry> Build(string[] passA, string[] passB, string[] parity) =>
        Build(ReadTimes(passA), ReadTimes(passB), ReadParity(parity));

    /// <summary>Builds the entries from the slowest-class times of each pass, keyed by (key, candidate), and the parity results.</summary>
    internal static List<ChoiceEntry> Build(
        Dictionary<(ChoiceKey Key, string Candidate), double> passA,
        Dictionary<(ChoiceKey Key, string Candidate), double> passB,
        Dictionary<(ChoiceKey Key, string Candidate), ChoiceParity> parity)
    {
        var keys = new SortedDictionary<string, ChoiceKey>(StringComparer.Ordinal);
        foreach (var (key, _) in passA.Keys)
            keys[Sort(key)] = key;
        foreach (var (key, _) in passB.Keys)
            keys[Sort(key)] = key;

        var entries = new List<ChoiceEntry>(keys.Count);
        foreach (var key in keys.Values)
        {
            if (!passA.TryGetValue((key, ChoiceRule.ReferenceName), out var referenceA) || !passB.TryGetValue((key, ChoiceRule.ReferenceName), out var referenceB))
                throw new InvalidDataException(string.Create(CultureInfo.InvariantCulture, $"{Sort(key)} has no reference timing in both passes."));
            entries.Add(ChoiceRule.Decide(key, referenceA, referenceB, Candidates(key, passA, passB, parity)));
        }

        return entries;
    }

    /// <summary>Renders the entries as the choice-table file.</summary>
    internal static string Render(List<ChoiceEntry> entries)
    {
        var text = new StringBuilder(Header).Append('\n');
        for (var index = 0; index < entries.Count; index++)
        {
            var entry = entries[index];
            text.Append(string.Create(
                CultureInfo.InvariantCulture,
                $"{entry.Key.Operation}\t{entry.Key.Precision}\t{entry.Key.Route}\t{entry.Key.Target}\t{entry.Chosen}\t{Number(entry.MarginA)}\t{Number(entry.MarginB)}\t{Number(entry.Spread)}\t{entry.Reason}\n"));
        }

        return text.ToString();
    }

    private static List<ChoiceCandidate> Candidates(
        ChoiceKey key,
        Dictionary<(ChoiceKey Key, string Candidate), double> passA,
        Dictionary<(ChoiceKey Key, string Candidate), double> passB,
        Dictionary<(ChoiceKey Key, string Candidate), ChoiceParity> parity)
    {
        var names = new SortedSet<string>(StringComparer.Ordinal);
        foreach (var (owner, candidate) in passA.Keys)
        {
            if (owner == key)
                names.Add(candidate);
        }

        foreach (var (owner, candidate) in passB.Keys)
        {
            if (owner == key)
                names.Add(candidate);
        }

        names.Remove(ChoiceRule.ReferenceName);
        var result = new List<ChoiceCandidate>(names.Count);
        foreach (var name in names)
        {
            result.Add(new ChoiceCandidate(
                name,
                passA.TryGetValue((key, name), out var a) ? a : null,
                passB.TryGetValue((key, name), out var b) ? b : null,
                parity.TryGetValue((key, name), out var state) ? state : ChoiceParity.Missing));
        }

        return result;
    }

    private static Dictionary<(ChoiceKey Key, string Candidate), double> ReadTimes(string[] paths)
    {
        var times = new Dictionary<(ChoiceKey Key, string Candidate), double>();
        for (var file = 0; file < paths.Length; file++)
        {
            var table = TsvTable.Read(paths[file]);
            table.Require(paths[file], [.. KeyColumns, "ns_per_row"]);
            for (var index = 0; index < table.Rows.Count; index++)
            {
                var row = table.Rows[index];
                var value = table.Number(row, "ns_per_row");
                var id = (Key(table, row), table.Get(row, "candidate"));
                // The slowest class decides; a NaN row (a skipped or failed class) makes the whole time NaN, which no rule accepts.
                times[id] = times.TryGetValue(id, out var seen) ? SlowerOf(seen, value) : value;
            }
        }

        return times;
    }

    private static Dictionary<(ChoiceKey Key, string Candidate), ChoiceParity> ReadParity(string[] paths)
    {
        var results = new Dictionary<(ChoiceKey Key, string Candidate), ChoiceParity>();
        for (var file = 0; file < paths.Length; file++)
        {
            var table = TsvTable.Read(paths[file]);
            table.Require(paths[file], [.. KeyColumns, "result"]);
            for (var index = 0; index < table.Rows.Count; index++)
            {
                var row = table.Rows[index];
                var id = (Key(table, row), table.Get(row, "candidate"));
                var equal = string.Equals(table.Get(row, "result"), "equal", StringComparison.OrdinalIgnoreCase);
                // Any mismatch row for the key and candidate settles it, whatever other rows say.
                results[id] = equal && (!results.TryGetValue(id, out var seen) || seen == ChoiceParity.Equal) ? ChoiceParity.Equal : ChoiceParity.Different;
            }
        }

        return results;
    }

    private static double SlowerOf(double left, double right) => double.IsNaN(left) || double.IsNaN(right) ? double.NaN : Math.Max(left, right);

    private static ChoiceKey Key(TsvTable table, string[] row) =>
        new(table.Get(row, "op"), table.Get(row, "precision"), table.Get(row, "route"), table.Get(row, "target"));

    private static string Sort(ChoiceKey key) => string.Join('\t', key.Operation, key.Precision, key.Route, key.Target);

    private static string Number(double? value) => value is { } number ? number.ToString("G6", CultureInfo.InvariantCulture) : "-";
}
