namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathHysteresisMaskedV1 = new(
        "path.hysteresis-masked@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 51,
        () => MathBlockPath.MaskedHysteresis());
}
