namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature BooleanVectorAnyV1 = new(
        "boolean-vector.any@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 52,
        () => BooleanVectorAnyV1BlockCpu.Create());
}
