namespace Supprocom.MathBlocks;

internal static partial class ComplexMathBlocks
{
    internal static readonly MathBlockFeature ComplexPhaseV1 = new(
        "complex.phase@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Complex, 10,
        () => MathBlockOperationFactory.Create("complex.phase", 1, ComplexPhaseType, inputs => MathBlockValue.Scalar(MathBlockComplex.Phase(inputs[0].AsComplex())), [MathBlockValue.Complex(new Complex(0f, 1f))], MathBlockValue.Scalar(Math.PI / 2f), performanceIterations: 256));
}
