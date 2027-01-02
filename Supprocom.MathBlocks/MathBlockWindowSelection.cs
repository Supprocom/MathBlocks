using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// Sliding selection for the window.vector.minimum, maximum, arg-minimum and arg-maximum forms.
// Selection does no arithmetic on the values, and each structure orders the window exactly as its source does, so
// every row has the bits of the source evaluated on that window.
internal static class MathBlockWindowSelection
{
    // Monotone deque (Lemire, 2006) backed by thread-static scratch so warm calls allocate 0 bytes.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void RunExtreme(
        ReadOnlySpan<float> x,
        int count,
        int width,
        float fill,
        bool maximum,
        bool position,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        if (count < width)
            return;

        if (!valid.IsEmpty)
            valid[(width - 1)..count].Fill(true);
        if (values.IsEmpty)
        {
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.WorkSkipped(4);
            return;
        }

        var deque = MathBlockWindowScratch.SelectionDeque(width);
        var head = 0;
        var size = 0;
        for (var row = 0; row < count; row++)
        {
            if (size > 0 && deque[head] <= row - width)
            {
                head = head + 1 == width ? 0 : head + 1;
                size--;
            }

            var value = x[row];
            if (position)
            {
                while (size > 0)
                {
                    var tail = head + size - 1;
                    if (tail >= width)
                        tail -= width;
                    var last = x[deque[tail]];
                    if (!(maximum ? last < value : last > value))
                        break;
                    size--;
                }
            }
            else
            {
                var valueKey = TotalOrderKey(value);
                while (size > 0)
                {
                    var tail = head + size - 1;
                    if (tail >= width)
                        tail -= width;
                    var lastKey = TotalOrderKey(x[deque[tail]]);
                    if (!(maximum ? lastKey <= valueKey : lastKey >= valueKey))
                        break;
                    size--;
                }
            }

            var slot = head + size;
            if (slot >= width)
                slot -= width;
            deque[slot] = row;
            size++;
            // UGG override: UGG7001
            // Why: the first full window of width elements ends at row width - 1.
            if (row >= width - 1)
            {
                var extreme = deque[head];
                values[row] = position ? extreme - (row - width + 1) : x[extreme];
            }
        }
    }

    // Maps a finite single to a 32-bit signed integer key whose signed order is the IEEE 754 total order, with -0 before +0.
    internal static int TotalOrderKey(float value)
    {
        var bits = BitConverter.SingleToInt32Bits(value);
        return bits >= 0 ? bits : bits ^ int.MaxValue;
    }
}
