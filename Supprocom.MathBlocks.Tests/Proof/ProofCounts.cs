using System.Globalization;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>Builds the contiguity counts classes: all contiguous, a gap every few rows, series starts every few rows, and random gaps.</summary>
internal static class ProofCounts
{
    /// <summary>The number of counts classes of the timing tests: contiguous, gaps and series starts.</summary>
    internal const int TimingKinds = 3;

    /// <summary>The number of counts classes of the safety tests, which add random gaps.</summary>
    internal const int SafetyKinds = 4;

    private const float RandomGapShare = 0.05f;

    /// <summary>The shapes of the counts that the random series draw.</summary>
    internal enum Shape
    {
        /// <summary>t, one contiguous series.</summary>
        Contiguous,

        /// <summary>Contiguity counts with random restarts.</summary>
        Restarts,

        /// <summary>Contiguity counts with random restarts and a first count above zero.</summary>
        RestartsAboveZero,

        /// <summary>Arbitrary counts below 12.</summary>
        Small,

        /// <summary>Arbitrary counts below 50 with many zeros.</summary>
        Sparse,

        /// <summary>Counts that drop to a random smaller value, still growing by at most 1.</summary>
        Drops,

        /// <summary>Contiguity counts with one jump upwards, which breaks the growth rule.</summary>
        Jump
    }

    /// <summary>Draws counts of the shape from the generator.</summary>
    internal static float[] Draw(Random random, int length, Shape shape)
    {
        var counts = new float[length];
        for (var row = 0; row < length; row++)
        {
            var previous = row == 0 ? 0f : counts[row - 1];
            counts[row] = shape switch
            {
                Shape.Contiguous => row,
                Shape.Restarts => row == 0 || random.NextSingle() < 0.1f ? 0f : previous + 1f,
                Shape.RestartsAboveZero => row == 0 ? random.Next(1, 5) : (random.NextSingle() < 0.1f ? 0f : previous + 1f),
                Shape.Small => random.Next(0, 12),
                Shape.Sparse => random.NextSingle() < 0.2f ? 0f : MathF.Floor(random.NextSingle() * 50f),
                Shape.Drops => row == 0 ? random.Next(0, 4) : Math.Max(0f, random.NextSingle() < 0.15f ? random.Next(0, (int)previous + 2) : previous + 1f),
                _ => row == 0 ? 0f : (row == length / 2 && length > 4 ? previous + 3f : previous + 1f)
            };
        }

        return counts;
    }

    /// <summary>Gets the name of a counts class for the report.</summary>
    internal static string Name(int kind, int gapPeriod, int seriesPeriod) =>
        kind switch
        {
            0 => "contiguous",
            1 => string.Create(CultureInfo.InvariantCulture, $"gap-every-{gapPeriod}"),
            2 => string.Create(CultureInfo.InvariantCulture, $"series-start-every-{seriesPeriod}"),
            _ => "random-gaps"
        };

    /// <summary>
    /// Builds counts[t], the number of contiguous steps before row t: t when contiguous, t modulo the gap period, t modulo the series period, or a count that restarts at
    /// zero in about 5 percent of the rows. Row 0 always has the count 0.
    /// </summary>
    internal static float[] Build(int kind, int count, int gapPeriod, int seriesPeriod)
    {
        var counts = new float[count];
        var random = new Random(7);
        for (var row = 0; row < count; row++)
        {
            counts[row] = kind switch
            {
                0 => row,
                1 => row % gapPeriod,
                2 => row % seriesPeriod,
                _ => row == 0 || random.NextSingle() < RandomGapShare ? 0f : counts[row - 1] + 1f
            };
        }

        return counts;
    }
}
