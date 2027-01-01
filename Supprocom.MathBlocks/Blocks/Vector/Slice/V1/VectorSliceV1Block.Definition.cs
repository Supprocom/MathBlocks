namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorSliceV1 = new(
        "vector.slice@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 42,
        () => CreateSlice());
    private static MathBlockOperation CreateSlice() => MathBlockOperationFactory.CreateKernel("vector.slice", 3, VectorTwoScalarVectorType,
        [sampleVector, MathBlockValue.Scalar(1f), MathBlockValue.Scalar(2f)], MathBlockValue.Vector([2f, 3f]), performanceIterations: 64);
}
