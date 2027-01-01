namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceRollingSumV1 = new(
        "sequence.rolling-sum@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 9,
        () => CreateRolling("sequence.rolling-sum", MathBlockVectorMath.RollingSum, [3f, 5f, 7f], squaredOutput: false));
}
