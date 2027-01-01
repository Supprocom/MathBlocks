namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorDotV1 = new(
        "vector.dot@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 10,
        () => CreateDot());
    private static MathBlockOperation CreateDot() => MathBlockOperationFactory.Create("vector.dot", 2, DotType, inputs => inputs[0].AsVector().Count == inputs[1].AsVector().Count ? MathBlockValue.Scalar(MathBlockVectorMath.Dot(inputs[0].AsVector(), inputs[1].AsVector()), inputs[0].Type.Unit.Multiply(inputs[1].Type.Unit)) : MathBlockOperationFactory.Invalid(DotType, inputs, "The inputs must have the same length."), [sampleVector, secondVector], MathBlockValue.Scalar(20f), 3e-5f, 64);
}
