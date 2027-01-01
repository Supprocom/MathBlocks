namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarPositivePartV1 = new(
        "scalar.positive-part@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 7,
        () => MathBlockOperationFactory.ScalarUnary("scalar.positive-part", MathBlockScalar.PositivePart, -3f, 0f));
}
