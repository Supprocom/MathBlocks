namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static class PathHysteresisV1Block
    {
        internal const string Identity = "path.hysteresis@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => CreateHysteresis();
        private static MathBlockOperation CreateHysteresis() => MathBlockOperationFactory.Create("path.hysteresis", 3, HysteresisType, inputs => MathBlockSpanKernels.EvaluateValue("path.hysteresis@1", HysteresisType, inputs, MathBlockDomainOptions.Default), [MathBlockValue.Vector([-2f, 0f, 2f, 0f, -2f]), MathBlockValue.Scalar(-1f), MathBlockValue.Scalar(1f)], MathBlockValue.Vector([-1f, -1f, 1f, 1f, -1f]), performanceIterations: 16);

        private static MathBlockType HysteresisType(IReadOnlyList<MathBlockType> types)
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
            MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Scalar);
            MathBlockTypeRules.RequireKind(types[2], MathBlockValueKind.Scalar);
            if (types[0].Unit != types[1].Unit || types[0].Unit != types[2].Unit)
                throw new InvalidOperationException("The input units must be equal.");
            return MathBlockType.Vector(length: types[0].Rows);
        }
    }
}
