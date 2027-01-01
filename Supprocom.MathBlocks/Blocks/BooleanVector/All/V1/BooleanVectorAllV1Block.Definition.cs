namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature BooleanVectorAllV1 = new(
        "boolean-vector.all@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 50,
        () => BooleanVectorAllV1BlockCpu.Create());
}
