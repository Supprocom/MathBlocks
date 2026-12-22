using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.ExternalConsumer;

// Judges every case, prints one line per input class and one line per difference, and decides the exit code.
internal static class GateReport
{
    private static void Say(string text) => GatePhases.Say(text);

    public static GateOutcome Judge(GateCase item, CudaOutcome? cuda)
    {
        if (!item.Launchable)
        {
            // A plan over the gate's own size limit is a limit of this program, not a refusal by the package: listed, never counted as a difference.
            var valid = item.CoreClrError is null && item.Expected.IsValid && item.PlanError?.StartsWith("TooLarge", StringComparison.Ordinal) != true;
            return new GateOutcome(
                item,
                valid ? GateStatus.PlanRefusedValid : GateStatus.PlanRefused,
                $"planning refused: {item.PlanError}; CoreCLR {(item.CoreClrError ?? GateValues.Describe(item.Expected))}");
        }
        var actual = cuda!.Value;
        if (item.CoreClrError is not null)
        {
            return new GateOutcome(
                item,
                GateStatus.CoreClrRefused,
                $"CoreCLR threw {item.CoreClrError}; CUDA {(actual.Unreadable ?? GateValues.Describe(actual.Value))}");
        }
        if (actual.Unreadable is not null)
        {
            return new GateOutcome(item, GateStatus.Different, $"CoreCLR {GateValues.Describe(item.Expected)}; CUDA result unreadable: {actual.Unreadable}");
        }
        var difference = GateValues.Differences(item.Expected, actual.Value);
        if (difference.Length == 0)
            return new GateOutcome(item, GateStatus.Exact, string.Empty);
        var index = item.Expected.IsValid && actual.Value.IsValid ? GateValues.FirstDifference(item.Expected, actual.Value) : -1;
        var at = index >= 0 ? string.Create(CultureInfo.InvariantCulture, $", first at element {index}") : string.Empty;
        return new GateOutcome(
            item,
            GateStatus.Different,
            $"differs in {difference}{at}; CoreCLR {GateValues.Describe(item.Expected)}; CUDA {GateValues.Describe(actual.Value)}");
    }

    private static string Inputs(GateCase item)
    {
        var text = new StringBuilder();
        text.Append(item.Identity).Append('(').AppendJoin("; ", item.Inputs.Select(value => GateValues.Describe(value, 6))).Append(')');
        if (item.Chain is { } chain)
            text.Append(" then ").Append(chain.Contract.Identity);
        return text.ToString();
    }

    // Prints the report; returns the number of reasons the gate is red.
    public static int Print(
        GateOptions options,
        GateOutcome[] outcomes,
        string[] identityProblems)
    {
        var failures = identityProblems.Length;
        foreach (var problem in identityProblems)
            Say($"IDENTITY SETS: {problem}");
        Say($"seed {options.Seed}");
        Say("class                                   cases launched   exact different refused-by-CoreCLR refused-by-planning (of those CoreCLR valid)");
        var groups = outcomes.GroupBy(outcome => outcome.Case.Group, StringComparer.Ordinal).OrderBy(group => group.Key, StringComparer.Ordinal).ToArray();
        foreach (var group in groups)
            Say(SummaryLine(group.Key, [.. group]));
        Say(SummaryLine("all classes", outcomes));
        var differences = outcomes.Where(outcome => outcome.Status is GateStatus.Different or GateStatus.PlanRefusedValid).ToArray();
        failures += differences.Length;
        Say($"differences: {differences.Length}");
        foreach (var outcome in differences)
            Say($"DIFFERENT [{outcome.Case.Group}] {outcome.Case.Identity} | {outcome.Case.Label} | {Inputs(outcome.Case)} | {outcome.Text}");
        WriteRefusals(options, outcomes);
        var holes = CoverageHoles(options, outcomes).ToArray();
        failures += holes.Length;
        foreach (var hole in holes)
            Say($"NO VALID NON-EMPTY CASE: {hole}");
        failures += GateGenerator.MissingChained.Count;
        foreach (var missing in GateGenerator.MissingChained)
            Say($"CHAINED OPERATION MISSING from the CUDA contract list: {missing}");
        return failures;
    }

    private static string SummaryLine(string name, GateOutcome[] items)
    {
        int Count(GateStatus status) => items.Count(outcome => outcome.Status == status);
        var planning = Count(GateStatus.PlanRefused) + Count(GateStatus.PlanRefusedValid);
        var different = Count(GateStatus.Different) + Count(GateStatus.PlanRefusedValid);
        return string.Create(
            CultureInfo.InvariantCulture,
            $"{name,-38} {items.Length,7} {items.Count(outcome => outcome.Case.Launchable),8} {Count(GateStatus.Exact),7} {different,9} {Count(GateStatus.CoreClrRefused),18} {planning,19} ({Count(GateStatus.PlanRefusedValid)})");
    }

    private static void WriteRefusals(GateOptions options, GateOutcome[] outcomes)
    {
        Directory.CreateDirectory(options.WorkDirectory);
        File.WriteAllLines(
            Path.Combine(options.WorkDirectory, "refused-by-coreclr.txt"),
            outcomes.Where(outcome => outcome.Status == GateStatus.CoreClrRefused)
                .Select(outcome => $"[{outcome.Case.Group}] {outcome.Case.Identity} | {outcome.Case.Label} | {outcome.Text}"));
        File.WriteAllLines(
            Path.Combine(options.WorkDirectory, "refused-by-planning.txt"),
            outcomes.Where(outcome => outcome.Status is GateStatus.PlanRefused or GateStatus.PlanRefusedValid)
                .Select(outcome => $"[{outcome.Case.Group}] {outcome.Case.Identity} | {outcome.Case.Label} | {outcome.Text}"));
        foreach (var (title, status) in new[] { ("CoreCLR refusals", GateStatus.CoreClrRefused), ("planning refusals", GateStatus.PlanRefused) })
        {
            var counts = outcomes.Where(outcome => outcome.Status == status)
                .GroupBy(outcome => Reason(outcome.Case, status), StringComparer.Ordinal)
                .OrderByDescending(group => group.Count()).Take(8).ToArray();
            Say($"{title}, by reason (all of them in {Path.Combine(options.WorkDirectory, status == GateStatus.CoreClrRefused ? "refused-by-coreclr.txt" : "refused-by-planning.txt")}):");
            foreach (var group in counts)
                Say($"  {group.Count(),6}  {group.Key}");
        }
    }

    private static string Reason(GateCase item, GateStatus status)
    {
        var text = status == GateStatus.CoreClrRefused ? item.CoreClrError : item.PlanError;
        text ??= string.Empty;
        return text.Length > 110 ? text[..110] : text;
    }

    // An operation needs one case that launched, that CoreCLR answers with a valid result, and whose vector inputs and result are not empty.
    private static IEnumerable<string> CoverageHoles(GateOptions options, GateOutcome[] outcomes)
    {
        var covered = new HashSet<string>(StringComparer.Ordinal);
        foreach (var outcome in outcomes)
        {
            var item = outcome.Case;
            if (!item.Launchable || item.CoreClrError is not null || !item.Expected.IsValid)
                continue;
            var nonEmptyInputs = item.Inputs.All(value => value.IsValid && (!GateValues.IsVectorLike(value.Type.Kind) || GateValues.Flat(value).Length > 0));
            var nonEmptyResult = !GateValues.IsVectorLike(item.Expected.Type.Kind) || GateValues.Flat(item.Expected).Length > 0;
            if (nonEmptyInputs && nonEmptyResult)
                covered.Add(item.Identity);
        }
        return MathBlockCatalog.Standard.Operations.Select(operation => operation.Identity)
            .Where(identity => (options.Only is null || identity.Contains(options.Only, StringComparison.Ordinal)) && !covered.Contains(identity));
    }
}
