namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature TransformDiscreteFourierV1 = new(
        "transform.discrete-fourier@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Complex, 19,
        () => CreateDft());
    private static MathBlockOperation CreateDft() => MathBlockOperationFactory.Create("transform.discrete-fourier", 1, types =>
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
        return MathBlockType.ComplexVector(types[0].Unit, types[0].Rows);
    }, inputs => inputs[0].AsVector().Count > 0 ? MathBlockValue.ComplexVector(MathBlockPath.DiscreteFourierTransform(inputs[0].AsVector()), inputs[0].Type.Unit, true) : MathBlockValue.Invalid(MathBlockType.ComplexVector(inputs[0].Type.Unit), "The vector is empty."), [MathBlockValue.Vector([1f, 0f])], MathBlockValue.ComplexVector([new Complex(1f, 0f), new Complex(1f, 0f)]), 3e-5f, 8);
}
