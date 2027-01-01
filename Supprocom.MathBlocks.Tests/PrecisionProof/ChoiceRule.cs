using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// The selection rule for the implementation choice. A candidate is chosen only if it equals the reference bit for bit AND its margin over the reference is positive in both of two passes AND
/// the smaller of the two margins is larger than the pass-to-pass spread. Otherwise the reference is chosen.
/// The margin of a pass is the reference time minus the candidate time of that pass. The spread is the largest of the pass-to-pass differences of the reference time, of the candidate time and of the margin,
/// so a candidate whose advantage is no larger than how much the machine moved between the passes does not win. Of several candidates that pass, the one with the largest smaller margin is chosen
/// (ties go to the name that sorts first).
/// </summary>
internal static class ChoiceRule
{
    /// <summary>The name of the reference candidate.</summary>
    internal const string ReferenceName = "ref";

    /// <summary>Decides one key from the reference's time in each pass and its candidates.</summary>
    internal static ChoiceEntry Decide(ChoiceKey key, double referenceA, double referenceB, List<ChoiceCandidate> candidates)
    {
        ArgumentNullException.ThrowIfNull(key);
        ArgumentNullException.ThrowIfNull(candidates);
        var verdicts = new List<Verdict>(candidates.Count);
        for (var index = 0; index < candidates.Count; index++)
            verdicts.Add(Judge(candidates[index], referenceA, referenceB));
        verdicts.Sort(static (left, right) => string.CompareOrdinal(left.Name, right.Name));

        Verdict? best = null;
        for (var index = 0; index < verdicts.Count; index++)
        {
            if (verdicts[index].Accepted && (best is null || verdicts[index].Score > best.Score))
                best = verdicts[index];
        }

        if (best is not null)
            return new ChoiceEntry(key, best.Name, best.MarginA, best.MarginB, best.Spread, best.Reason);

        Verdict? closest = null;
        for (var index = 0; index < verdicts.Count; index++)
        {
            if (verdicts[index].MarginA is not null && (closest is null || verdicts[index].Score > closest.Score))
                closest = verdicts[index];
        }

        return new ChoiceEntry(key, ReferenceName, closest?.MarginA, closest?.MarginB, closest?.Spread, Reasons(verdicts));
    }

    private static string Reasons(List<Verdict> verdicts)
    {
        if (verdicts.Count == 0)
            return "no candidates";
        var text = new StringBuilder();
        for (var index = 0; index < verdicts.Count; index++)
        {
            if (index > 0)
                text.Append(';').Append(' ');
            text.Append(verdicts[index].Name).Append(": ").Append(verdicts[index].Reason);
        }

        return text.ToString();
    }

    private static Verdict Judge(ChoiceCandidate candidate, double referenceA, double referenceB)
    {
        if (candidate.Parity == ChoiceParity.Different)
            return Rejected(candidate.Name, "bit mismatch against the reference", null);
        if (candidate.Parity == ChoiceParity.Missing)
            return Rejected(candidate.Name, "no bit-parity result", null);
        if (candidate.NanosecondsA is not { } timeA || candidate.NanosecondsB is not { } timeB)
            return Rejected(candidate.Name, "no timing in both passes", null);

        var marginA = referenceA - timeA;
        var marginB = referenceB - timeB;
        var spread = Math.Max(Math.Abs(referenceA - referenceB), Math.Max(Math.Abs(timeA - timeB), Math.Abs(marginA - marginB)));
        var smaller = Math.Min(marginA, marginB);
        var numbers = string.Create(CultureInfo.InvariantCulture, $"margin A {marginA:G6} B {marginB:G6}, spread {spread:G6}");

        // The comparisons are written so that NaN fails them.
        if (!(marginA > 0d && marginB > 0d))
            return Rejected(candidate.Name, "not faster in both passes (" + numbers + ")", new Margins(marginA, marginB, spread, smaller));
        if (!(smaller > spread))
            return Rejected(candidate.Name, "margin inside the pass-to-pass spread (" + numbers + ")", new Margins(marginA, marginB, spread, smaller));
        return new Verdict(candidate.Name, true, "bit-identical and faster in both passes by more than the spread (" + numbers + ")", marginA, marginB, spread, smaller);
    }

    private static Verdict Rejected(string name, string reason, Margins? margins) =>
        new(name, false, reason, margins?.A, margins?.B, margins?.Spread, margins?.Smaller ?? double.NegativeInfinity);

    private sealed record Margins(double A, double B, double Spread, double Smaller);

    private sealed record Verdict(string Name, bool Accepted, string Reason, double? MarginA, double? MarginB, double? Spread, double Score);
}
