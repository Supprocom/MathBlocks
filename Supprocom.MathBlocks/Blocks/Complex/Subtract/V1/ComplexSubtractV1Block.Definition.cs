namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexSubtractV1 = new(
        "complex.subtract@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 13,
        () => CreateBinary("complex.subtract", MathBlockComplex.Subtract, new(4f, 3f), new(1f, 2f), new(3f, 1f), SameComplex));
}
