namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature BooleanVectorTrueCountV1 = new(
        "boolean-vector.true-count@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 55,
        () => BooleanVectorTrueCountV1BlockCpu.Create());
}
