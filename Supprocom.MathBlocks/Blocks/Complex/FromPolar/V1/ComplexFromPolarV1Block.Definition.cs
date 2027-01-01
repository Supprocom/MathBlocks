namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexFromPolarV1 = new(
        "complex.from-polar@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 5,
        () => MathBlockOperationFactory.Create("complex.from-polar", 2, ResolvePolar, inputs => MathBlockValue.Complex(MathBlockComplex.FromPolar(inputs[0].AsScalar(), inputs[1].AsScalar()), inputs[0].Type.Unit), [MathBlockValue.Scalar(2f), MathBlockValue.Scalar(Math.PI / 2f)], MathBlockValue.Complex(new Complex(0f, 2f)), 3e-5f, 256));
}
