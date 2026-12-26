namespace Supprocom.MathBlocks.Cuda;

internal static class StatisticsPseudomedianV2BlockCuda
{
    internal const string Identity = "statistics.pseudomedian@2";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.Statistics, 17);
}
