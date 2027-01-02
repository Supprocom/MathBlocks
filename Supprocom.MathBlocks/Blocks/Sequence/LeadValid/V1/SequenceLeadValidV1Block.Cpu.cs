namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // The validity form of the lead: the rows for which the lead takes a value of the series.
    // Returns false when any count is not a non-negative integer.
    internal static bool SequenceLeadValidity(
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        int distance,
        MathBlockFlagOutput valid)
    {
        var count = counts.Length;
        var shift = Math.Min(distance, count);
        if (shift > 0 && !CountsAreValid(counts[..shift]))
            return false;
        var validCount = count - shift;
        var outFlags = valid.Flags;
        if (!outFlags.IsEmpty)
        {
            if (validCount > 0 && !ShiftValidityFlags(available[shift..count], counts[shift..count], distance, outFlags[..validCount]))
                return false;
            if (validCount < count)
                outFlags[validCount..count].Clear();
            return true;
        }

        if (validCount > 0 && !WriteShiftedValidityChunks(available[shift..count], counts[shift..count], distance, 0, valid))
            return false;
        if (validCount < count)
            WriteFalseChunks(valid, validCount, count - validCount);
        return true;
    }
}
