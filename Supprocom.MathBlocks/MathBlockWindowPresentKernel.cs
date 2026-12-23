namespace Supprocom.MathBlocks;

// A window kernel over one series and at most one scalar parameter that also evaluates the masked form: a row is computed
// from the present rows of its window. An empty presence means every row is present, which is the unmasked form; otherwise
// presence holds 0 or 1 per row.
internal abstract class MathBlockWindowPresentKernel : MathBlockWindowKernel
{
    [ThreadStatic]
    private static float[]? presentValues;

    protected virtual bool HasParameter => false;

    internal sealed override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid) =>
        Rows(inputs[0].AsVector().Span, HasParameter ? inputs[1].AsScalar() : 0f, default, width, 0, fill, values, valid);

    // The masked form's rows: row t is computed when slot t is present and at most maxMissing slots of its window are not.
    internal void RunPresent(
        ReadOnlySpan<float> series,
        float parameter,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid) =>
        Rows(series, parameter, present, width, maxMissing, fill, values, valid);

    // The series with 0 in place of every absent row; the series itself when every row is present. An absent 0 leaves a
    // sum as it is, so a window of this series sums to the sum of the window's present values.
    internal static ReadOnlySpan<float> Present(ReadOnlySpan<float> series, ReadOnlySpan<int> present)
    {
        if (present.IsEmpty)
            return series;
        if (presentValues is null || presentValues.Length < series.Length)
            presentValues = new float[series.Length];
        for (var index = 0; index < series.Length; index++)
            presentValues[index] = present[index] != 0 ? series[index] : 0f;
        return presentValues.AsSpan(0, series.Length);
    }

    // Fills every row; either output span may be empty, as for Run.
    protected abstract void Rows(
        ReadOnlySpan<float> series,
        float parameter,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid);
}

// The count of present slots of each window in turn.
internal ref struct MathBlockPresentSlots
{
    private readonly ReadOnlySpan<int> present;
    private readonly int width;
    private readonly int maxMissing;
    private int slots;

    internal MathBlockPresentSlots(ReadOnlySpan<int> present, int width, int maxMissing)
    {
        this.present = present;
        this.width = width;
        this.maxMissing = maxMissing;
        slots = 0;
        if (!present.IsEmpty)
            for (var row = 0; row < width - 1; row++)
                slots += present[row];
    }

    // The present slots of the window that ends at end, or 0 when the row is not computed. Called for end = width - 1,
    // width and so on in turn.
    internal int Next(int end)
    {
        if (present.IsEmpty)
            return width;
        var held = slots + present[end];
        slots = held - present[end - width + 1];
        return present[end] != 0 && width - held <= maxMissing ? held : 0;
    }
}
