namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature VectorPrependV1 = new(
        "vector.prepend@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.Vector, 33,
        () => VectorPrependV1BlockCpu.Create());
}
