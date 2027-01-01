namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceRollingMedianV1 = new(
        "sequence.rolling-median@1", MathBlockCausalityInfo.Trailing(1), MathBlockCudaFamily.SequencePath, 5,
        () => CreateRolling("sequence.rolling-median", MathBlockVectorMath.RollingMedian, [1.5f, 2.5f, 3.5f], squaredOutput: false));
}
