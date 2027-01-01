namespace Supprocom.MathBlocks;

internal static partial class TransportMathBlocks
{
    // UGG override: UGG7001
    // Why: the version is a part of the operation's identity.
    internal static readonly MathBlockFeature TransportMinimumAssignmentV2 = new(
        "transport.minimum-assignment@2", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Transport, 3,
        () => CreateMinimumAssignment());
    // UGG override: UGG7001
    // Why: the version is a part of the operation's identity.
    private static MathBlockOperation CreateMinimumAssignment() => MathBlockOperationFactory.CreateVersioned("transport.minimum-assignment", 2, MinimumAssignmentType, MathBlockSpanKernels.ValueEvaluator("transport.minimum-assignment@2"), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [3f, 1f, 1f, 3f]))], MathBlockValue.Vector([1f, 0f]), performanceIterations: 2);

    private static MathBlockType MinimumAssignmentType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockGuard.RequireSquareMatrix(types[0]);
        return MathBlockType.Vector(length: types[0].Rows);
    }
}
