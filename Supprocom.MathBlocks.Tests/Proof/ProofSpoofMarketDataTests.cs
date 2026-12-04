using System.Globalization;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>Pins the bytes of the spoof market class and proves it has the properties it claims, so the proof matrix never depends on any file.</summary>
public sealed class ProofSpoofMarketDataTests
{
    private const int Rows = 100_000;
    private const string PendingPrice = "B59E43713468A980FC6D8D002EA02588BF2B317A3853F25ADB1E08E767EE1AB4";
    private const string PendingVolume = "7411239ED021107EA2D7E72967D46523584A6048BE4A7CB3672E6D20BBD6E3F4";
    private const string PendingCount = "7B2DD520A188FE1ACB7EBFFB678A0A11509458CBF53CCFE47A3EDA94147486C9";
    private const string PendingRatio = "BC9CAF191D714253A3A2CBEBB73D199CE03946D0ABAF7D8F6F63B8979383E605";

    /// <summary>The SHA-256 of every raw column at 100,000 rows equals the pinned value.</summary>
    [Fact]
    public void RawColumnsMatchThePinnedHashes()
    {
        var raw = ProofSpoofMarketData.Raw(Rows);
        var failures = new List<string>();
        Pin("price", raw.Price, PendingPrice, failures);
        Pin("volume", raw.Volume, PendingVolume, failures);
        Pin("count", raw.Count, PendingCount, failures);
        Pin("ratio", raw.Ratio, PendingRatio, failures);
        Assert.True(failures.Count == 0, string.Join('\n', failures));
    }

    /// <summary>The raw columns have the levels, shares, jumps, stretches, gaps and invalid runs the class claims.</summary>
    [Fact]
    public void RawColumnsHaveTheClaimedProperties()
    {
        var raw = ProofSpoofMarketData.Raw(Rows);
        var failures = new List<string>();
        CheckLevels(raw, failures);
        CheckVolume(raw, failures);
        CheckStructure(raw, failures);
        Assert.True(failures.Count == 0, string.Join('\n', failures));
    }

    /// <summary>The accepted view holds only finite rows, about 120,000 of them, with equal column lengths.</summary>
    [Fact]
    public void AcceptedColumnsAreFiniteAndOfEqualLength()
    {
        var columns = ProofSpoofMarketData.Get();
        Assert.InRange(columns.Close.Length, 100_000, ProofSpoofMarketData.AcceptedSourceRows);
        Assert.Equal(columns.Close.Length, columns.Volume.Length);
        Assert.Equal(columns.Close.Length, columns.Trades.Length);
        Assert.Equal(columns.Close.Length, columns.Ratio.Length);
        foreach (ref readonly var value in columns.Close.AsSpan())
            Assert.True(float.IsFinite(value));
        foreach (ref readonly var value in columns.Volume.AsSpan())
            Assert.True(float.IsFinite(value));
        foreach (ref readonly var value in columns.Trades.AsSpan())
            Assert.True(float.IsFinite(value));
        foreach (ref readonly var value in columns.Ratio.AsSpan())
            Assert.True(float.IsFinite(value));
    }

    private static void Pin(string name, float[] column, string expected, List<string> failures)
    {
        var actual = ProofSpoofMarketData.Sha256Of(column);
        if (!string.Equals(actual, expected, StringComparison.Ordinal))
            failures.Add($"The spoof column {name} hash is {actual}");
    }

    private static void Expect(bool condition, string message, List<string> failures)
    {
        if (!condition)
            failures.Add(message);
    }

    private static string Number(double value) => string.Create(CultureInfo.InvariantCulture, $"{value}");

    private static void CheckLevels(ProofSpoofMarketData.RawColumns raw, List<string> failures)
    {
        var tied = false;
        var distinctRatios = new HashSet<float>();
        var finiteRatios = 0;
        for (var row = 0; row < Rows; row++)
        {
            var price = raw.Price[row];
            if (float.IsFinite(price))
                Expect(price >= 10_000f && price <= 100_000f, "price outside 1e4 to 1e5 at row " + row.ToString(CultureInfo.InvariantCulture), failures);
            if (float.IsFinite(raw.Count[row]))
            {
                var count = raw.Count[row];
                Expect(count >= 0f && count <= 500f && count == MathF.Floor(count), "count is not an integer from 0 to 500 at row " + row.ToString(CultureInfo.InvariantCulture), failures);
            }

            if (!float.IsFinite(raw.Ratio[row]))
                continue;
            finiteRatios++;
            Expect(MathF.Abs(raw.Ratio[row]) < 1e-3f, "ratio is not below 1e-3 at row " + row.ToString(CultureInfo.InvariantCulture), failures);
            if (!distinctRatios.Add(raw.Ratio[row]))
                tied = true;
        }

        Expect(tied, "the ratio column has no ties", failures);
        Expect(distinctRatios.Count * 10 < finiteRatios, "the ratio column has too many distinct values: " + distinctRatios.Count.ToString(CultureInfo.InvariantCulture), failures);
    }

    private static void CheckVolume(ProofSpoofMarketData.RawColumns raw, List<string> failures)
    {
        var finite = 0;
        var zeros = 0;
        var tail = 0;
        for (var row = 0; row < Rows; row++)
        {
            var volume = raw.Volume[row];
            if (!float.IsFinite(volume))
                continue;
            finite++;
            if (volume == 0f)
                zeros++;
            if (volume >= 15f)
                tail++;
            Expect(volume >= 0f, "volume is negative at row " + row.ToString(CultureInfo.InvariantCulture), failures);
        }

        var zeroShare = (double)zeros / finite;
        var tailShare = (double)tail / finite;
        Expect(zeroShare >= 0.015 && zeroShare <= 0.025, "zero share of volume is " + Number(zeroShare), failures);
        Expect(tailShare >= 0.03 && tailShare <= 0.12, "share of volume rows from 15 up is " + Number(tailShare), failures);
    }

    private static void CheckStructure(ProofSpoofMarketData.RawColumns raw, List<string> failures)
    {
        var price = raw.Price;
        Expect(float.IsInfinity(price[0]), "the first row is not an invalid row", failures);
        Expect(float.IsInfinity(price[Rows - 1]), "the last row is not an invalid row", failures);
        var jumps = 0;
        for (var row = 1; row < Rows; row++)
        {
            if (float.IsFinite(price[row]) && float.IsFinite(price[row - 1]) && MathF.Abs((price[row] / price[row - 1]) - 1f) >= 0.045f)
                jumps++;
        }

        Expect(jumps >= 20 && jumps <= 100, "jump count is " + jumps.ToString(CultureInfo.InvariantCulture), failures);
        var stretches = 0;
        var longest = 0;
        var run = 1;
        for (var row = 1; row <= Rows; row++)
        {
            if (row < Rows && float.IsFinite(price[row]) && price[row] == price[row - 1])
            {
                run++;
                continue;
            }

            if (run >= 50)
                stretches++;
            longest = Math.Max(longest, run);
            run = 1;
        }

        Expect(stretches >= 3 && stretches <= 30, "constant stretch count is " + stretches.ToString(CultureInfo.InvariantCulture), failures);
        Expect(longest <= 501, "longest constant stretch is " + longest.ToString(CultureInfo.InvariantCulture), failures);
        CheckRuns(price, failures);
    }

    private static void CheckRuns(float[] price, List<string> failures)
    {
        var gaps = 0;
        var invalid = 0;
        var gapRun = 0;
        var invalidRun = 0;
        var longestInvalid = 0;
        for (var row = 0; row <= Rows; row++)
        {
            var isGap = row < Rows && float.IsNaN(price[row]);
            var isInvalid = row < Rows && float.IsInfinity(price[row]);
            gapRun = isGap ? gapRun + 1 : 0;
            if (isGap && gapRun == 1)
                gaps++;
            Expect(gapRun <= 1, "a gap is longer than one row at row " + row.ToString(CultureInfo.InvariantCulture), failures);
            if (isInvalid && invalidRun == 0)
                invalid++;
            invalidRun = isInvalid ? invalidRun + 1 : 0;
            longestInvalid = Math.Max(longestInvalid, invalidRun);
        }

        Expect(gaps >= 20 && gaps <= 100, "gap count is " + gaps.ToString(CultureInfo.InvariantCulture), failures);
        Expect(invalid >= 5 && invalid <= 60, "invalid run count is " + invalid.ToString(CultureInfo.InvariantCulture), failures);
        Expect(longestInvalid <= 200, "longest invalid run is " + longestInvalid.ToString(CultureInfo.InvariantCulture), failures);
    }
}
