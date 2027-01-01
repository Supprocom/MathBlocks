namespace Supprocom.MathBlocks;

// The elementary functions that the fixed-cost probability files take on CoreCLR. The card translation takes
// Shared/MathBlockProbabilityCalls.cs in its place: the card's own functions with the same bits, which a shared file cannot name.
internal static unsafe class MathBlockProbabilityCalls
{
    public static float Exponential(float value) => MathBlockScalar.Exponential(value);

    public static float Logarithm(float value) => MathBlockScalar.NaturalLogarithm(value);

    public static float SquareRoot(float value) => Math.Sqrt(value);

    // ln((numerator + numeratorLow) / (denominator + denominatorLow)) as a pair; both are positive and finite.
    public static float LogarithmPair(float numerator, float numeratorLow, float denominator, float denominatorLow, float* low)
    {
        var high = MathBlockSingleElementary.Logarithm(numerator, numeratorLow, denominator, denominatorLow, out var rest);
        *low = rest;
        return high;
    }
}
