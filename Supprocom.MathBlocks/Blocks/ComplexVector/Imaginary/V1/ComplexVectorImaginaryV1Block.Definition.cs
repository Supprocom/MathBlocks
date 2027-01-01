namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature ComplexVectorImaginaryV1 = new(
        "complex-vector.imaginary@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Complex, 15,
        () => ComplexVectorImaginaryV1BlockCpu.Create());
}
