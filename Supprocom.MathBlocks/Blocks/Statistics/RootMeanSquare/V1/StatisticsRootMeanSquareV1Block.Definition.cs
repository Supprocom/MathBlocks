namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsRootMeanSquareV1 = new(
        "statistics.root-mean-square@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 19,
        () => CreateUnary("statistics.root-mean-square", MathBlockStatistics.RootMeanSquare, Math.Sqrt(7.5f), StandardDeviationType));
}
