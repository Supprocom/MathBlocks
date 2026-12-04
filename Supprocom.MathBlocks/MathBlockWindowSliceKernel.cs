namespace Supprocom.MathBlocks;

// The base of a kernel for a scalar-output window form over one series: row end >= width - 1 evaluates the form's
// numeric code on the window slice of the series, with no copy and no evaluation wrapper, and applies the direct
// lift's row rule: a finite result is the value of a valid row, anything else is the fill of an invalid row.
// Rows before the first full window get fill and invalid.
internal abstract class MathBlockWindowSliceKernel : MathBlockWindowKernel
{
    // True when the row is invalid on the exceptions MathBlockOperation.EvaluateWith turns into an invalid result
    // (ArithmeticException, ArgumentOutOfRangeException, IndexOutOfRangeException). No target op throws on a
    // valid input, so it defaults to false and the row loop then has no try block.
    protected virtual bool InvalidOnDomainException => false;

    // The result of the form's numeric code on one window of the series.
    protected abstract float Evaluate(ReadOnlySpan<float> window);

    internal sealed override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        float[]? values,
        bool[]? valid)
    {
        var series = inputs[0].AsVector().Span;
        var guarded = InvalidOnDomainException;
        for (var row = 0; row < width - 1; row++)
        {
            if (values is not null)
                values[row] = fill;
            if (valid is not null)
                valid[row] = false;
        }
        for (var end = width - 1; end < count; end++)
        {
            var window = series.Slice(end - width + 1, width);
            var result = guarded ? EvaluateGuarded(window) : Evaluate(window);
            var finite = Math.IsFinite(result);
            if (values is not null)
                values[end] = finite ? result : fill;
            if (valid is not null)
                valid[end] = finite;
        }
    }

    private float EvaluateGuarded(ReadOnlySpan<float> window)
    {
        try
        {
            return Evaluate(window);
        }
        catch (ArithmeticException)
        {
            return float.NaN;
        }
        catch (ArgumentOutOfRangeException)
        {
            return float.NaN;
        }
        catch (IndexOutOfRangeException)
        {
            return float.NaN;
        }
    }
}
