namespace Supprocom.MathBlocks;

/// <summary>Selects the floating-point precision of a MathBlocks evaluation.</summary>
/// <remarks>One program has one precision: every value of an evaluation, its inputs and its results, has the same precision.</remarks>
// CA1720: Single and Double are the names of the two precisions, as the IEEE names binary32 and binary64 are known in the API of the owner's order.
#pragma warning disable CA1720
public enum MathBlockPrecision
{
    /// <summary>IEEE binary32, the precision of every earlier version and the default.</summary>
    Single = 0,

    /// <summary>IEEE binary64, with bits identical on every route.</summary>
    Double = 1
}
#pragma warning restore CA1720
