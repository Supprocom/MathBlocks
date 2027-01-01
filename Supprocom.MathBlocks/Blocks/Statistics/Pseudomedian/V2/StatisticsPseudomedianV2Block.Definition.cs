namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature StatisticsPseudomedianV2 = new(
        "statistics.pseudomedian@2", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 17,
        () => CreateVectorScalar("statistics.pseudomedian", 2, MathBlockAdvanced.Pseudomedian, MathBlockValue.Vector([1f, 3f]), 2f, SameUnitScalar));
}
