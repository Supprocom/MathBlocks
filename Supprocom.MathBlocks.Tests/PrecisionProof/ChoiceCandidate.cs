namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>A candidate implementation with its time in each of the two passes (null when a pass has no row for it) and its bit-parity result.</summary>
/// <param name="Name">The candidate name.</param>
/// <param name="NanosecondsA">The time per row in pass A.</param>
/// <param name="NanosecondsB">The time per row in pass B.</param>
/// <param name="Parity">The bit-parity result against the reference.</param>
internal sealed record ChoiceCandidate(string Name, double? NanosecondsA, double? NanosecondsB, ChoiceParity Parity);
