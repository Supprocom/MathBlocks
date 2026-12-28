namespace Supprocom.MathBlocks;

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
        {
            // UGG override: UGG7001
            // Why: the initial sliding count covers the width - 1 slots before the first window ends at row width - 1; Next adds slot end.
            for (var row = 0; row < width - 1; row++)
                slots += present[row];
        }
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
