namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexNegateV1 = new(
        "complex.negate@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 9,
        () => CreateUnary("complex.negate", MathBlockComplex.Negate, new(2f, -3f), new(-2f, 3f), SameComplexUnary));
}
