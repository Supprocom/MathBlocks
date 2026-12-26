namespace Supprocom.MathBlocks;

// The base of a kernel for a scalar-output window form over two paired series: row end >= width - 1 evaluates the form's
// numeric code on the paired window slices of both series, with no copy and no evaluation wrapper, and applies the direct
// lift's row rule: a finite result is the value of a valid row, anything else is the fill of an invalid row.
internal abstract class MathBlockWindowPairSliceKernel : MathBlockWindowPresentSeriesKernel
{
    protected abstract float Evaluate(ReadOnlySpan<float> left, ReadOnlySpan<float> right);

    internal sealed override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var first = inputs[0].AsVector().Span;
        var second = inputs[1].AsVector().Span;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);

        if (!values.IsEmpty && !valid.IsEmpty)
        {
            for (var end = width - 1; end < count; end++)
            {
                var start = end - width + 1;
                var result = Evaluate(first.Slice(start, width), second.Slice(start, width));
                var finite = Math.IsFinite(result);
                values[end] = finite ? result : fill;
                valid[end] = finite;
            }

            return;
        }

        if (!values.IsEmpty)
        {
            for (var end = width - 1; end < count; end++)
            {
                var start = end - width + 1;
                var result = Evaluate(first.Slice(start, width), second.Slice(start, width));
                values[end] = Math.IsFinite(result) ? result : fill;
            }

            return;
        }

        if (!valid.IsEmpty)
        {
            for (var end = width - 1; end < count; end++)
            {
                var start = end - width + 1;
                valid[end] = Math.IsFinite(Evaluate(first.Slice(start, width), second.Slice(start, width)));
            }
        }
    }

    // The masked rows: the form's code on the present values of each window.
    internal sealed override void RunPresent(
        ReadOnlySpan<MathBlockValue> inputs,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var first = MathBlockWindowPackedRows.First(inputs[0].AsVector().Span, present);
        var second = MathBlockWindowPackedRows.Second(inputs[1].AsVector().Span, present);
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var through = MathBlockWindowPackedRows.Before(present, width);
        var slots = new MathBlockPresentSlots(present, width, maxMissing);
        for (var end = width - 1; end < present.Length; end++)
        {
            through += present[end];
            var rows = slots.Next(end);
            var result = rows != 0 ? Evaluate(first.Slice(through - rows, rows), second.Slice(through - rows, rows)) : float.NaN;
            MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
        }
    }
}
