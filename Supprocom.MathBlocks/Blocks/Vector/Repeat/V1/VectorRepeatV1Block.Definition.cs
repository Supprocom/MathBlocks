namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorRepeatV1 = new(
        "vector.repeat@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Vector, 37,
        () => CreateRepeat());
    private static MathBlockOperation CreateRepeat() => MathBlockOperationFactory.CreateDomain("vector.repeat", 2, RepeatType, (inputs, domain) =>
        MathBlockSpanKernels.EvaluateValue("vector.repeat@1", RepeatType, inputs, domain.Options),
    [MathBlockValue.Scalar(2f), MathBlockValue.Scalar(3f)], MathBlockValue.Vector([2f, 2f, 2f]), performanceIterations: 32);
}
