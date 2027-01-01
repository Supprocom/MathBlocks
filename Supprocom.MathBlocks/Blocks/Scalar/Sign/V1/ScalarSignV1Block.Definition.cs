namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarSignV1 = new(
        "scalar.sign@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 6,
        () => MathBlockOperationFactory.ScalarUnary("scalar.sign", MathBlockScalar.Sign, -3f, -1f, MathBlockTypeRules.DimensionlessScalarFromScalar));
}
