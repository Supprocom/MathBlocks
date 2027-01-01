namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationGiniImpurityV1 = new(
        "information.gini-impurity@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 8,
        () => CreateScalarUnary("information.gini-impurity", MathBlockProbability.GiniImpurity, fair, 0.5f));
}
