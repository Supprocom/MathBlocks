namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>Generates the value classes of the proof matrix from a seed, so every run sees the same inputs.</summary>
internal static class TwinData
{
    /// <summary>The eight base classes, in the order that the Mixed class cycles through them.</summary>
    internal static readonly TwinClass[] BaseClasses =
    [
        TwinClass.Typical, TwinClass.Counts, TwinClass.Extreme, TwinClass.NearOverflow, TwinClass.Subnormal, TwinClass.SubnormalResult, TwinClass.Invalid, TwinClass.DomainEdge
    ];

    /// <summary>The index of the Invalid class in <see cref="BaseClasses"/>.</summary>
    internal const int InvalidIndex = 6;

    // Signed zeros, divisors and radicands on the domain edges, a negative radicand, and the largest and smallest finite magnitudes.
    private static readonly double[] Edges =
    [
        0d, -0d, 1d, -1d, 4d, -4d, 2.5d, -2.5d, 1e-300d, -1e-300d, double.MaxValue, -double.MaxValue, double.Epsilon
    ];

    /// <summary>
    /// Generates <paramref name="count"/> values of a class for one operand. With <paramref name="nonFinite"/> the Invalid class holds NaN and both infinities;
    /// without it (a vector never holds them) the Invalid class holds typical values and the caller marks rows unavailable instead.
    /// </summary>
    internal static double[] Series(TwinClass kind, int count, int seed, int operand, bool nonFinite)
    {
        var random = new Random(seed);
        var values = new double[count];
        for (var row = 0; row < count; row++)
        {
            var source = kind == TwinClass.Mixed ? BaseClasses[row % BaseClasses.Length] : kind;
            values[row] = Make(source, row, operand, random, nonFinite);
        }

        return values;
    }

    private static double Make(TwinClass kind, int row, int operand, Random random, bool nonFinite) =>
        kind switch
        {
            TwinClass.Typical => Market(row, operand, random),
            TwinClass.Counts => Math.Floor(random.NextDouble() * 1_000_001d),
            TwinClass.Extreme => Extreme(random),
            TwinClass.NearOverflow => NearOverflow(row, operand, random),
            TwinClass.Subnormal => Subnormal(random),
            TwinClass.SubnormalResult => SubnormalResult(row, operand, random),
            TwinClass.Invalid => nonFinite ? NonFinite(row, operand, random) : Market(row, operand, random),
            TwinClass.DomainEdge => Edges[(operand == 0 ? row : row / Edges.Length) % Edges.Length],
            _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "The class has no per-row generator.")
        };

    // A market value: a price between 1e2 and 1e5 or a return of at most 1e-3 in either direction, so a row pairs a price with a price or with a return.
    private static double Market(int row, int operand, Random random)
    {
        var phase = operand == 0 ? row : row >> 1;
        return (phase & 1) == 0 ? Math.Pow(10d, 2d + 3d * random.NextDouble()) : (random.NextDouble() * 2d - 1d) * 1e-3d;
    }

    // Inputs whose result is subnormal: operand 0 is 1e-155 to 1e-160 (its square, and its product with an even row's operand 1, are subnormal); operand 1 is of the
    // same size in even rows and 1e155 to 1e160 in odd rows (the quotient is subnormal), each with a random sign.
    private static double SubnormalResult(int row, int operand, Random random)
    {
        var sign = random.Next(2) == 0 ? 1d : -1d;
        var exponent = 155d + 5d * random.NextDouble();
        return operand == 1 && (row & 1) == 1 ? sign * Math.Pow(10d, exponent) : sign * Math.Pow(10d, -exponent);
    }

    // A magnitude between 1e250 and 1e300 or between 1e-300 and 1e-250, with a random sign.
    private static double Extreme(Random random)
    {
        var exponent = 250d + 50d * random.NextDouble();
        var sign = random.Next(2) == 0 ? 1d : -1d;
        return sign * Math.Pow(10d, random.Next(2) == 0 ? exponent : -exponent);
    }

    // Operand 0 is always large. Operand 1 is large with the same sign (a sum and a product overflow), large with the opposite sign (a difference overflows),
    // or, in every fourth row, a small divisor (a quotient overflows).
    private static double NearOverflow(int row, int operand, Random random)
    {
        var big = (0.9d + 0.8d * random.NextDouble()) * 1e308d;
        var sign = (row & 1) == 0 ? 1d : -1d;
        if (operand == 0)
            return sign * big;
        if ((row & 3) == 3)
            return sign * (1e-5d + 1e-3d * random.NextDouble());
        return (((row >> 1) & 1) == 0 ? sign : -sign) * big;
    }

    // A positive or negative value whose exponent field is zero.
    private static double Subnormal(Random random)
    {
        var bits = 1L + random.NextInt64((1L << 52) - 1L);
        var sign = random.Next(2) == 0 ? 0L : long.MinValue;
        return BitConverter.Int64BitsToDouble(sign | bits);
    }

    // Three of every four rows carry NaN or an infinity in this operand; the phase differs between the operands, so some rows carry it in both.
    private static double NonFinite(int row, int operand, Random random) =>
        (operand == 0 ? row % 4 : row / 4 % 4) switch
        {
            0 => double.NaN,
            1 => double.PositiveInfinity,
            2 => double.NegativeInfinity,
            _ => Market(row, operand, random)
        };
}
