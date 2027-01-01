namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature SpecialRegularizedIncompleteBetaV1 = new(
        "special.regularized-incomplete-beta@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Probability, 30,
        () => CreateIncompleteBeta());
    private static MathBlockOperation CreateIncompleteBeta()
    {
        var operation = MathBlockOperationFactory.Create("special.regularized-incomplete-beta", types =>
        {
            foreach (var type in types)
            {
                MathBlockTypeRules.RequireKind(type, MathBlockValueKind.Scalar);
                MathBlockTypeRules.RequireDimensionless(type);
            }

            return MathBlockType.Scalar();
        }, (inputs, _, domain) =>
        {
            var x = inputs[0].AsScalar();
            var left = inputs[1].AsScalar();
            var right = inputs[2].AsScalar();
            if (!(x is >= 0f and <= MathBlockPrimitives.WholeShare && left > 0f && right > 0f))
                return MathBlockValue.Invalid(MathBlockType.Scalar(), "The inputs are outside the beta domain.");
            return MathBlockValue.Scalar(MathBlockProbability.RegularizedIncompleteBeta(x, left, right));
        }, [MathBlockValue.Scalar(0.5f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(1f)], MathBlockValue.Scalar(0.5f), 3e-5f, 32);
        operation.TernaryDomainKernel = static (x, left, right, _) =>
        {
            if (!(x is >= 0f and <= MathBlockPrimitives.WholeShare && left > 0f && right > 0f))
                return float.NaN;
            return MathBlockProbability.RegularizedIncompleteBeta(x, left, right);
        };
        return operation;
    }
}
