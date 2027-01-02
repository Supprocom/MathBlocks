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
        var count = types[0].Rows;
        if (count == 0)
            return MathBlockType.Vector(length: count + 1);
        if (count < 0)
            return MathBlockType.Vector(length: -count);
        var reduced = count - 1;
        return MathBlockType.Vector(length: reduced == 0 ? count : reduced);
    }

    private static MathBlockOperation CreatePolynomialDerivative() => MathBlockOperationFactory.CreateKernel("polynomial.derivative", DerivativeType, [MathBlockValue.Vector([1f, 2f, 3f])], MathBlockValue.Vector([2f, 6f]), performanceIterations: 32);
}
