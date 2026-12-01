namespace Supprocom.MathBlocks.Cuda;

internal static class PathReflectedCumulativeSumMaskedV1BlockCuda
{
    internal const string Identity = "path.reflected-cumulative-sum-masked@1";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.SequencePath, 53);
}
