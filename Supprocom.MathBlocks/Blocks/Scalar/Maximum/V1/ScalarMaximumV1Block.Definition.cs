namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarMaximumV1 = new(
        "scalar.maximum@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 9,
        () => MathBlockOperationFactory.ScalarBinary("scalar.maximum", MathBlockScalar.Maximum, 2f, 3f, 3f, MathBlockTypeRules.SameBinaryScalar));
}
