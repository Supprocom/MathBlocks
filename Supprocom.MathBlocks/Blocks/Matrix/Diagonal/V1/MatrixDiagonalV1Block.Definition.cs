namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static class MatrixDiagonalV1Block
    {
        internal const string Identity = "matrix.diagonal@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateDiagonal();
        private static MathBlockType DiagonalType(IReadOnlyList<MathBlockType> types)
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
            var length = types[0].Rows > 0 && types[0].Columns > 0 ? Math.Min(types[0].Rows, types[0].Columns) : 0;
            return MathBlockType.Vector(types[0].Unit, length);
        }

        private static MathBlockOperation CreateDiagonal() => MathBlockOperationFactory.Create("matrix.diagonal", 1, DiagonalType, inputs => MathBlockSpanKernels.EvaluateValue("matrix.diagonal@1", DiagonalType, inputs, MathBlockDomainOptions.Default), [matrix], MathBlockValue.Vector([1f, 4f]), performanceIterations: 32);
    }
}
