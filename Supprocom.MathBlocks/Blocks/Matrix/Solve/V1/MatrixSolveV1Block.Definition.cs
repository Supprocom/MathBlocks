namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static class MatrixSolveV1Block
    {
        internal const string Identity = "matrix.solve@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateSolve();
        private static MathBlockOperation CreateSolve() => MathBlockOperationFactory.Create("matrix.solve", 2, SolveType, inputs => MathBlockSpanKernels.EvaluateValue("matrix.solve@1", SolveType, inputs, MathBlockDomainOptions.Default), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [2f, 0f, 0f, 4f])), MathBlockValue.Vector([4f, 8f])], MathBlockValue.Vector([2f, 2f]), performanceIterations: 8);
    }
}
