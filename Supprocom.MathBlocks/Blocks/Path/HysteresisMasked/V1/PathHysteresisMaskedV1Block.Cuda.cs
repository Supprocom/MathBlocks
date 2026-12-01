namespace Supprocom.MathBlocks.Cuda;

internal static class PathHysteresisMaskedV1BlockCuda
{
    internal const string Identity = "path.hysteresis-masked@1";
    internal static readonly MathBlockCudaFeature Feature = new(Identity, MathBlockCudaFamily.SequencePath, 51);
}
