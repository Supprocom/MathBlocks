namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarMultiplyV1 = new(
        "scalar.multiply@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 2,
        () => MathBlockOperationFactory.ScalarBinary("scalar.multiply", MathBlockScalar.Multiply, 2f, 3f, 6f, MathBlockTypeRules.ScalarProduct));
}
