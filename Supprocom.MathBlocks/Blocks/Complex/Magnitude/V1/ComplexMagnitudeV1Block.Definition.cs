namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexMagnitudeV1 = new(
        "complex.magnitude@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 6,
        () => ComplexMagnitudeV1BlockCpu.Create());
}
