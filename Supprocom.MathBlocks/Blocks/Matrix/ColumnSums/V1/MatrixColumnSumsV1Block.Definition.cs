namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature MatrixColumnSumsV1 = new(
        "matrix.column-sums@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 2,
        () => CreateMatrixReduction("matrix.column-sums", [4f, 6f], rows: false));
}
