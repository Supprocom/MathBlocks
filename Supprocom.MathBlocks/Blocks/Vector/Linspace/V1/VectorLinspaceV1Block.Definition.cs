namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class VectorLinspaceV1Block
    {
        internal const string Identity = "vector.linspace@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateLinspace();
        private static MathBlockOperation CreateLinspace() => MathBlockOperationFactory.CreateDomain("vector.linspace", 3, LinspaceType, (inputs, domain) =>
            MathBlockSpanKernels.EvaluateValue("vector.linspace@1", LinspaceType, inputs, domain.Options),
        [MathBlockValue.Scalar(0f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(3f)], MathBlockValue.Vector([0f, 0.5f, 1f]), performanceIterations: 32);
    }
}
