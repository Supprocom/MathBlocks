namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature BooleanVectorTrueIndicesV1 = new(
        "boolean-vector.true-indices@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 56,
        () => CreateTrueIndices());
    private static MathBlockType TrueIndicesType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.BooleanVector);
        return MathBlockType.Vector();
    }

    private static MathBlockOperation CreateTrueIndices() => MathBlockOperationFactory.Create("boolean-vector.true-indices", 1, TrueIndicesType, inputs => MathBlockSpanKernels.EvaluateValue("boolean-vector.true-indices@1", TrueIndicesType, inputs, MathBlockDomainOptions.Default), [MathBlockValue.BooleanVector([false, true, false, true])], MathBlockValue.Vector([1f, 3f]), performanceIterations: 16);
}
