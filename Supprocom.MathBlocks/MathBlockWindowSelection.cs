using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// Sliding selection for the window.vector.minimum, maximum, arg-minimum, arg-maximum, median and quantile forms.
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
        // UGG override: UGG3105
        // Why: the caller asked for the validity rows only; they are already written.
        if (values.IsEmpty)
            return;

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
            if (row >= width - 1)
            {
                var extreme = deque[head];
                values[row] = position ? extreme - (row - width + 1) : x[extreme];
            }
        }
    }

    // Sliding order statistics for vector.quantile backed by thread-static dual heaps indexed by ring slot 0 .. width - 1
    // (eliminating per-call heap allocations and per-swap integer modulo instructions).
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void RunQuantile(
        ReadOnlySpan<float> x,
        int count,
        int width,
        float probability,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        if (probability is not (>= 0f and <= MathBlockBounds.UnitMaximum))
        {
            MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
            return;
        }

        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        if (count < width)
            return;

        if (width == MathBlockSampleSizes.Single)
        {
            if (!values.IsEmpty)
                x[..count].CopyTo(values);
            if (!valid.IsEmpty)
                valid[..count].Fill(true);
            return;
        }

        var position = probability * (width - 1);
        var lowerIndex = (int)Math.Floor(position);
        var upperIndex = (int)Math.Ceiling(position);
        var weight = position - lowerIndex;
        var oneMinusWeight = 1f - weight;
        var sameIndex = lowerIndex == upperIndex;
        var target = lowerIndex + 1;
        var heaps = new OrderStatisticHeaps(width);
        var slot = 0;
        var writeValues = !values.IsEmpty;
        var writeValid = !valid.IsEmpty;

        for (var row = 0; row < count; row++)
        {
            if (row >= width)
                heaps.Remove(slot);
            heaps.SetSlot(slot, x[row], row);
            heaps.Insert(slot);
            heaps.Rebalance(row + 1 < target ? row + 1 : target);
            slot++;
            if (slot == width)
                slot = 0;
            if (row < width - 1)
                continue;

            var lower = heaps.LowerHeadValue;
            var upper = sameIndex ? lower : heaps.UpperHeadValue;
            var result = lower * oneMinusWeight + upper * weight;
            var finite = Math.IsFinite(result);
            if (writeValues)
                values[row] = finite ? result : fill;
            if (writeValid)
                valid[row] = finite;
        }
    }

    // Maps a finite single to a 32-bit signed integer key whose signed order is the IEEE 754 total order, with -0 before +0.
    internal static int TotalOrderKey(float value)
    {
        var bits = BitConverter.SingleToInt32Bits(value);
        return bits >= 0 ? bits : bits ^ int.MaxValue;
    }

    private ref struct OrderStatisticHeaps
    {
        private readonly int[] lower;
        private readonly int[] upper;
        private readonly int[] positions;
        private readonly int[] sides;
        private readonly float[] ringValues;
        private readonly int[] ringRows;
        private int lowerCount;
        private int upperCount;

        internal OrderStatisticHeaps(int width)
        {
            lower = MathBlockWindowScratch.HeapLower(width);
            upper = MathBlockWindowScratch.HeapUpper(width);
            positions = MathBlockWindowScratch.HeapPositions(width);
            sides = MathBlockWindowScratch.HeapSides(width);
            ringValues = MathBlockWindowScratch.HeapRingValues(width);
            ringRows = MathBlockWindowScratch.HeapRingRows(width);
            lowerCount = 0;
            upperCount = 0;
        }

        internal readonly float LowerHeadValue => ringValues[lower[0]];

        internal readonly float UpperHeadValue => ringValues[upper[0]];

        internal readonly void SetSlot(int slot, float value, int row)
        {
            ringValues[slot] = value;
            ringRows[slot] = row;
        }

        internal void Insert(int slot)
        {
            if (lowerCount == 0 && upperCount == 0)
            {
                Push(lower, ref lowerCount, slot, 0, true);
                return;
            }

            if (lowerCount == 0)
            {
                Push(upper, ref upperCount, slot, 1, false);
                return;
            }

            var head = lower[0];
            var value = ringValues[slot];
            var headValue = ringValues[head];
            var greaterThanLowerHead = value > headValue || (value == headValue && ringRows[slot] > ringRows[head]);
            if (!greaterThanLowerHead)
                Push(lower, ref lowerCount, slot, 0, true);
            else
                Push(upper, ref upperCount, slot, 1, false);
        }

        internal void Remove(int slot)
        {
            if (sides[slot] == 0)
                RemoveFrom(lower, ref lowerCount, slot, true);
            else
                RemoveFrom(upper, ref upperCount, slot, false);
        }

        internal void Rebalance(int lowerTarget)
        {
            while (lowerCount > lowerTarget)
            {
                var headSlot = lower[0];
                RemoveFrom(lower, ref lowerCount, headSlot, true);
                Push(upper, ref upperCount, headSlot, 1, false);
            }

            while (lowerCount < lowerTarget)
            {
                var headSlot = upper[0];
                RemoveFrom(upper, ref upperCount, headSlot, false);
                Push(lower, ref lowerCount, headSlot, 0, true);
            }
        }

        private void Push(int[] heap, ref int heapCount, int slot, int side, bool maximum)
        {
            var position = heapCount++;
            sides[slot] = side;
            SiftUp(heap, position, slot, maximum);
        }

        private void RemoveFrom(int[] heap, ref int heapCount, int slot, bool maximum)
        {
            var position = positions[slot];
            var replacement = heap[--heapCount];
            if (position >= heapCount)
                return;
            if (position > 0)
            {
                var parentSlot = heap[(position - 1) >> 1];
                var rv = ringValues[replacement];
                var pv = ringValues[parentSlot];
                var precedesParent = maximum
                    ? (rv > pv || (rv == pv && ringRows[replacement] > ringRows[parentSlot]))
                    : (rv < pv || (rv == pv && ringRows[replacement] < ringRows[parentSlot]));
                if (precedesParent)
                {
                    SiftUp(heap, position, replacement, maximum);
                    return;
                }
            }

            SiftDown(heap, heapCount, position, replacement, maximum);
        }

        private readonly void SiftUp(int[] heap, int position, int slot, bool maximum)
        {
            var value = ringValues[slot];
            var row = ringRows[slot];
            while (position > 0)
            {
                var parent = (position - 1) >> 1;
                var parentSlot = heap[parent];
                var pv = ringValues[parentSlot];
                var precedes = maximum
                    ? (value > pv || (value == pv && row > ringRows[parentSlot]))
                    : (value < pv || (value == pv && row < ringRows[parentSlot]));
                if (!precedes)
                    break;
                heap[position] = parentSlot;
                positions[parentSlot] = position;
                position = parent;
            }

            heap[position] = slot;
            positions[slot] = position;
        }

        private readonly void SiftDown(int[] heap, int heapCount, int position, int slot, bool maximum)
        {
            var value = ringValues[slot];
            var row = ringRows[slot];
            while (true)
            {
                var left = (position << 1) + 1;
                if (left >= heapCount)
                    break;
                var selected = left;
                var selectedSlot = heap[left];
                var selectedValue = ringValues[selectedSlot];
                var selectedRow = ringRows[selectedSlot];
                var right = left + 1;
                if (right < heapCount)
                {
                    var rightSlot = heap[right];
                    var rightValue = ringValues[rightSlot];
                    var rightRow = ringRows[rightSlot];
                    var rightPrecedes = maximum
                        ? (rightValue > selectedValue || (rightValue == selectedValue && rightRow > selectedRow))
                        : (rightValue < selectedValue || (rightValue == selectedValue && rightRow < selectedRow));
                    if (rightPrecedes)
                    {
                        selected = right;
                        selectedSlot = rightSlot;
                        selectedValue = rightValue;
                        selectedRow = rightRow;
                    }
                }

                var childPrecedes = maximum
                    ? (selectedValue > value || (selectedValue == value && selectedRow > row))
                    : (selectedValue < value || (selectedValue == value && selectedRow < row));
                if (!childPrecedes)
                    break;
                heap[position] = selectedSlot;
                positions[selectedSlot] = position;
                position = selected;
            }

            heap[position] = slot;
            positions[slot] = position;
        }
    }
}
