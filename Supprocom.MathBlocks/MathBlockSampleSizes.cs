namespace Supprocom.MathBlocks;

/// <summary>The sample sizes that formulas and structures are defined from.</summary>
internal static class MathBlockSampleSizes
{
    internal const int Single = sizeof(byte);

    internal const int Pair = Single + Single;

    internal const int Triangle = Pair + Single;

    internal const int CubicCoefficients = Triangle + Single;

    internal const int PlaneCoordinates = Pair;
}
