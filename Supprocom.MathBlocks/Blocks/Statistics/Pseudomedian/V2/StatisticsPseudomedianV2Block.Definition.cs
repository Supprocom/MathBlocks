namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    // UGG override: UGG7001
    // Why: the version is a part of the operation's identity.
    internal static readonly MathBlockFeature StatisticsPseudomedianV2 = new(
        "statistics.pseudomedian@2", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 17,
        () => CreateVectorScalar("statistics.pseudomedian", 2, MathBlockAdvanced.Pseudomedian, MathBlockValue.Vector([1f, 3f]), 2f, SameUnitScalar));
}
