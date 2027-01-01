namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarSubtractV1 = new(
        "scalar.subtract@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 1,
        () => MathBlockOperationFactory.ScalarBinary("scalar.subtract", MathBlockScalar.Subtract, 7f, 2f, 5f, MathBlockTypeRules.SameBinaryScalar));
}
