namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static class InformationCrossEntropyV1Block
    {
        internal const string Identity = "information.cross-entropy@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateDistributionBinary("information.cross-entropy", MathBlockProbability.CrossEntropy, fair, fair, MathBlockScalar.NaturalLogarithm(2f), requireReferenceSupport: true);
    }
}
