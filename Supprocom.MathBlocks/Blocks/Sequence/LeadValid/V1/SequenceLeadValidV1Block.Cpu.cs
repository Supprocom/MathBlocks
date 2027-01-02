namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // The validity form of the lead: the rows for which the lead takes a value of the series.
    internal static void SequenceLeadValidity(
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        int distance,
        MathBlockFlagOutput valid)
    {
        var count = counts.Length;
        var shift = Math.Min(distance, count);
        var validCount = count - shift;
        var outFlags = valid.Flags;
        if (!outFlags.IsEmpty)
        {
            if (validCount > 0)
                ShiftValidityFlags(available[shift..count], counts[shift..count], distance, outFlags[..validCount]);
            if (validCount < count)
                outFlags[validCount..count].Clear();
        }
        else
        {
            if (validCount > 0)
                WriteShiftedValidityChunks(available[shift..count], counts[shift..count], distance, 0, valid);
            if (validCount < count)
                WriteFalseChunks(valid, validCount, count - validCount);
        }
    }
}
