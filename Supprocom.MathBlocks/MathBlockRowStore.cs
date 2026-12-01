namespace Supprocom.MathBlocks;

// Writes one row of a window or elementwise result: the value when the row is computed, the fill otherwise, and the
// validity flag. Either array may be null when the caller wants only the other.
internal static class MathBlockRowStore
{
    internal static void Store(float[]? values, bool[]? valid, int row, float fill, float value, bool computed)
    {
        if (values is not null)
            values[row] = computed ? value : fill;
        if (valid is not null)
            valid[row] = computed;
    }
}
