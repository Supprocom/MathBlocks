global using CudaReadOnlyAttribute = Supprocom.CSharp2CUDA.CudaReadOnlyAttribute;
using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks;

// The card's body of Supprocom.MathBlocks/Core/Statistics/MathBlockSquareRoot.cs: the correctly rounded root of the Scalar unit,
// through the declaration of the Statistics unit.
internal static class MathBlockSquareRoot
{
    [CudaDevice]
    public static float Of(float value) => global::StatisticsModule.mathblocks_square_root(value);
}
