namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class StatisticsPseudomedianV2Block
    {
        internal const string Identity = "statistics.pseudomedian@2";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateVectorScalar("statistics.pseudomedian", 2, MathBlockAdvanced.Pseudomedian, MathBlockValue.Vector([1f, 3f]), 2f, SameUnitScalar);
    }
}
