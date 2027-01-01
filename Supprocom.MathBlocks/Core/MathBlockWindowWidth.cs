namespace Supprocom.MathBlocks;

// The largest width of each window source that has one, one list for CoreCLR and the device: how far its arithmetic is
// exact. Above it every row is invalid. What a width needs in memory is a separate limit, of the card alone.
internal static class MathBlockWindowWidth
{
    // UGG override: UGG7001
    // Why: the next width passes 2^63 - 1.
    // Spearman correlation: the sum of the squared centred doubled ranks is width (width^2 - 1) / 3, the largest width at
    // which it fits a signed 64-bit whole number.
    internal const int SpearmanCorrelation = 3_024_616;

    // UGG override: UGG7001
    // Why: the next width has 2^31 pairs.
    // Theil-Sen slope: the slopes of a window are counted in an int, one for each pair at the eight distances of
    // MathBlockTheilSen, the sum of width - distance, with distance about width * n / 1024 for n = 125, 207, 295, 373, 449,
    // 536, 627 and 731. This is the largest width at which the sum fits.
    internal const int TheilSenSlope = 453_500_362;

    // The largest width of the window source with this number of MathBlockWindowSource; int.MaxValue where the arithmetic
    // gives no limit.
    public static int Largest(int source)
    {
        switch (source)
        {
            case MathBlockWindowSource.SpearmanCorrelation:
                return SpearmanCorrelation;
            case MathBlockWindowSource.TheilSenSlope:
                return TheilSenSlope;
            default:
                return int.MaxValue;
        }
    }
}
