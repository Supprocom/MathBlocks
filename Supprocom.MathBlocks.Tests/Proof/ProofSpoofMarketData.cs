using System.Buffers.Binary;
using System.Security.Cryptography;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The spoof market class of the proof matrix: four columns generated deterministically in memory from fixed seeds (SplitMix64, one seed per column and one for the structure),
/// with no file, no folder and no machine path. Only additions, multiplications, divisions, <c>Math.Sqrt</c>, <c>Math.Round</c>, <c>Math.Floor</c>, <c>Math.Min</c> and <c>Math.Max</c>
/// are used, which IEEE 754 fixes bit for bit, so the bytes are the same on every machine; <c>Exp</c> is replaced by ten squarings.
/// <list type="bullet">
/// <item>price: a multiplicative (log) random walk around 40,000 with weak mean reversion, rounded to the tick 0.01, kept inside 10,500 to 95,000; sudden jumps of 5 to 15 percent in either direction; constant stretches of 50 to 500 rows.</item>
/// <item>volume: a lognormal body (median 3, sigma 1) with a Pareto tail (alpha 2, minimum 15, 5 percent of the rows, capped at 1,000,000), rounded to 0.001, with 2 percent exact zeros.</item>
/// <item>count: integers from 0 to 500, a lognormal body (median 40, sigma 0.8) clamped at both ends.</item>
/// <item>ratio: integer millionths from -999 to 999 (normal, sigma 200), so |x| is below 1e-3 and ties are everywhere; held during a constant stretch.</item>
/// </list>
/// <see cref="Raw"/> keeps the gaps (single rows where every column is NaN) and the invalid runs (1 to 200 rows where price, volume and ratio are infinite and count is NaN; the first and the
/// last row of every series start and end one). <see cref="Get"/> is the finite-row view the proof consumers expect: only rows where all four columns are finite.
/// </summary>
internal static class ProofSpoofMarketData
{
    /// <summary>The number of raw rows the accepted view is cut from; about 120,000 rows are accepted.</summary>
    internal const int AcceptedSourceRows = 125_000;

    private const ulong PriceSeed = 0x5350_4F4F_4600_0001UL;
    private const ulong VolumeSeed = 0x5350_4F4F_4600_0002UL;
    private const ulong CountSeed = 0x5350_4F4F_4600_0003UL;
    private const ulong RatioSeed = 0x5350_4F4F_4600_0004UL;
    private const ulong StructureSeed = 0x5350_4F4F_4600_0005UL;

    private const double StartLevel = 40_000.0;
    private const double LowestLevel = 10_500.0;
    private const double HighestLevel = 95_000.0;
    private const double StepSigma = 3e-4;
    private const double Reversion = 5e-4;
    private const double JumpProbability = 0.0005;
    private const double StretchProbability = 0.0006;
    private const double GapProbability = 0.0011;
    private const double InvalidProbability = 0.0013;
    private const int MinimumStretch = 50;
    private const int StretchSpread = 451;
    private const int MaximumStretch = 500;
    private const int MaximumInvalidRun = 200;
    private const double ZeroVolumeShare = 0.02;
    private const double TailShare = 0.05;
    private const int MinimumRawRows = 1_000;

    private static readonly Lazy<Columns> Loaded = new(BuildAccepted);

    /// <summary>Gets the accepted rows: price, volume, count and ratio of every row where all four are finite.</summary>
    internal static Columns Get() => Loaded.Value;

    /// <summary>Generates the raw columns of the given length, with the gaps and the invalid runs, including an invalid run at the first row and at the last row.</summary>
    /// <param name="length">The number of rows, at least 1,000.</param>
    internal static RawColumns Raw(int length)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(length, MinimumRawRows);
        var walk = new Walk(length);
        for (var row = 0; row < length; row++)
            walk.Step(row);
        return new RawColumns(walk.Price, walk.Volume, walk.Count, walk.Ratio);
    }

    /// <summary>Gets the SHA-256 of a column as upper-case hex over its float bits, little-endian, in row order.</summary>
    /// <param name="column">The column.</param>
    internal static string Sha256Of(float[] column)
    {
        ArgumentNullException.ThrowIfNull(column);
        var bytes = new byte[column.Length * sizeof(float)];
        for (var index = 0; index < column.Length; index++)
            BinaryPrimitives.WriteSingleLittleEndian(bytes.AsSpan(index * sizeof(float), sizeof(float)), column[index]);
        return Convert.ToHexString(SHA256.HashData(bytes));
    }

    private static Columns BuildAccepted()
    {
        var raw = Raw(AcceptedSourceRows);
        var price = new List<float>(AcceptedSourceRows);
        var volume = new List<float>(AcceptedSourceRows);
        var count = new List<float>(AcceptedSourceRows);
        var ratio = new List<float>(AcceptedSourceRows);
        for (var row = 0; row < AcceptedSourceRows; row++)
        {
            if (!float.IsFinite(raw.Price[row]) || !float.IsFinite(raw.Volume[row]) || !float.IsFinite(raw.Count[row]) || !float.IsFinite(raw.Ratio[row]))
                continue;
            price.Add(raw.Price[row]);
            volume.Add(raw.Volume[row]);
            count.Add(raw.Count[row]);
            ratio.Add(raw.Ratio[row]);
        }

        return new Columns([.. price], [.. volume], [.. count], [.. ratio]);
    }

    // exp(x) as (1 + x / 1024) raised to 1024 by ten squarings: only multiplications and one division, so the bits do not depend on a math library.
    private static double ExpByDoubling(double x)
    {
        var y = 1.0 + (x / 1024.0);
        for (var step = 0; step < 10; step++)
            y *= y;
        return y;
    }

    private static double Clamp(double value, double low, double high) => Math.Min(high, Math.Max(low, value));

    private enum Mode
    {
        None,
        Stretch,
        Gap,
        Invalid,
    }

    /// <summary>The raw columns, one entry per row; a gap row is NaN in every column, an invalid row is infinite in price, volume and ratio and NaN in count.</summary>
    /// <param name="price">The prices.</param>
    /// <param name="volume">The volumes.</param>
    /// <param name="count">The counts.</param>
    /// <param name="ratio">The ratios.</param>
    internal sealed class RawColumns(float[] price, float[] volume, float[] count, float[] ratio)
    {
        /// <summary>Gets the prices.</summary>
        internal float[] Price { get; } = price;

        /// <summary>Gets the volumes.</summary>
        internal float[] Volume { get; } = volume;

        /// <summary>Gets the counts.</summary>
        internal float[] Count { get; } = count;

        /// <summary>Gets the ratios.</summary>
        internal float[] Ratio { get; } = ratio;
    }

    /// <summary>The accepted spoof columns, one entry per accepted (all-finite) row.</summary>
    /// <param name="close">The prices.</param>
    /// <param name="volume">The volumes.</param>
    /// <param name="trades">The counts.</param>
    /// <param name="ratio">The ratios.</param>
    internal sealed class Columns(float[] close, float[] volume, float[] trades, float[] ratio)
    {
        /// <summary>Gets the prices (the column the consumers call close).</summary>
        internal float[] Close { get; } = close;

        /// <summary>Gets the volumes.</summary>
        internal float[] Volume { get; } = volume;

        /// <summary>Gets the counts (the column the consumers call trades).</summary>
        internal float[] Trades { get; } = trades;

        /// <summary>Gets the ratios.</summary>
        internal float[] Ratio { get; } = ratio;
    }

    private sealed class SplitMix64(ulong seed)
    {
        private ulong state = seed;

        internal ulong Next()
        {
            state += 0x9E37_79B9_7F4A_7C15UL;
            var z = state;
            z = (z ^ (z >> 30)) * 0xBF58_476D_1CE4_E5B9UL;
            z = (z ^ (z >> 27)) * 0x94D0_49BB_1331_11EBUL;
            return z ^ (z >> 31);
        }

        // A multiple of 2^-53 in [0, 1).
        internal double Uniform() => (Next() >> 11) * (1.0 / 9_007_199_254_740_992.0);

        // The sum of twelve uniforms minus six: mean 0, variance 1, within +-6.
        internal double Normal()
        {
            var sum = 0.0;
            for (var term = 0; term < 12; term++)
                sum += Uniform();
            return sum - 6.0;
        }
    }

    // The generator state. Every column draws the same number of values per row whatever the structure does, so the structure never shifts a column's stream.
    private sealed class Walk
    {
        private readonly SplitMix64 priceStream = new(PriceSeed);
        private readonly SplitMix64 volumeStream = new(VolumeSeed);
        private readonly SplitMix64 countStream = new(CountSeed);
        private readonly SplitMix64 ratioStream = new(RatioSeed);
        private readonly SplitMix64 structure = new(StructureSeed);
        private readonly int lastRun;
        private readonly int lastStart;
        private double level = StartLevel;
        private float heldRatio;
        private Mode mode = Mode.Invalid;
        private int remaining;
        private int runs = 1;
        private bool cool;

        internal Walk(int length)
        {
            Price = new float[length];
            Volume = new float[length];
            Count = new float[length];
            Ratio = new float[length];
            remaining = 1 + (int)(structure.Next() % MaximumInvalidRun);
            lastRun = 1 + (int)(structure.Next() % MaximumInvalidRun);
            lastStart = length - lastRun;
        }

        internal float[] Price { get; }

        internal float[] Volume { get; }

        internal float[] Count { get; }

        internal float[] Ratio { get; }

        internal void Step(int row)
        {
            var stepZ = priceStream.Normal();
            var paretoU = volumeStream.Uniform();
            var bodyZ = volumeStream.Normal();
            var tailU = volumeStream.Uniform();
            var zeroU = volumeStream.Uniform();
            var countZ = countStream.Normal();
            var ratioZ = ratioStream.Normal();
            if (mode != Mode.None && remaining == 0)
            {
                mode = Mode.None;
                cool = true;
            }

            var jump = mode == Mode.None && Begin(row);
            if (jump)
            {
                var size = 0.05 + (0.10 * structure.Uniform());
                level *= (structure.Next() & 1UL) == 0UL ? 1.0 + size : 1.0 - size;
            }

            if (mode != Mode.Stretch)
            {
                level *= 1.0 + (StepSigma * stepZ) - (Reversion * ((level / StartLevel) - 1.0));
                level = Clamp(level, LowestLevel, HighestLevel);
                heldRatio = (float)((Clamp(Math.Round(200.0 * ratioZ, MidpointRounding.ToEven), -999.0, 999.0) + 0.0) * 1e-6);
            }

            Emit(row, paretoU, bodyZ, tailU, zeroU, countZ);
            if (mode != Mode.None)
                remaining--;
        }

        // Starts the final invalid run at its row, or draws the structure event of an ordinary row; returns true for a jump. One ordinary row follows every multi-row mode.
        private bool Begin(int row)
        {
            if (row == lastStart)
            {
                mode = Mode.Invalid;
                remaining = lastRun;
                runs++;
                return false;
            }

            if (cool)
            {
                cool = false;
                return false;
            }

            if (row + MaximumStretch + 2 > lastStart)
                return false;
            var draw = structure.Uniform();
            if (draw < JumpProbability)
                return true;
            if (draw < StretchProbability)
                Enter(Mode.Stretch, MinimumStretch + (int)(structure.Next() % StretchSpread));
            else if (draw < GapProbability)
                Enter(Mode.Gap, 1);
            else if (draw < InvalidProbability)
                Enter(Mode.Invalid, 1 + (int)(structure.Next() % MaximumInvalidRun));
            return false;
        }

        private void Enter(Mode next, int length)
        {
            mode = next;
            remaining = length;
            if (next == Mode.Invalid)
                runs++;
        }

        private void Emit(int row, double paretoU, double bodyZ, double tailU, double zeroU, double countZ)
        {
            switch (mode)
            {
                case Mode.Gap:
                    Price[row] = float.NaN;
                    Volume[row] = float.NaN;
                    Count[row] = float.NaN;
                    Ratio[row] = float.NaN;
                    break;
                case Mode.Invalid:
                    Price[row] = (runs & 1) == 1 ? float.PositiveInfinity : float.NegativeInfinity;
                    Volume[row] = float.PositiveInfinity;
                    Count[row] = float.NaN;
                    Ratio[row] = float.NegativeInfinity;
                    break;
                default:
                    Price[row] = (float)(Math.Round(level * 100.0, MidpointRounding.ToEven) / 100.0);
                    Volume[row] = VolumeOf(paretoU, bodyZ, tailU, zeroU);
                    Count[row] = (float)(Clamp(Math.Floor(40.0 * ExpByDoubling(0.8 * countZ)), 0.0, 500.0) + 0.0);
                    Ratio[row] = heldRatio;
                    break;
            }
        }

        private static float VolumeOf(double paretoU, double bodyZ, double tailU, double zeroU)
        {
            if (zeroU < ZeroVolumeShare)
                return 0f;
            var value = tailU < TailShare ? Math.Min(1_000_000.0, 15.0 / Math.Sqrt(Math.Max(paretoU, 1e-12))) : 3.0 * ExpByDoubling(bodyZ);
            return (float)(Math.Round(value * 1000.0, MidpointRounding.ToEven) / 1000.0);
        }
    }
}
