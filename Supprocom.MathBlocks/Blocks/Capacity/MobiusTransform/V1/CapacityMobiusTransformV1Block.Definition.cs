namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class CapacityMobiusTransformV1Block
    {
        internal const string Identity = "capacity.mobius-transform@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateSetFunctionVector("capacity.mobius-transform", [0f, 0.4f, 0.6f, 0f]);
        private static MathBlockOperation CreateSetFunctionVector(string identifier, float[] expected) => MathBlockOperationFactory.Create(identifier, 1, SameVector, inputs => MathBlockSpanKernels.EvaluateValue($"{identifier}@1", SameVector, inputs, MathBlockDomainOptions.Default), [MathBlockValue.Vector([0f, 0.4f, 0.6f, 1f])], MathBlockValue.Vector(expected), performanceIterations: 4);
    }
}
