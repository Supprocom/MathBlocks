namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexExponentialV1 = new(
        "complex.exponential@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 4,
        () => CreateUnary("complex.exponential", MathBlockComplex.Exponential, new Complex(0f, 0f), new Complex(1f, 0f), DimensionlessComplexUnary));
}
