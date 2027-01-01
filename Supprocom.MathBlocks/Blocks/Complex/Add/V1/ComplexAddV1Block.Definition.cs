namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexAddV1 = new(
        "complex.add@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 0,
        () => CreateBinary("complex.add", MathBlockComplex.Add, new(1f, 2f), new(3f, -1f), new(4f, 1f), SameComplex));
}
