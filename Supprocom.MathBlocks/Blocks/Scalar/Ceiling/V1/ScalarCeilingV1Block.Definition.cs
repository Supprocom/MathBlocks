namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarCeilingV1 = new(
        "scalar.ceiling@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 35,
        () => MathBlockOperationFactory.ScalarUnary("scalar.ceiling", MathBlockScalar.Ceiling, 2.25f, 3f));
}
