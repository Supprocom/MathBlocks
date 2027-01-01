namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexMultiplyV1 = new(
        "complex.multiply@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 7,
        () => CreateBinary("complex.multiply", MathBlockComplex.Multiply, new(1f, 2f), new(3f, 4f), new(-5f, 10f), ComplexProduct));
}
