namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarAddV1 = new(
        "scalar.add@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 0,
        () => MathBlockOperationFactory.ScalarBinary("scalar.add", MathBlockScalar.Add, 2f, 3f, 5f, MathBlockTypeRules.SameBinaryScalar));
}
