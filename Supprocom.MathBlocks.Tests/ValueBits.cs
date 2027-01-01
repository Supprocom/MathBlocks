namespace Supprocom.MathBlocks.Tests;

/// <summary>Compares two results bit for bit.</summary>
internal static class ValueBits
{
    /// <summary>
    /// Says whether both have the same validity and kind and, when valid, the same flags of a Boolean vector or the same bits of every number of a vector.
    /// </summary>
    internal static bool IsExact(MathBlockValue expected, MathBlockValue actual)
    {
        if (expected.IsValid != actual.IsValid || expected.Type.Kind != actual.Type.Kind)
            return false;
        if (!expected.IsValid)
            return true;
        if (expected.Type.Kind == MathBlockValueKind.BooleanVector)
            return expected.AsBooleanVector().SequenceEqual(actual.AsBooleanVector());
        return expected.AsVector().Select(BitConverter.SingleToInt32Bits)
            .SequenceEqual(actual.AsVector().Select(BitConverter.SingleToInt32Bits));
    }
}
