using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks;

// The card's body of Supprocom.MathBlocks/Core/Probability/MathBlockProbabilityCalls.cs: the functions of the Scalar unit,
// through the declarations of the Probability unit.
internal static unsafe class MathBlockProbabilityCalls
{
    // Without the CudaDevice attribute, so the translator names them after their class: the card has one module for all units.
    public static float Exponential(float value) => global::ProbabilityModule.mathblocks_exponential(value);

    public static float Logarithm(float value) => global::ProbabilityModule.mathblocks_natural_logarithm(value);

    public static float SquareRoot(float value) => global::ProbabilityModule.mathblocks_square_root(value);

    public static float LogarithmPair(float numerator, float numeratorLow, float denominator, float denominatorLow, float* low) =>
        global::ProbabilityModule.mathblocks_logarithm_pair(numerator, numeratorLow, denominator, denominatorLow, low);
}
