namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature SurvivalDiscreteHazardV1 = new(
        "survival.discrete-hazard@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 17,
        () => CreateDiscreteHazard());
    private static MathBlockOperation CreateDiscreteHazard() => MathBlockOperationFactory.Create("survival.discrete-hazard", 1, DimensionlessSameLengthVectorOutput, inputs => MathBlockSpanKernels.EvaluateValue("survival.discrete-hazard@1", DimensionlessSameLengthVectorOutput, inputs, MathBlockDomainOptions.Default), [MathBlockValue.Vector([0.2f, 0.3f, 0.5f])], MathBlockValue.Vector([0.2f, 0.375f, 1f]), performanceIterations: 8);
}
