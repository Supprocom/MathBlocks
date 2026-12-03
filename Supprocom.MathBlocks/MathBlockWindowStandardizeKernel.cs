namespace Supprocom.MathBlocks;

// The kernel of window.vector.standardize, whose lift is LastRow: the row is element [width - 1] of
// Standardize(window), valid only when every element of the standardized window is finite (the vector the lift
// evaluates is valid only then). Rows before the first full window get fill and invalid, and so does a row with a
// non-finite element. The window is standardized by MathBlockVectorMath.StandardizeSpan, the code the public
// Standardize runs, into one buffer reused across rows.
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

        var buffer = new float[width];
        for (var end = width - 1; end < count; end++)
        {
            MathBlockVectorMath.StandardizeSpan(series.Slice(end - width + 1, width), buffer);
            var finite = true;
            for (var index = 0; index < buffer.Length && finite; index++)
                finite = Math.IsFinite(buffer[index]);
            if (values is not null)
                values[end] = finite ? buffer[width - 1] : fill;
            if (valid is not null)
                valid[end] = finite;
        }
    }
}
