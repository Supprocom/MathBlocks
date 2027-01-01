namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature MatrixIsTotallyNonnegativeV1 = new(
        "matrix.is-totally-nonnegative@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 32,
        () => CreateMatrixBoolean("matrix.is-totally-nonnegative", MathBlockAdvanced.IsTotallyNonnegative, MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 1f, 1f, 2f])), true));
    private static MathBlockOperation CreateMatrixBoolean(string identifier, Func<MathBlockMatrix, bool> function, MathBlockValue sample, bool expected) => MathBlockOperationFactory.CreateDomain(identifier, 1, types =>
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        return MathBlockType.Boolean;
    }, (inputs, domain) => inputs[0].AsMatrix().Rows <= domain.Options.MaximumTotallyNonnegativeSize && inputs[0].AsMatrix().Columns <= domain.Options.MaximumTotallyNonnegativeSize ? MathBlockValue.Boolean(function(inputs[0].AsMatrix())) : MathBlockValue.Invalid(MathBlockType.Boolean, "The explicit minor enumeration limit is eight."), [sample], MathBlockValue.Boolean(expected), performanceIterations: 2);
}
