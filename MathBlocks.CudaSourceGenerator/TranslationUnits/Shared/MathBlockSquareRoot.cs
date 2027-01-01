global using CudaReadOnlyAttribute = Supprocom.CSharp2CUDA.CudaReadOnlyAttribute;

namespace Supprocom.MathBlocks;

// The card's body of Supprocom.MathBlocks/Core/Statistics/MathBlockSquareRoot.cs: the correctly rounded root of the Scalar unit,
// through the declaration of the Statistics unit.
internal static class MathBlockSquareRoot
{
    // Without the CudaDevice attribute, so the translator names it after its class: the card has one module for all units.
    public static float Of(float value) => global::StatisticsModule.mathblocks_square_root(value);
}
