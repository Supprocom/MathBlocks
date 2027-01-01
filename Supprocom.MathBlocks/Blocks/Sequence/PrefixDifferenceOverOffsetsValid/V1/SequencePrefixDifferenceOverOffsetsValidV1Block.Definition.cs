namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequencePrefixDifferenceOverOffsetsValidV1 = new(
        "sequence.prefix-difference-over-offsets-valid@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.SequencePath, 44,
        () => MathBlockOperationFactory.Create(
            "sequence.prefix-difference-over-offsets-valid",
            5,
            MathBlockVectorMath.PrefixDifferenceValidityType,
            MathBlockVectorMath.PrefixDifferenceValidity,
            [MathBlockValue.Vector([1f, 2f, 3f, 4f, 5f, 6f]), MathBlockValue.BooleanVector([true, true, true, true, true, true]), MathBlockValue.Vector([0f, 1f, 2f, 3f, 4f, 5f]), MathBlockValue.Scalar(-1f), MathBlockValue.Scalar(1f)],
            MathBlockValue.BooleanVector([false, true, true, true, true, false]),
            performanceIterations: 64));
}
