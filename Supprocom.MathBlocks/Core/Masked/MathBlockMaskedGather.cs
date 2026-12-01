namespace Supprocom.MathBlocks;

// The gather of the masked window lift: plain static methods over arrays and indices, with no allocation, no
// collections and no generics, so one source serves CoreCLR and the device. The cost of every method is a fixed
// number of steps in the window width (or in the gathered count), whatever the mask holds.
internal static class MathBlockMaskedGather
{
    // Writes into offsets the offset (0 .. width - 1) of each present slot of the window that starts at start, in
    // order, and returns their count n. The slots after n are left as they were.
    internal static int Positions(ReadOnlySpan<bool> presence, int start, int width, Span<int> offsets)
    {
        var count = 0;
        for (var slot = 0; slot < width; slot++)
        {
            if (presence[start + slot])
            {
                offsets[count] = slot;
                count++;
            }
        }
        return count;
    }

    // Copies the values of the first n gathered slots into scratch[0 .. n - 1], in window order.
    internal static void GatherValues(ReadOnlySpan<float> values, int start, ReadOnlySpan<int> offsets, int count, Span<float> scratch)
    {
        for (var index = 0; index < count; index++)
            scratch[index] = values[start + offsets[index]];
    }

    // The same for a Boolean series.
    internal static void GatherFlags(ReadOnlySpan<bool> values, int start, ReadOnlySpan<int> offsets, int count, Span<bool> scratch)
    {
        for (var index = 0; index < count; index++)
            scratch[index] = values[start + offsets[index]];
    }

    // Whether the row is computed: the last slot of the window is present and at most maxMissing slots are absent.
    internal static bool IsAdmissible(bool lastPresent, int width, int count, int maxMissing)
    {
        return lastPresent && width - count <= maxMissing;
    }

    // The window offset of a gathered index, or -1 when the index is -1 or outside the gathered slots.
    internal static int OriginalOffset(ReadOnlySpan<int> offsets, int count, int gathered)
    {
        if (gathered < 0 || gathered >= count)
            return -1;
        return offsets[gathered];
    }
}
