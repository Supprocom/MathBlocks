namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceRollingMeanV1 = new(
        "sequence.rolling-mean@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 4,
        () => CreateRolling("sequence.rolling-mean", MathBlockVectorMath.RollingMean, [1.5f, 2.5f, 3.5f], squaredOutput: false));
}
