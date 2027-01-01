namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexPowerV1 = new(
        "complex.power@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 11,
        () => CreateBinary("complex.power", MathBlockComplex.Power, new(2f, 0f), new(3f, 0f), new(8f, 0f), DimensionlessComplexBinary));
}
