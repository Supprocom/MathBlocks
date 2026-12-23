namespace Supprocom.MathBlocks;

internal static partial class TransportMathBlocks
{
    internal static class TransportMinimumAssignmentV1Block
    {
        internal const string Identity = "transport.minimum-assignment@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateMinimumAssignment();
        private static MathBlockOperation CreateMinimumAssignment() => MathBlockOperationFactory.CreateDomain("transport.minimum-assignment", 1, MinimumAssignmentType, (inputs, domain) => MathBlockSpanKernels.EvaluateValue("transport.minimum-assignment@1", MinimumAssignmentType, inputs, domain.Options), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [3f, 1f, 1f, 3f]))], MathBlockValue.Vector([1f, 0f]), performanceIterations: 2);

        private static MathBlockType MinimumAssignmentType(IReadOnlyList<MathBlockType> types)
        {
            MathBlockGuard.RequireSquareMatrix(types[0]);
            return MathBlockType.Vector(length: types[0].Rows);
        }
    }
}
