namespace Supprocom.MathBlocks;

// The tiles of the window forms that keep something per row in scratch: the term sources, and the masked forms other than
// the order statistics. A block takes one tile of rows at a time, writes the tile's rows and the width - 1 rows before
// them, and then evaluates the tile. One source for the plan and the device.
internal static class MathBlockWindowTile
{
    private enum TileSizing
    {
        // Both the fewest rows of a tile and the most counting threads per block; neither changes any result bit.
        BlockExtent = 128
    }

    internal const int Packers = (int)TileSizing.BlockExtent;

    // The rows of a tile for a block of lanes threads: at least one for every thread.
    internal static int Rows(int lanes)
    {
        if (lanes > (int)TileSizing.BlockExtent)
            return lanes;
        MathBlockTrace.RecordLimit(373, lanes, (int)TileSizing.BlockExtent);
        return (int)TileSizing.BlockExtent;
    }

    // The values of each series a tile of a series of at most rows values writes: its rows and the width - 1 before them,
    // which are rows of the series.
    internal static long Span(long rows, long width, int lanes)
    {
        long span = Rows(lanes) - 1 + width;
        return span < rows ? span : rows;
    }

    // The scratch values one thread of a block of lanes threads needs. A block holds Span values of each series the tile
    // writes; where rows can be missing (counted) also one count of present rows more than that and those of the counting
    // threads.
    internal static long ScratchValues(long rows, long width, int series, bool counted, int lanes)
    {
        long span = Span(rows, width, lanes);
        long values = series * span;
        if (counted)
            values += span + 1 + Packers;
        return (values + lanes - 1) / lanes;
    }
}
