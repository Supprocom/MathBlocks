namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature CapacityMobiusTransformV1 = new(
        "capacity.mobius-transform@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 2,
        () => CreateSetFunctionVector("capacity.mobius-transform", [0f, 0.4f, 0.6f, 0f]));
    private static MathBlockOperation CreateSetFunctionVector(string identifier, float[] expected) => MathBlockOperationFactory.Create(identifier, 1, SameVector, inputs => MathBlockSpanKernels.EvaluateValue($"{identifier}@1", SameVector, inputs, MathBlockDomainOptions.Default), [MathBlockValue.Vector([0f, 0.4f, 0.6f, 1f])], MathBlockValue.Vector(expected), performanceIterations: 4);
}
