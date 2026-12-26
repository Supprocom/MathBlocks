namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class VectorRepeatV1Block
    {
        internal const string Identity = "vector.repeat@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateRepeat();
        private static MathBlockOperation CreateRepeat() => MathBlockOperationFactory.CreateDomain("vector.repeat", 2, RepeatType, (inputs, domain) =>
            MathBlockSpanKernels.EvaluateValue("vector.repeat@1", RepeatType, inputs, domain.Options),
        [MathBlockValue.Scalar(2f), MathBlockValue.Scalar(3f)], MathBlockValue.Vector([2f, 2f, 2f]), performanceIterations: 32);
    }
}
