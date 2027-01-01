namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathCumulativeDeviationMaskedV1 = new(
        "path.cumulative-deviation-masked@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 49,
        () => MathBlockPath.MaskedCumulativeDeviation());
}
