namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature MatrixRowSumsV1 = new(
        "matrix.row-sums@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 18,
        () => CreateMatrixReduction("matrix.row-sums", [3f, 7f], rows: true));
}
