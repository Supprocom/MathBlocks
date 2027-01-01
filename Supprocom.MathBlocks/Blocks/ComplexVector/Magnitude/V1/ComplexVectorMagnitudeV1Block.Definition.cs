namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature ComplexVectorMagnitudeV1 = new(
        "complex-vector.magnitude@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Complex, 16,
        () => ComplexVectorMagnitudeV1BlockCpu.Create());
}
