namespace Supprocom.MathBlocks;

/// <summary>The sample sizes that formulas and structures are defined from.</summary>
internal static class MathBlockSampleSizes
{
    // UGG override: UGG7001
    // Why: one value: the sample that is its own answer, or the single item an operation asks for.
    internal const int Single = 1;

    // UGG override: UGG7001
    // Why: two values: the fewest that have an order, a difference, a pair, an edge or a segment.
    internal const int Pair = 2;

    // UGG override: UGG7001
    // Why: three points: the fewest that span a triangle, and the fewest a turn or a chord is judged on.
    internal const int Triangle = 3;

    // UGG override: UGG7001
    // Why: a cubic polynomial has four coefficients.
    internal const int CubicCoefficients = 4;

    // UGG override: UGG7001
    // Why: a point of the plane has two coordinates, so a point set is read from two columns.
    internal const int PlaneCoordinates = 2;
}
