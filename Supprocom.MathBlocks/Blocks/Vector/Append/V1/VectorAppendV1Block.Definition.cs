namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature VectorAppendV1 = new(
        "vector.append@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 3,
        () => VectorAppendV1BlockCpu.Create());
}
