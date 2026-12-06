using Supprocom.MathBlocks.Tests.Proof;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The spoof columns of the timing tests: the lagged price ratios and the raw prices, all Single, built from the seeded spoof market prices (ProofSpoofMarketData), the PR-like class. No machine data (owner rule, 4 Dec 2026).
/// </summary>
internal static class MathBlockSpoofFrameColumns
{
    // Representative, not PatternResearcher's exact list: 1..12, then 16, 24, 32, 48, 64, 96, 128, 192, 288, 384, 480, 576 and 690, where the values between 16 and 690 were not given.
    private static readonly int[] Lags = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 16, 24, 32, 48, 64, 96, 128, 192, 288, 384, 480, 576, 690];

    // The ratios price[t] / price[t - L] for each lag (divided in float on the CPU), and the raw prices; the one spoof price column stands in for both former columns.
    internal static (float[] Ratios, float[] Prices) Get()
    {
        var price = ProofSpoofMarketData.Get().Close;
        var ratios = new List<float>();
        foreach (var lag in Lags)
            for (var row = lag; row < price.Length; row++)
                ratios.Add(price[row] / price[row - lag]);
        return ([.. ratios], [.. price]);
    }
}
