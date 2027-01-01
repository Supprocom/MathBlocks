namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorLinspaceV1 = new(
        "vector.linspace@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Vector, 21,
        () => CreateLinspace());
    private static MathBlockOperation CreateLinspace() => MathBlockOperationFactory.CreateKernel("vector.linspace", 3, LinspaceType,
    [MathBlockValue.Scalar(0f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(3f)], MathBlockValue.Vector([0f, 0.5f, 1f]), performanceIterations: 32);
}
