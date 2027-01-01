namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceRollingMinimumV1 = new(
        "sequence.rolling-minimum@1", MathBlockCausalityInfo.Trailing(1), MathBlockCudaFamily.SequencePath, 6,
        () => CreateRolling("sequence.rolling-minimum", MathBlockVectorMath.RollingMinimum, [1f, 2f, 3f], squaredOutput: false));
}
