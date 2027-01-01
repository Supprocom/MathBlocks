namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarModuloV1 = new(
        "scalar.modulo@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 38,
        () => MathBlockOperationFactory.ScalarBinary("scalar.modulo", MathBlockScalar.Modulo, 7f, 3f, 1f, MathBlockTypeRules.SameBinaryScalar));
}
