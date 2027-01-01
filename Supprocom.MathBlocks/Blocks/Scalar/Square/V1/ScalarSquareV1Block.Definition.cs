namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarSquareV1 = new(
        "scalar.square@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 12,
        () => MathBlockOperationFactory.ScalarUnary("scalar.square", MathBlockScalar.Square, 4f, 16f, MathBlockTypeRules.SquareScalar));
}
