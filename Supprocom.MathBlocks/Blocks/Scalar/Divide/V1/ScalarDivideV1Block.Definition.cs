namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarDivideV1 = new(
        "scalar.divide@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 3,
        () => MathBlockOperationFactory.ScalarBinary("scalar.divide", MathBlockScalar.Divide, 8f, 2f, 4f, MathBlockTypeRules.ScalarQuotient));
}
