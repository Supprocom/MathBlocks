namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexSquareRootV1 = new(
        "complex.square-root@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 12,
        () => CreateUnary("complex.square-root", MathBlockComplex.SquareRoot, new(4f, 0f), new(2f, 0f), ComplexSquareRoot));
}
