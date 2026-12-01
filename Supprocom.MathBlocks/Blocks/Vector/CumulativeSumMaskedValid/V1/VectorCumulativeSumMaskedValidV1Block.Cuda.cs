namespace Supprocom.MathBlocks.Cuda;

internal static class VectorCumulativeSumMaskedValidV1BlockCuda
{
    internal const string Identity = "vector.cumulative-sum-masked-valid@1";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.SequencePath, 48);
}
