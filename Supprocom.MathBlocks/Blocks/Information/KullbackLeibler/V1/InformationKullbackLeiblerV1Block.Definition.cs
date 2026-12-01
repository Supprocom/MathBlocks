namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static class InformationKullbackLeiblerV1Block
    {
        internal const string Identity = "information.kullback-leibler@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateDistributionBinary("information.kullback-leibler", MathBlockProbability.KullbackLeiblerDivergence, certain, fair, MathBlockScalar.NaturalLogarithm(2f), requireReferenceSupport: true);
    }
}
