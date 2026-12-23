namespace Supprocom.MathBlocks;

// The kernel of window.vector.standardize, whose lift is LastRow: the row is element [width - 1] of
// Standardize(window), valid only when every element of the standardized window is finite (the vector the lift
// evaluates is valid only then). Rows before the first full window get fill and invalid, and so does a row with a
// non-finite element. Only the last element is computed: MathBlockVectorMath.StandardizeLast decides the row's
// validity from the largest rounded numerator and the deviation (the argument is at StandardizedFinite).
internal sealed class MathBlockWindowStandardizeKernel : MathBlockWindowPresentKernel
{
    protected override void Rows(
        ReadOnlySpan<float> series,
        float parameter,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var masked = !present.IsEmpty;
        var held = masked ? MathBlockWindowPackedRows.First(series, present) : series;
        var through = masked ? MathBlockWindowPackedRows.Before(present, width) : width - 1;
        var slots = new MathBlockPresentSlots(present, width, maxMissing);
        for (var end = width - 1; end < series.Length; end++)
        {
            through += masked ? present[end] : 1;
            var rows = slots.Next(end);
            var last = 0f;
            var finite = rows != 0 && MathBlockVectorMath.StandardizeLast(held.Slice(through - rows, rows), out last);
            if (!values.IsEmpty)
                values[end] = finite ? last : fill;
            if (!valid.IsEmpty)
                valid[end] = finite;
        }
    }
}
