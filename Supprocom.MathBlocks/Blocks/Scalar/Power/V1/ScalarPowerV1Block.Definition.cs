namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarPowerV1 = new(
        "scalar.power@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 16,
        () => MathBlockOperationFactory.ScalarBinary("scalar.power", MathBlockScalar.Power, 2f, 3f, 8f, MathBlockTypeRules.DimensionlessBinaryScalar));
}
