namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature OrderIsotonicRegressionV1 = new(
        "order.isotonic-regression@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 10,
        () => CreateVectorUnary("order.isotonic-regression", MathBlockValue.Vector([3f, 1f, 2f]), [2f, 2f, 2f], SameVector));
}
