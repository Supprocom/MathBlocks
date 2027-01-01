namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarMinimumV1 = new(
        "scalar.minimum@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 8,
        () => MathBlockOperationFactory.ScalarBinary("scalar.minimum", MathBlockScalar.Minimum, 2f, 3f, 2f, MathBlockTypeRules.SameBinaryScalar));
}
