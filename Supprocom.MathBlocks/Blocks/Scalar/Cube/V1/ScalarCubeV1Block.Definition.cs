namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarCubeV1 = new(
        "scalar.cube@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 13,
        () => MathBlockOperationFactory.ScalarUnary("scalar.cube", MathBlockScalar.Cube, 3f, 27f, MathBlockTypeRules.CubeScalar));
}
