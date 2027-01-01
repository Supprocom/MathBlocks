namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature VectorPairV1 = new(
        "vector.pair@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Vector, 30,
        () => CreatePair());
    private static MathBlockType PairType(IReadOnlyList<MathBlockType> types)
    {
        var scalar = MathBlockTypeRules.SameBinary(types, MathBlockValueKind.Scalar);
        return MathBlockType.Vector(scalar.Unit, 2);
    }

    private static MathBlockOperation CreatePair() => MathBlockOperationFactory.Create("vector.pair", 2, PairType, inputs => MathBlockSpanKernels.EvaluateValue("vector.pair@1", PairType, inputs, MathBlockDomainOptions.Default), [MathBlockValue.Scalar(1f), MathBlockValue.Scalar(2f)], MathBlockValue.Vector([1f, 2f]), performanceIterations: 64);
}
