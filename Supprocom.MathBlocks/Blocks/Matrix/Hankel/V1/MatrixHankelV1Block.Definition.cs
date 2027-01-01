namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature MatrixHankelV1 = new(
        "matrix.hankel@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.Matrix, 11,
        () => CreateStructuredMatrix("matrix.hankel", MathBlockAdvanced.Hankel, MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([2f, 3f, 4f]), new MathBlockMatrix(2, 3, [1f, 2f, 3f, 2f, 3f, 4f])));
}
