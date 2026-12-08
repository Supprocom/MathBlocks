namespace Supprocom.MathBlocks.Cuda;

internal static class PathCumulativeDeviationMaskedValidV1BlockCuda
{
    internal const string Identity = "path.cumulative-deviation-masked-valid@1";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.SequencePath, 50);
}
