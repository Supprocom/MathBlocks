namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature MatrixExponentialV1 = new(
        "matrix.exponential@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 27,
        () => CreateMatrixExponential());
    private static MathBlockOperation CreateMatrixExponential() => MathBlockOperationFactory.CreateDomain("matrix.exponential", 1, types =>
    {
        MathBlockGuard.RequireSquareMatrix(types[0]);
        MathBlockTypeRules.RequireDimensionless(types[0]);
        return types[0];
    }, (inputs, domain) => MathBlockValue.Matrix(MathBlockAdvanced.MatrixExponential(inputs[0].AsMatrix(), domain.Options.MatrixExponentialTaylorTerms)), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [0f, 0f, 0f, MathBlockScalar.NaturalLogarithm(2f)]))], MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 0f, 0f, 2f])), 1e-4f, 2);
}
