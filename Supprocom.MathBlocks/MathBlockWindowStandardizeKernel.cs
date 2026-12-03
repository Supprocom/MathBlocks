namespace Supprocom.MathBlocks;

// The kernel of window.vector.standardize, whose lift is LastRow: the row is element [width - 1] of
// Standardize(window), valid only when every element of the standardized window is finite (the vector the lift
// evaluates is valid only then). Rows before the first full window get fill and invalid, and so does a row with a
// non-finite element. Only the last element is computed: MathBlockVectorMath.StandardizeLast decides the row's
// validity from the largest rounded numerator and the deviation (the argument is at StandardizedFinite).
internal sealed class MathBlockWindowStandardizeKernel : MathBlockWindowKernel
{
    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        float[]? values,
        bool[]? valid)
    {
        var series = inputs[0].AsVector().Span;
        for (var row = 0; row < width - 1; row++)
        {
            if (values is not null)
                values[row] = fill;
            if (valid is not null)
                valid[row] = false;
        }

        for (var end = width - 1; end < count; end++)
        {
            var finite = MathBlockVectorMath.StandardizeLast(series.Slice(end - width + 1, width), out var last);
            if (values is not null)
                values[end] = finite ? last : fill;
            if (valid is not null)
                valid[end] = finite;
        }
    }
}
