namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceRollingMaximumV1 = new(
        "sequence.rolling-maximum@1", MathBlockCausalityInfo.Trailing(1), MathBlockCudaFamily.SequencePath, 3,
        () => CreateRolling("sequence.rolling-maximum", MathBlockVectorMath.RollingMaximum, [2f, 3f, 4f], squaredOutput: false));
}
