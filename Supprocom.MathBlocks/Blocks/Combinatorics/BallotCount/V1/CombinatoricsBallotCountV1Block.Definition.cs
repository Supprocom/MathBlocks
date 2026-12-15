namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class CombinatoricsBallotCountV1Block
    {
        internal const string Identity = "combinatorics.ballot-count@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateBallotCount();
        private static MathBlockOperation CreateBallotCount()
        {
            var operation = MathBlockOperationFactory.Create("combinatorics.ballot-count", 2, MathBlockTypeRules.DimensionlessBinaryScalar, inputs => TryInteger(inputs[0].AsScalar(), out var leading) && TryInteger(inputs[1].AsScalar(), out var trailing) && leading > trailing && trailing >= 0 ? MathBlockValue.Scalar(MathBlockAdvanced.BallotCount(leading, trailing)) : MathBlockValue.Invalid(MathBlockType.Scalar(), "The counts are outside the ballot domain."), [MathBlockValue.Scalar(3f), MathBlockValue.Scalar(1f)], MathBlockValue.Scalar(2f), performanceIterations: 16);
            operation.BinaryKernel = static (leadingValue, trailingValue) => TryInteger(leadingValue, out var leading) && TryInteger(trailingValue, out var trailing) && leading > trailing && trailing >= 0 ? MathBlockAdvanced.BallotCount(leading, trailing) : float.NaN;
            return operation;
        }
    }
}
