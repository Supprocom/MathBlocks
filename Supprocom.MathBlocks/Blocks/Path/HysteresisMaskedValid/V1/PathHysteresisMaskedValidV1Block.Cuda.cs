namespace Supprocom.MathBlocks.Cuda;

internal static class PathHysteresisMaskedValidV1BlockCuda
{
    internal const string Identity = "path.hysteresis-masked-valid@1";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.SequencePath, 52);
}
