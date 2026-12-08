namespace Supprocom.MathBlocks.Cuda;

internal static class PathCumulativeDeviationMaskedV1BlockCuda
{
    internal const string Identity = "path.cumulative-deviation-masked@1";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.SequencePath, 49);
}
