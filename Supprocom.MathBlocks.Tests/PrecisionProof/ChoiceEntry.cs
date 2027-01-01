namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>One row of the choice table. The margins are the reference time minus the candidate time in each pass, in nanoseconds per row (positive: the candidate is faster).</summary>
/// <param name="Key">What the choice is for.</param>
/// <param name="Chosen">The chosen candidate; the reference name when no candidate passed the rule.</param>
/// <param name="MarginA">The margin in pass A of the chosen candidate, or, when the reference is chosen, of the best rejected candidate; null when there is none.</param>
/// <param name="MarginB">The margin in pass B.</param>
/// <param name="Spread">The pass-to-pass spread the margins were compared with.</param>
/// <param name="Reason">Why this candidate was chosen, or why each other candidate was rejected.</param>
internal sealed record ChoiceEntry(ChoiceKey Key, string Chosen, double? MarginA, double? MarginB, double? Spread, string Reason);
