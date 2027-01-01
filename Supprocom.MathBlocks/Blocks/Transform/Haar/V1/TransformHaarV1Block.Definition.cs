namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature TransformHaarV1 = new(
        "transform.haar@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 11,
        () => CreateHaar());
    // The Haar transform pairs entries level by level, so the length must be a power of two.
    private static MathBlockOperation CreateHaar() => MathBlockOperationFactory.Create("transform.haar", 1, SameUnitVector,
        inputs => MathBlockSpanKernels.EvaluateValue("transform.haar@1", SameUnitVector, inputs, MathBlockDomainOptions.Default),
        [MathBlockValue.Vector([1f, 1f, 1f, 1f])], MathBlockValue.Vector([2f, 0f, 0f, 0f]), 3e-5f, 16);
}
