using System.Globalization;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The real PatternResearcher columns of the timing tests: the lagged close and mark ratios and the raw prices, all Single, read from the one frame file and only from rows dated before 2024-12-20.
/// </summary>
internal static class MathBlockRealFrameColumns
{
    internal const string Path = "/home/claude/data/patternresearcher/cushion60-frames-2021-2024/close-mark-low.csv";

    // Representative, not PatternResearcher's exact list: 1..12, then 16, 24, 32, 48, 64, 96, 128, 192, 288, 384, 480, 576 and 690, where the values between 16 and 690 were not given.
    private static readonly int[] Lags = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 16, 24, 32, 48, 64, 96, 128, 192, 288, 384, 480, 576, 690];

    // The ratios ClosePrice[t] / ClosePrice[t - L] and MarkBtcLow[t] / MarkBtcLow[t - L] for each lag (divided in float on the CPU), and the raw prices of both columns; null when the file does not exist.
    // A row dated 2025 or later (or whose date does not start with a four-digit year) throws.
    internal static (float[] Ratios, float[] Prices)? Load()
    {
        if (!File.Exists(Path))
            return null;
        var close = new List<float>();
        var mark = new List<float>();
        foreach (var line in File.ReadLines(Path).Skip(1))
        {
            var fields = line.Split(',');
            if (fields.Length < 3)
                continue;
            if (fields[0].Length < 4 || !int.TryParse(fields[0].AsSpan(0, 4), NumberStyles.None, CultureInfo.InvariantCulture, out var year) || year >= 2025)
                throw new InvalidDataException("A row of the real frame file is dated 2025 or later, or its date has no leading four-digit year: " + fields[0]);
            close.Add(float.Parse(fields[1], CultureInfo.InvariantCulture));
            mark.Add(float.Parse(fields[2], CultureInfo.InvariantCulture));
        }

        var ratios = new List<float>();
        foreach (var series in new[] { close, mark })
            foreach (var lag in Lags)
                for (var row = lag; row < series.Count; row++)
                    ratios.Add(series[row] / series[row - lag]);
        return ([.. ratios], [.. close, .. mark]);
    }
}
