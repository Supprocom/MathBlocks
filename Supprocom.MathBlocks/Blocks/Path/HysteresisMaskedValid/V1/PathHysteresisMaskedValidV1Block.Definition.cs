namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathHysteresisMaskedValidV1 = new(
        "path.hysteresis-masked-valid@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 52,
        () => MathBlockPath.MaskedHysteresisValid());
}
