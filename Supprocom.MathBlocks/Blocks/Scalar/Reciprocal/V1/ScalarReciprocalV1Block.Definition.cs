namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarReciprocalV1 = new(
        "scalar.reciprocal@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 11,
        () => MathBlockOperationFactory.ScalarUnary("scalar.reciprocal", MathBlockScalar.Reciprocal, 4f, 0.25f, MathBlockTypeRules.ReciprocalScalar));
}
