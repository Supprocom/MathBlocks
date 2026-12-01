namespace Supprocom.MathBlocks.Cuda;

internal static class PathReflectedCumulativeSumMaskedValidV1BlockCuda
{
    internal const string Identity = "path.reflected-cumulative-sum-masked-valid@1";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.SequencePath, 54);
}
