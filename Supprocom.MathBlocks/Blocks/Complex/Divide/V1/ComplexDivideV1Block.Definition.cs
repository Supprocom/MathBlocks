namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexDivideV1 = new(
        "complex.divide@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 3,
        () => CreateBinary("complex.divide", MathBlockComplex.Divide, new(2f, 2f), new(1f, 1f), new(2f, 0f), ComplexQuotient));
}
