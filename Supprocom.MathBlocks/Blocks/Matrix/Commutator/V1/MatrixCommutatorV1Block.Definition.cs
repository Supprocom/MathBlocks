namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class MatrixCommutatorV1Block
    {
        internal const string Identity = "matrix.commutator@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateCommutator();
        private static MathBlockOperation CreateCommutator()
        {
            var left = MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [0f, 1f, 0f, 0f]));
            var right = MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [0f, 0f, 1f, 0f]));
            return MathBlockOperationFactory.Create("matrix.commutator", 2, ProductSquareMatrices, inputs => !MathBlockGuard.IsSquare(inputs[0].AsMatrix()) || inputs[1].AsMatrix().Rows != inputs[0].AsMatrix().Rows || inputs[1].AsMatrix().Columns != inputs[0].AsMatrix().Columns ? MathBlockOperationFactory.Invalid(ProductSquareMatrices, inputs, "The matrices must be square and of one size.") : MathBlockValue.Matrix(MathBlockAdvanced.MatrixCommutator(inputs[0].AsMatrix(), inputs[1].AsMatrix()), inputs[0].Type.Unit.Multiply(inputs[1].Type.Unit)), [left, right], MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 0f, 0f, -1f])), performanceIterations: 8);
        }
    }
}
