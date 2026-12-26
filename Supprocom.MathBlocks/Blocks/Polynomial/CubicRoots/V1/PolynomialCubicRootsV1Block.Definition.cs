namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static class PolynomialCubicRootsV1Block
    {
        internal const string Identity = "polynomial.cubic-roots@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateCubicRoots();
        private static MathBlockOperation CreateCubicRoots() => MathBlockOperationFactory.Create("polynomial.cubic-roots", 1, types =>
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
            MathBlockTypeRules.RequireDimensionless(types[0]);
            // UGG override: UGG7001
            // Why: a cubic is given by its four coefficients, or by a vector of no fixed length.
            if (types[0].Rows is not 0 and not MathBlockSampleSizes.CubicCoefficients)
                throw new InvalidOperationException("A cubic polynomial requires four coefficients.");
            return MathBlockType.ComplexVector(length: 3);
        }, inputs => inputs[0].AsVector().Count == MathBlockSampleSizes.CubicCoefficients ? MathBlockValue.ComplexVector(MathBlockPolynomial.CubicRoots(inputs[0].AsVector()[0], inputs[0].AsVector()[1], inputs[0].AsVector()[2], inputs[0].AsVector()[3]), default, true) : MathBlockValue.Invalid(MathBlockType.ComplexVector(length: 3), "A cubic polynomial requires four coefficients."), [MathBlockValue.Vector([-6f, 11f, -6f, 1f])], MathBlockValue.ComplexVector([new Complex(3f, 0f), new Complex(1f, 0f), new Complex(2f, 0f)]), 1e-4f, 8);
    }
}
