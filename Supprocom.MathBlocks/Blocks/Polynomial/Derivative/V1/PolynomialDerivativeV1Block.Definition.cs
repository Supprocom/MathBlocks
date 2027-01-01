namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature PolynomialDerivativeV1 = new(
        "polynomial.derivative@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Probability, 19,
        () => CreatePolynomialDerivative());
    private static MathBlockType DerivativeType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
        MathBlockTypeRules.RequireDimensionless(types[0]);
        return MathBlockType.Vector(length: types[0].Rows > MathBlockSampleSizes.Single ? types[0].Rows - 1 : MathBlockSampleSizes.Single);
    }

    private static MathBlockOperation CreatePolynomialDerivative() => MathBlockOperationFactory.Create("polynomial.derivative", 1, DerivativeType, inputs => MathBlockSpanKernels.EvaluateValue("polynomial.derivative@1", DerivativeType, inputs, MathBlockDomainOptions.Default), [MathBlockValue.Vector([1f, 2f, 3f])], MathBlockValue.Vector([2f, 6f]), performanceIterations: 32);
}
