namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexConjugateV1 = new(
        "complex.conjugate@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 1,
        () => CreateUnary("complex.conjugate", MathBlockComplex.Conjugate, new(2f, -3f), new(2f, 3f), SameComplexUnary));
}
