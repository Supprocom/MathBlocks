namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature MatrixPerronValueV1 = new(
        "matrix.perron-value@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 35,
        () => CreatePerronValue());
    private static MathBlockOperation CreatePerronValue() => MathBlockOperationFactory.CreateDomain("matrix.perron-value", 2, PerronValueType, (inputs, domain) => MathBlockGuard.IsSquare(inputs[0].AsMatrix()) && IsNonnegative(inputs[0].AsMatrix()) && TryInteger(inputs[1].AsScalar(), out var iterations) && iterations is > 0 && iterations <= domain.Options.MaximumIterationCount ? MathBlockValue.Scalar(MathBlockAdvanced.PerronValue(inputs[0].AsMatrix(), iterations), inputs[0].Type.Unit) : MathBlockValue.Invalid(MathBlockType.Scalar(inputs[0].Type.Unit), "The inputs are outside the operation domain."), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 1f, 1f, 1f])), MathBlockValue.Scalar(32f)], MathBlockValue.Scalar(2f), performanceIterations: 2);
}
