namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature TransformInverseDiscreteFourierV1 = new(
        "transform.inverse-discrete-fourier@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Complex, 20,
        () => CreateInverseDft());
    private static MathBlockOperation CreateInverseDft() => MathBlockOperationFactory.Create("transform.inverse-discrete-fourier", 1, types =>
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.ComplexVector);
        return types[0];
    }, inputs => inputs[0].AsComplexVector().Count > 0 ? MathBlockValue.ComplexVector(MathBlockPath.InverseDiscreteFourierTransform(inputs[0].AsComplexVector()), inputs[0].Type.Unit, true) : MathBlockValue.Invalid(MathBlockType.ComplexVector(inputs[0].Type.Unit), "The vector is empty."), [MathBlockValue.ComplexVector([new Complex(1f, 0f), new Complex(1f, 0f)])], MathBlockValue.ComplexVector([new Complex(1f, 0f), new Complex(0f, 0f)]), 3e-5f, 8);
}
