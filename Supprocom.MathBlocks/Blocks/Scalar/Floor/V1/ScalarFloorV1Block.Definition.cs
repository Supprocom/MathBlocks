namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarFloorV1 = new(
        "scalar.floor@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 34,
        () => MathBlockOperationFactory.ScalarUnary("scalar.floor", MathBlockScalar.Floor, 2.75f, 2f));
}
