namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature TropicalMinPlusMultiplyV1 = new(
        "tropical.min-plus-multiply@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Transport, 10,
        () => CreateSemiringMultiply("tropical.min-plus-multiply", MathBlockAdvanced.MinPlusMultiply, new MathBlockMatrix(2, 2, [6f, 7f, 8f, 9f])));
}
