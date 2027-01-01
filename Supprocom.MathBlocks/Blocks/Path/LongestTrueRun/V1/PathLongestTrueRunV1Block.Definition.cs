namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathLongestTrueRunV1 = new(
        "path.longest-true-run@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 18,
        () => CreateLongestRun());
    private static MathBlockOperation CreateLongestRun() => MathBlockOperationFactory.Create("path.longest-true-run", 1, types =>
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.BooleanVector);
        return MathBlockType.Scalar();
    }, inputs => MathBlockValue.Scalar(MathBlockPath.LongestTrueRun(inputs[0].AsBooleanVector())), [MathBlockValue.BooleanVector([true, true, false, true])], MathBlockValue.Scalar(2f), performanceIterations: 16);
}
