namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorSelectV1 = new(
        "vector.select@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 40,
        () => CreateVectorSelect());
    private static MathBlockOperation CreateVectorSelect() => MathBlockOperationFactory.Create("vector.select", 3, VectorSelectType, inputs => MathBlockSpanKernels.EvaluateValue("vector.select@1", VectorSelectType, inputs, MathBlockDomainOptions.Default), [MathBlockValue.BooleanVector([true, false]), MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([3f, 4f])], MathBlockValue.Vector([1f, 4f]), performanceIterations: 64);
}
