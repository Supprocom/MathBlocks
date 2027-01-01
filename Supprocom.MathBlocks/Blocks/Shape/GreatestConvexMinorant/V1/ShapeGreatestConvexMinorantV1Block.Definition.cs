namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature ShapeGreatestConvexMinorantV1 = new(
        "shape.greatest-convex-minorant@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 13,
        () => CreateVectorUnary("shape.greatest-convex-minorant", MathBlockValue.Vector([0f, 2f, 2f]), [0f, 1f, 2f], SameVector));
}
