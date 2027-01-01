namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceRollingStandardDeviationV1 = new(
        "sequence.rolling-standard-deviation@1", MathBlockCausalityInfo.Trailing(1), MathBlockCudaFamily.SequencePath, 8,
        () => CreateRolling("sequence.rolling-standard-deviation", MathBlockVectorMath.RollingStandardDeviation, [0.5f, 0.5f, 0.5f], squaredOutput: false));
}
