namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static class PathSignatureLevelOneV1Block
    {
        internal const string Identity = "path.signature-level-one@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateSignatureOne();
        private static MathBlockType SignatureLevelOneType(IReadOnlyList<MathBlockType> types)
        {
                MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
                return MathBlockType.Vector(types[0].Unit, types[0].Columns);
            }

        private static MathBlockOperation CreateSignatureOne()
        {
            var sample = MathBlockValue.Matrix(new MathBlockMatrix(3, 2, [0f, 0f, 1f, 0f, 1f, 2f]));
            return MathBlockOperationFactory.Create("path.signature-level-one", 1, SignatureLevelOneType, inputs => MathBlockSpanKernels.EvaluateValue("path.signature-level-one@1", SignatureLevelOneType, inputs, MathBlockDomainOptions.Default), [sample], MathBlockValue.Vector([1f, 2f]), performanceIterations: 8);
        }
    }
}
