using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The base of a kernel for a scalar-output window form over one series: row end >= width - 1 evaluates the form's
// numeric code on the window slice of the series, with no copy and no evaluation wrapper, and applies the direct
// lift's row rule: a finite result is the value of a valid row, anything else is the fill of an invalid row.
// Rows before the first full window get fill and invalid.
internal abstract class MathBlockWindowSliceKernel : MathBlockWindowPresentKernel
{
    // True when the row is invalid on the exceptions MathBlockOperation.EvaluateWith turns into an invalid result
    // (ArithmeticException, ArgumentOutOfRangeException, IndexOutOfRangeException). No target op throws on a
    // valid input, so it defaults to false and the row loop then has no try block.
    protected virtual bool InvalidOnDomainException => false;

    // The result of the form's numeric code on one window of the series.
    protected abstract float Evaluate(ReadOnlySpan<float> window);

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    protected sealed override void Rows(
        ReadOnlySpan<float> series,
        float parameter,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var count = series.Length;
        FillPrefix(width - 1, fill, values, valid);
        if (!present.IsEmpty)
        {
            RunPacked(series, present, width, maxMissing, fill, values, valid);
            return;
        }

        if (InvalidOnDomainException)
        {
            RunGuarded(series, count, width, fill, values, valid);
            return;
        }

        if (!values.IsEmpty && !valid.IsEmpty)
        {
            for (var end = width - 1; end < count; end++)
            {
                var result = Evaluate(series.Slice(end - width + 1, width));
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
                var result = Evaluate(series.Slice(end - width + 1, width));
                values[end] = Math.IsFinite(result) ? result : fill;
            }

            return;
        }

        if (!valid.IsEmpty)
        {
            for (var end = width - 1; end < count; end++)
                valid[end] = Math.IsFinite(Evaluate(series.Slice(end - width + 1, width)));
        }
    }

    // The masked rows: the form's code on the present values of each window.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private void RunPacked(
        ReadOnlySpan<float> series,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var packed = MathBlockWindowPackedRows.First(series, present);
        var through = MathBlockWindowPackedRows.Before(present, width);
        var slots = new MathBlockPresentSlots(present, width, maxMissing);
        if (InvalidOnDomainException)
        {
            for (var end = width - 1; end < series.Length; end++)
            {
                through += present[end];
                var rows = slots.Next(end);
                var result = rows != 0 ? EvaluateGuarded(packed.Slice(through - rows, rows)) : float.NaN;
                StoreRow(end, result, fill, values, valid);
            }

            return;
        }

        for (var end = width - 1; end < series.Length; end++)
        {
            through += present[end];
            var rows = slots.Next(end);
            var result = rows != 0 ? Evaluate(packed.Slice(through - rows, rows)) : float.NaN;
            StoreRow(end, result, fill, values, valid);
        }
    }

    internal static void FillPrefix(int prefixCount, float fill, Span<float> values, Span<bool> valid)
    {
        if (prefixCount <= 0)
            return;
        if (!values.IsEmpty)
            values[..prefixCount].Fill(fill);
        if (!valid.IsEmpty)
            valid[..prefixCount].Clear();
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static void StoreRow(int row, float result, float fill, Span<float> values, Span<bool> valid)
    {
        var finite = Math.IsFinite(result);
        if (!values.IsEmpty)
            values[row] = finite ? result : fill;
        if (!valid.IsEmpty)
            valid[row] = finite;
    }

    private void RunGuarded(ReadOnlySpan<float> series, int count, int width, float fill, Span<float> values, Span<bool> valid)
    {
        for (var end = width - 1; end < count; end++)
        {
            var result = EvaluateGuarded(series.Slice(end - width + 1, width));
            StoreRow(end, result, fill, values, valid);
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
