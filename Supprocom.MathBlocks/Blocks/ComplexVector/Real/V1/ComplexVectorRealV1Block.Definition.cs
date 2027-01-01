namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature ComplexVectorRealV1 = new(
        "complex-vector.real@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Complex, 17,
        () => ComplexVectorRealV1BlockCpu.Create());
}
