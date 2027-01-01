namespace Supprocom.MathBlocks;

// The tiles of the window forms that keep something per row in scratch: the term sources, and the masked forms other than
// the order statistics. A block takes one tile of rows at a time, writes the tile's rows and the width - 1 rows before
// them, and then evaluates the tile. One source for the plan and the device.
internal static class MathBlockWindowTile
{
    // UGG override: UGG7001
    // Why: the rows of a tile; a short tile keeps the scratch small and gives every block work on a short series. It changes speed and no result bit.
    internal const int Rows = 128;

    // UGG override: UGG7001
    // Why: the most threads of a block that count the present rows of a tile; the scratch holds one count for each and no result bit depends on it.
    internal const int Packers = 128;

    // The scratch values one thread of a block of lanes threads needs. A block holds Rows - 1 + width values of each series
    // the tile writes; where rows can be missing (counted) also one count of present rows more than that and those of the
    // counting threads.
    internal static long ScratchValues(long width, int series, bool counted, int lanes)
    {
        long span = Rows - 1 + width;
        long values = series * span;
        if (counted)
            values += span + 1 + Packers;
        return (values + lanes - 1) / lanes;
    }
}
