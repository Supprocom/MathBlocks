namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature SpecialRegularizedIncompleteBetaV1 = new(
        "special.regularized-incomplete-beta@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Probability, 30,
        () => CreateIncompleteBeta());
    private static MathBlockOperation CreateIncompleteBeta()
    {
        var operation = MathBlockOperationFactory.CreateDomain("special.regularized-incomplete-beta", 3, types =>
        {
            foreach (var type in types)
            {
                MathBlockTypeRules.RequireKind(type, MathBlockValueKind.Scalar);
                MathBlockTypeRules.RequireDimensionless(type);
            }

            return MathBlockType.Scalar();
        }, (inputs, domain) =>
        {
            var x = inputs[0].AsScalar();
            var left = inputs[1].AsScalar();
            var right = inputs[2].AsScalar();
            if (!(x is >= 0f and <= MathBlockPrimitives.WholeShare && left > 0f && right > 0f))
                return MathBlockValue.Invalid(MathBlockType.Scalar(), "The inputs are outside the beta domain.");
            var options = domain.Options;
            var value = MathBlockProbability.RegularizedIncompleteBeta(x, left, right, options.IncompleteBetaMaximumIterations, options.IncompleteBetaTolerance, out var converged);
            if (converged)
                return MathBlockValue.Scalar(value);
            domain.RecordNonConvergence();
            return options.IncompleteBetaNonConvergence == MathBlockNonConvergencePolicy.Invalid
                ? MathBlockValue.Invalid(MathBlockType.Scalar(), "The continued fraction did not converge.")
                : MathBlockValue.Scalar(value);
        }, [MathBlockValue.Scalar(0.5f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(1f)], MathBlockValue.Scalar(0.5f), 3e-5f, 32);
        operation.TernaryDomainKernel = static (x, left, right, domain) =>
        {
            if (!(x is >= 0f and <= MathBlockPrimitives.WholeShare && left > 0f && right > 0f))
                return float.NaN;
            var options = domain.Options;
            var value = MathBlockProbability.RegularizedIncompleteBeta(x, left, right, options.IncompleteBetaMaximumIterations, options.IncompleteBetaTolerance, out var converged);
            if (converged)
                return value;
            domain.RecordNonConvergence();
            return options.IncompleteBetaNonConvergence == MathBlockNonConvergencePolicy.Invalid ? float.NaN : value;
        };
        return operation;
    }
}
