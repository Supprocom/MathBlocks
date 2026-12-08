namespace Supprocom.MathBlocks.Cuda;

internal static class SequenceExponentialMovingAverageMaskedValidV1BlockCuda
{
    internal const string Identity = "sequence.exponential-moving-average-masked-valid@1";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.SequencePath, 46);
}
