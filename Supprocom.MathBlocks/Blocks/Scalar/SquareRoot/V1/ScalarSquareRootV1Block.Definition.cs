namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarSquareRootV1 = new(
        "scalar.square-root@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 14,
        () => MathBlockOperationFactory.ScalarUnary("scalar.square-root", MathBlockScalar.SquareRoot, 9f, 3f, MathBlockTypeRules.SquareRootScalar));
}
