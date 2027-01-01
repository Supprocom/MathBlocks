namespace Supprocom.MathBlocks;

// The working memory of the window forms, one source for the planner and the device.
internal static class MathBlockWindowScratchSize
{
    // The 4-byte values of scratch one thread of a block of lanes threads needs for the form with this source number (a form's
    // opcode / 2: a masked form's is FirstMasked plus that of the source it evaluates), for a series of at most rows values at
    // this width. The order statistics share a sorted group (MathBlockOrderStatistic.ScratchValues); the term sources and the
    // other masked forms a tile (MathBlockWindowTile.ScratchValues), none for a width below 1, which the device refuses before
    // it reads scratch; the distance and Spearman correlations keep one window in the threads of a warp; the pair counts keep
    // two buffers of 64-bit sums; the other sources need none.
    internal static long Values(int number, long width, long rows, int lanes)
    {
        bool masked = number >= MathBlockWindowSource.FirstMasked;
        int source = masked ? number - MathBlockWindowSource.FirstMasked : number;
        if (MathBlockWindowSource.IsOrderStatistic(source))
            return MathBlockOrderStatistic.ScratchValues(rows, width, lanes);
        bool terms = MathBlockWindowSource.HasTerms(source);
        if (terms || masked)
        {
            // A term source writes one value a row; a masked form writes the present values of each series and their counts.
            return width <= 0L
                ? 0L
                : MathBlockWindowTile.ScratchValues(rows, width, terms ? 1 : MathBlockWindowSource.SeriesCount(source), !terms, lanes);
        }
        if (source == MathBlockWindowSource.DistanceCorrelation)
            return MathBlockDistanceWindow.ScratchValues(width, lanes);
        // Spearman shares its window as distance correlation does and keeps two doubled ranks a member.
        if (source == MathBlockWindowSource.SpearmanCorrelation)
            return 2L * MathBlockDistanceWindow.Slots(width, lanes);
        // UGG override: UGG7001
        // Why: Kendall tau-b keeps two buffers of three 64-bit counts and one (12 values), the recurrence rate two of one count (4).
        return source == MathBlockWindowSource.KendallTauB ? 12L : source == MathBlockWindowSource.RecurrenceRate ? 4L : 0L;
    }
}
