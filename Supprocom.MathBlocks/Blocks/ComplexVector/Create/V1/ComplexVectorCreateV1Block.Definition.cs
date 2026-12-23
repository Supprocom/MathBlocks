namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static class ComplexVectorCreateV1Block
    {
        internal const string Identity = "complex-vector.create@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Pointwise;
        internal static MathBlockOperation Create() => CreateComplexVector();
        private static MathBlockOperation CreateComplexVector() => MathBlockOperationFactory.Create("complex-vector.create", 2, ComplexVectorType, inputs => inputs[0].AsVector().Count == inputs[1].AsVector().Count ? MathBlockValue.ComplexVector(MathBlockStructure.ComplexVector(inputs[0].AsVector(), inputs[1].AsVector()), inputs[0].Type.Unit, true) : MathBlockOperationFactory.Invalid(ComplexVectorType, inputs, "The inputs must have the same length."), [MathBlockValue.Vector([1f, 3f]), MathBlockValue.Vector([2f, 4f])], MathBlockValue.ComplexVector([new Complex(1f, 2f), new Complex(3f, 4f)]), performanceIterations: 16);

        private static MathBlockType ComplexVectorType(IReadOnlyList<MathBlockType> types)
        {
            var vectorType = MathBlockTypeRules.SameBinary(types, MathBlockValueKind.Vector);
            return MathBlockType.ComplexVector(vectorType.Unit, vectorType.Rows);
        }
    }
}
