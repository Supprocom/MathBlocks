namespace Supprocom.MathBlocks;

// The gather of the masked window lift: plain static methods over pointers and indices, with no allocation, no
// collections and no generics, so one source serves CoreCLR and the device (a span built from a pointer does not
// translate; pointers do). The presence and Boolean series are ints, 0 for false and 1 for true, as the device holds
// them; on CoreCLR the caller passes int copies of its bool arrays. The row decision (Row), the gather and the mapping
// of an index result back to the window (Result) live only here: CoreCLR and the device both call them. The cost of every method is a fixed number of steps in the
// window width (or in the gathered count), whatever the mask holds.
internal static unsafe class MathBlockMaskedGather
{
    // Writes into offsets the offset (0 .. width - 1) of each present slot of the window that starts at start, in
    // order, and returns their count n. The slots after n are left as they were.
    internal static int Positions(int* presence, int start, int width, int* offsets)
    {
        var count = 0;
        for (var slot = 0; slot < width; slot++)
        {
            if (presence[start + slot] != 0)
            {
                offsets[count] = slot;
                count++;
            }
        }
        return count;
    }

    // Copies the values of the first count gathered slots into scratch[0 .. count - 1], in window order.
    internal static void GatherValues(float* values, int start, int* offsets, int count, float* scratch)
    {
        for (var index = 0; index < count; index++)
            scratch[index] = values[start + offsets[index]];
    }

    // The same for a Boolean series.
    internal static void GatherFlags(int* values, int start, int* offsets, int count, int* scratch)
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
    internal static int OriginalOffset(int* offsets, int count, int gathered)
    {
        if (gathered < 0 || gathered >= count)
            return -1;
        return offsets[gathered];
    }

    // The row decision of the masked window lift for the window ending at slot end: -1 when the row is not computed (slot end is
    // absent, or more than maxMissing slots of the window are absent), otherwise the count n of present slots, with their window
    // offsets in offsets[0 .. n - 1]. The presence array is read from end - width + 1 to end only.
    internal static int Row(int* presence, int end, int width, int maxMissing, int* offsets)
    {
        if (presence[end] == 0)
            return -1;
        var count = Positions(presence, end - width + 1, width, offsets);
        return IsAdmissible(true, width, count, maxMissing) ? count : -1;
    }

    // The value of a row from the source's result on the gathered slots: an index source (mapsIndex 1) gives its index into the
    // gathered slots, which becomes the window offset of that slot (or -1); every other source's result is kept.
    internal static float Result(int mapsIndex, float value, int* offsets, int count)
    {
        if (mapsIndex == 0)
            return value;
        return OriginalOffset(offsets, count, (int)value);
    }
}
