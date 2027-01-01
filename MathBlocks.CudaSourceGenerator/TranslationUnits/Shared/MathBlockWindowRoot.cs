using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks;

// The card's body of MathBlockWindowRoot (Supprocom.MathBlocks/MathBlockWindowAccurate.cs): the correctly rounded root of the
// Scalar unit, through the declaration of the Window unit.
internal static class MathBlockWindowRoot
{
    [CudaDevice]
    public static float Of(float value) => global::WindowModule.mathblocks_square_root(value);
}
