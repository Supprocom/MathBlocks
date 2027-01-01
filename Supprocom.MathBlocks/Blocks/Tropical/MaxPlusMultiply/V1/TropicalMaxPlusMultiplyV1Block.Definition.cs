namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature TropicalMaxPlusMultiplyV1 = new(
        "tropical.max-plus-multiply@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Transport, 9,
        () => CreateSemiringMultiply("tropical.max-plus-multiply", MathBlockAdvanced.MaxPlusMultiply, new MathBlockMatrix(2, 2, [9f, 10f, 11f, 12f])));
}
