namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathCumulativeDeviationMaskedValidV1 = new(
        "path.cumulative-deviation-masked-valid@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 50,
        () => MathBlockPath.MaskedCumulativeDeviationValid());
}
