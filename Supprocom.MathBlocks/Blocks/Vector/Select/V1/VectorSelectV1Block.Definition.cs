namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class VectorSelectV1Block
    {
        internal const string Identity = "vector.select@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Pointwise;
        internal static MathBlockOperation Create() => CreateVectorSelect();
        private static MathBlockOperation CreateVectorSelect() => MathBlockOperationFactory.Create("vector.select", 3, VectorSelectType, inputs => MathBlockSpanKernels.EvaluateValue("vector.select@1", VectorSelectType, inputs, MathBlockDomainOptions.Default), [MathBlockValue.BooleanVector([true, false]), MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([3f, 4f])], MathBlockValue.Vector([1f, 4f]), performanceIterations: 64);
    }
}
