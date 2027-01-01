namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceRollingVarianceV1 = new(
        "sequence.rolling-variance@1", MathBlockCausalityInfo.Trailing(1), MathBlockCudaFamily.SequencePath, 10,
        () => CreateRolling("sequence.rolling-variance", MathBlockVectorMath.RollingVariance, [0.25f, 0.25f, 0.25f], squaredOutput: true));
}
