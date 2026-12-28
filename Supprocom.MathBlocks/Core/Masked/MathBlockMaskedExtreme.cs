namespace Supprocom.MathBlocks;

// The sliding core of the masked window.vector.minimum, maximum, arg-minimum and arg-maximum: a monotone deque over the
// present slots only, the masked counterpart of MathBlockWindowSelection.RunExtreme. Plain static methods over pointers
// and indices, with no allocation, no collections and no generics, so one source serves CoreCLR and the device. The
// presence series is ints, 0 for false and 1 for true, as the device holds it.
//
// Every row has the bits of the source on the window's present values:
//   - The row is the fill (flag false) when slot end is absent, or when more than maxMissing slots of the window are absent.
//     The absent count of the window is kept by adding and removing one slot per row.
//   - vector.minimum and vector.maximum fold the gathered slots with the IEEE minimum and maximum, which put -0 below +0.
//     The deque compares the total order key of the values (every value is finite), so its head holds the folded result.
//   - vector.arg-minimum and vector.arg-maximum return the first gathered slot whose value compares strictly lower (higher),
//     -0 equal to +0. The deque pops only strictly worse values, so among equal values the earliest slot stays at the head.
//     The result is that slot's offset in the original window, which is the window offset the form returns.
// Only present slots enter the deque, so an absent slot's value is never read. The cost per row is amortized constant in the
// width; the work of one call is the rows plus width - 1 priming slots, whatever the mask holds. The deque is a ring of
// capacity width in the caller's int scratch.
internal static unsafe class MathBlockMaskedExtreme
{
    // UGG override: UGG7001
    // Why: the current row occupies one slot of the trailing window, so rows before width - 1 cannot hold a full window; fixed by definition, not a setting.
    private const int OneRow = 1;

    // Rows rowBegin .. rowEnd - 1 (0 <= rowBegin <= rowEnd <= the series length, 1 <= width <= the series length, 0 <= maxMissing < width).
    // A row before width - 1 is the fill. emitFlags 0 writes values[row] (the value, or the fill), 1 writes flags[row] (1 or 0);
    // the other pointer is not touched. The calls of different row ranges are independent and write only their rows.
    internal static void Rows(
        float* x,
        int* presence,
        int width,
        int maxMissing,
        bool maximum,
        bool position,
        int rowBegin,
        int rowEnd,
        int* deque,
        float fill,
        bool emitFlags,
        float* values,
        int* flags)
    {
        var row = rowBegin;
        while (row < rowEnd && row < width - OneRow)
        {
            if (emitFlags)
                flags[row] = 0;
            else
                values[row] = fill;
            row++;
        }
        if (row >= rowEnd)
            return;

        var firstRow = row;
        var head = 0;
        var size = 0;
        var absent = 0;
        for (var slot = firstRow - width + 1; slot < rowEnd; slot++)
        {
            var windowStart = slot - width + 1;
            // The slot that leaves the window: out of the count and, when present and at the head, out of the deque.
            if (slot - width >= firstRow - width + 1 && presence[slot - width] == 0)
                absent--;
            if (size > 0 && deque[head] < windowStart)
            {
                head = head + 1 == width ? 0 : head + 1;
                size--;
            }
            if (presence[slot] == 0)
            {
                absent++;
            }
            else
            {
                var value = x[slot];
                while (size > 0)
                {
                    var tail = head + size - 1;
                    if (tail >= width)
                        tail -= width;
                    var last = x[deque[tail]];
                    bool pop;
                    if (position)
                        pop = maximum ? last < value : last > value;
                    else
                        pop = maximum ? OrderKey(last) <= OrderKey(value) : OrderKey(last) >= OrderKey(value);
                    if (!pop)
                        break;
                    size--;
                }
                var place = head + size;
                if (place >= width)
                    place -= width;
                deque[place] = slot;
                size++;
            }
            if (slot < firstRow)
                continue;
            var computed = presence[slot] != 0 && absent <= maxMissing;
            if (emitFlags)
            {
                flags[slot] = computed ? 1 : 0;
            }
            else if (computed)
            {
                var extreme = deque[head];
                values[slot] = position ? (float)(extreme - windowStart) : x[extreme];
            }
            else
            {
                values[slot] = fill;
            }
        }
    }

    // Maps a finite single to an integer whose signed order is the IEEE 754 total order, with -0 before +0.
    private static int OrderKey(float value)
    {
        var bits = System.BitConverter.SingleToInt32Bits(value);
        return bits >= 0 ? bits : bits ^ int.MaxValue;
    }
}
