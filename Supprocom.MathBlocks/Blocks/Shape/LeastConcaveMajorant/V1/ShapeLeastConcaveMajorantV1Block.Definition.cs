namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature ShapeLeastConcaveMajorantV1 = new(
        "shape.least-concave-majorant@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 16,
        () => CreateVectorUnary("shape.least-concave-majorant", MathBlockValue.Vector([0f, 0f, 2f]), [0f, 1f, 2f], SameVector));
}
