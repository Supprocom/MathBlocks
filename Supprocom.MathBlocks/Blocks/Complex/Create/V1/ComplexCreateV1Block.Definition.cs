namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexCreateV1 = new(
        "complex.create@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 2,
        () => MathBlockOperationFactory.Create("complex.create", 2, ResolveCreate, inputs => MathBlockValue.Complex(MathBlockComplex.Create(inputs[0].AsScalar(), inputs[1].AsScalar()), inputs[0].Type.Unit), [MathBlockValue.Scalar(2f), MathBlockValue.Scalar(-3f)], MathBlockValue.Complex(new Complex(2f, -3f)), performanceIterations: 256));
}
