namespace Supprocom.MathBlocks;

// The base of a kernel for a scalar-output window form over two paired series: row end >= width - 1 evaluates the form's
// numeric code on the paired window slices of both series, with no copy and no evaluation wrapper, and applies the direct
// lift's row rule: a finite result is the value of a valid row, anything else is the fill of an invalid row.
internal abstract class MathBlockWindowPairSliceKernel : MathBlockWindowKernel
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
        for (var row = 0; row < width - 1; row++)
        {
            if (!values.IsEmpty)
                values[row] = fill;
            if (!valid.IsEmpty)
                valid[row] = false;
        }

        for (var end = width - 1; end < count; end++)
        {
            var start = end - width + 1;
            var result = Evaluate(first.Slice(start, width), second.Slice(start, width));
            var finite = Math.IsFinite(result);
            if (!values.IsEmpty)
                values[end] = finite ? result : fill;
            if (!valid.IsEmpty)
                valid[end] = finite;
        }
    }
}
