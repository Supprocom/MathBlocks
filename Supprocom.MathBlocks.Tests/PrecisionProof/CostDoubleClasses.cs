namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// The input classes that exist for Double only: subnormals of binary64, magnitudes beyond the range of float (in both directions), and halfway cases (k + 0.5, and the neighbourhoods of 2^52 and 2^53,
/// where a sum or a rounding falls exactly between two doubles). MixedDouble takes row r from one of the four classes below at index r modulo four, so every warp holds all of them.
/// </summary>
internal static class CostDoubleClasses
{
    /// <summary>The names of the Double-only classes, in the order MixedDouble cycles through them.</summary>
    internal static readonly string[] Names = ["Subnormal64", "BeyondFloat", "Halfway", "Typical64"];

    /// <summary>The name of the class that mixes the others.</summary>
    internal const string Mixed = "MixedDouble";

    /// <summary>Generates <paramref name="count"/> values of a Double-only class for one operand, from a seed, so every run sees the same inputs.</summary>
    internal static double[] Series(string className, int count, int seed, int operand)
    {
        var random = new Random(seed + (operand * 7919));
        var values = new double[count];
        for (var row = 0; row < count; row++)
        {
            var source = string.Equals(className, Mixed, StringComparison.Ordinal) ? Names[row % Names.Length] : className;
            values[row] = Make(source, random);
        }

        return values;
    }

    private static double Make(string className, Random random) => className switch
    {
        "Subnormal64" => Subnormal(random),
        "BeyondFloat" => BeyondFloat(random),
        "Halfway" => Halfway(random),
        "Typical64" => Math.Pow(10d, 1d + (4d * random.NextDouble())),
        _ => throw new ArgumentException("Unknown Double class " + className + ".", nameof(className))
    };

    // A positive or negative value whose exponent field is zero.
    private static double Subnormal(Random random)
    {
        var bits = 1L + random.NextInt64((1L << 52) - 1L);
        return BitConverter.Int64BitsToDouble((random.Next(2) == 0 ? 0L : long.MinValue) | bits);
    }

    // A magnitude between 1e39 and 1e300 or between 1e-300 and 1e-46: finite doubles that no float holds.
    private static double BeyondFloat(Random random)
    {
        var exponent = random.Next(2) == 0 ? 39d + (261d * random.NextDouble()) : -300d + (254d * random.NextDouble());
        return (random.Next(2) == 0 ? 1d : -1d) * Math.Pow(10d, exponent);
    }

    // k + 0.5 for a small k, the half-integers just below 2^52 (the ulp there is 0.5), 2^53 + 2k (the ulp is 2), and 1 or 2^-53 (a sum of the two is a tie).
    private static double Halfway(Random random) => random.Next(5) switch
    {
        0 => random.Next(-1000, 1000) + 0.5d,
        1 => 4503599627370496d - (random.Next(0, 16) * 0.5d),
        2 => 9007199254740992d + (2 * random.Next(-8, 8)),
        3 => -(random.Next(1, 1000) + 0.5d),
        _ => random.Next(2) == 0 ? 1d : 1.1102230246251565E-16d
    };
}
