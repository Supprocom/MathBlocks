namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature MatrixToeplitzV1 = new(
        "matrix.toeplitz@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Matrix, 23,
        () => CreateStructuredMatrix("matrix.toeplitz", MathBlockAdvanced.Toeplitz, MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([1f, 3f, 4f]), new MathBlockMatrix(2, 3, [1f, 3f, 4f, 2f, 1f, 3f])));
}
