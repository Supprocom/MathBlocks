namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>The bit-parity result of a candidate against the reference.</summary>
internal enum ChoiceParity
{
    /// <summary>The proof file has no result for the candidate; it counts as not proven.</summary>
    Missing,

    /// <summary>The candidate equals the reference on every proof input.</summary>
    Equal,

    /// <summary>The candidate differs from the reference on at least one proof input.</summary>
    Different
}
