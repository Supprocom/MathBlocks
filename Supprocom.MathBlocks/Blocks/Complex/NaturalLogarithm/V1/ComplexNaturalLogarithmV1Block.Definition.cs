namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexNaturalLogarithmV1 = new(
        "complex.natural-logarithm@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 8,
        () => CreateUnary("complex.natural-logarithm", MathBlockComplex.NaturalLogarithm, new Complex(1f, 0f), new Complex(0f, 0f), DimensionlessComplexUnary));
}
