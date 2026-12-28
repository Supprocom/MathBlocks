namespace Supprocom.MathBlocks;

// The present rows of a series, packed once for the whole call. The present values of the window that ends at row end are
// the last ones packed up to end, so a masked row runs the plain form's code on a slice, with no copy per row.
internal static class MathBlockWindowPackedRows
{
    [ThreadStatic]
    private static float[]? first;

    [ThreadStatic]
    private static float[]? second;

    [ThreadStatic]
    private static bool[]? flags;

    internal static ReadOnlySpan<float> First(ReadOnlySpan<float> series, ReadOnlySpan<int> present) => Pack(series, present, ref first);

    internal static ReadOnlySpan<float> Second(ReadOnlySpan<float> series, ReadOnlySpan<int> present) => Pack(series, present, ref second);

    internal static ReadOnlySpan<bool> Flags(ReadOnlySpan<bool> series, ReadOnlySpan<int> present) => Pack(series, present, ref flags);

    private static ReadOnlySpan<T> Pack<T>(ReadOnlySpan<T> series, ReadOnlySpan<int> present, ref T[]? buffer)
    {
        if (buffer is null || buffer.Length < series.Length)
            buffer = new T[series.Length];
        var packed = 0;
        for (var index = 0; index < series.Length; index++)
            if (present[index] != 0)
                buffer[packed++] = series[index];
        return buffer.AsSpan(0, packed);
    }

    // The packed values up to and including row width - 2.
    internal static int Before(ReadOnlySpan<int> present, int width)
    {
        var held = 0;
        // UGG override: UGG7001
        // Why: counts the present slots in rows 0 through width - 2 before the first window ends at row width - 1.
        for (var row = 0; row < width - 1; row++)
            held += present[row];
        return held;
    }
}
