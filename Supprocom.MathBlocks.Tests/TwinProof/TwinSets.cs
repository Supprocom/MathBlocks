namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>Builds the input sets of the twin proof at a given size: the eight base classes, Mixed, and the real market columns when they exist.</summary>
internal static class TwinSets
{
    private static readonly TwinClass[] Kinds =
    [
        TwinClass.Typical, TwinClass.Counts, TwinClass.Extreme, TwinClass.NearOverflow, TwinClass.Subnormal, TwinClass.SubnormalResult, TwinClass.Invalid, TwinClass.DomainEdge, TwinClass.Mixed
    ];

    /// <summary>
    /// Builds the operand pairs of the binary twins; the unary twins read the first operand. With <paramref name="nonFinite"/> the Invalid class and Mixed hold NaN and both
    /// infinities, which only the row reference and the device can take; without it they hold typical values, so every vector is one a value can hold.
    /// </summary>
    internal static TwinSet[] ForRows(int count, bool includeReal, bool nonFinite)
    {
        var sets = new List<TwinSet>();
        for (var index = 0; index < Kinds.Length; index++)
        {
            var kind = Kinds[index];
            sets.Add(new TwinSet(kind.ToString(), TwinData.Series(kind, count, 100 + index, 0, nonFinite), TwinData.Series(kind, count, 200 + index, 1, nonFinite), [], []));
        }

        if (includeReal && TwinRealData.Get() is { } real)
            sets.Add(new TwinSet("Real", Tile(real.Close, count, 0), Returns(real.Close, count), [], []));
        return [.. sets];
    }

    /// <summary>Repeats a source column to <paramref name="count"/> rows, starting <paramref name="shift"/> rows into it.</summary>
    internal static double[] Tile(double[] source, int count, int shift)
    {
        var tiled = new double[count];
        for (var row = 0; row < count; row++)
            tiled[row] = source[(row + shift) % source.Length];
        return tiled;
    }

    // The simple return of each close over the previous one, repeated to the row count; the first row has none and reads zero.
    private static double[] Returns(double[] close, int count)
    {
        var tiled = Tile(close, count, 0);
        var returns = new double[count];
        for (var row = 1; row < count; row++)
            returns[row] = tiled[row - 1] != 0d ? tiled[row] / tiled[row - 1] - 1d : 0d;
        return returns;
    }
}
