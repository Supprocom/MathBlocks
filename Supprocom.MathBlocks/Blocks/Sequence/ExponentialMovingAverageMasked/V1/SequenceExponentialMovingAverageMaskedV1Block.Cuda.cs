namespace Supprocom.MathBlocks.Cuda;

internal static class SequenceExponentialMovingAverageMaskedV1BlockCuda
{
    internal const string Identity = "sequence.exponential-moving-average-masked@1";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.SequencePath, 45);
}
