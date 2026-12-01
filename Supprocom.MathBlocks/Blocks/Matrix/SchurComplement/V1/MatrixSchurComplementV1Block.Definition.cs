namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class MatrixSchurComplementV1Block
    {
        internal const string Identity = "matrix.schur-complement@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateSchurComplement();
        private static MathBlockOperation CreateSchurComplement() => MathBlockOperationFactory.Create("matrix.schur-complement", 2, types =>
        {
            MathBlockGuard.RequireSquareMatrix(types[0]);
            MathBlockGuard.RequireDimensionlessScalar(types[1]);
            return MathBlockType.Matrix(types[0].Unit);
        }, inputs => TryInteger(inputs[1].AsScalar(), out var size) && size > 0 && size < inputs[0].AsMatrix().Rows ? MathBlockValue.Matrix(MathBlockAdvanced.SchurComplement(inputs[0].AsMatrix(), size), inputs[0].Type.Unit) : MathBlockValue.Invalid(MathBlockType.Matrix(inputs[0].Type.Unit), "The retained size is outside the operation domain."), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [3f, 1f, 1f, 1f])), MathBlockValue.Scalar(1f)], MathBlockValue.Matrix(new MathBlockMatrix(1, 1, [2f])), performanceIterations: 4);
    }
}
