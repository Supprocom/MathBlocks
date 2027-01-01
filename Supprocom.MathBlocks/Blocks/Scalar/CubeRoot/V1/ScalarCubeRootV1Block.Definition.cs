namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarCubeRootV1 = new(
        "scalar.cube-root@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 15,
        () =>
        {
            var operation = MathBlockOperationFactory.ScalarUnary("scalar.cube-root", MathBlockScalar.CubeRoot, -8f, -2f, MathBlockTypeRules.CubeRootScalar);
            // The same evaluation with the Newton step count of the domain options; the unary kernel is the default's.
            operation.Evaluator = (inputs, outputType, context) =>
                MathBlockValue.Scalar(MathBlockScalar.CubeRoot(inputs[0].AsScalar(), context.Options.CubeRootNewtonSteps), outputType.Unit);
            operation.UnaryDomainKernel = static (value, domain) => MathBlockScalar.CubeRoot(value, domain.Options.CubeRootNewtonSteps);
            return operation;
        });
}
