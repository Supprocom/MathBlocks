namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    // UGG override: UGG7001
    // Why: the joint distribution and the sizes of its three variables.
    private const int InputCount = 4;

    internal static class InformationConditionalMutualInformationV1Block
    {
        internal const string Identity = "information.conditional-mutual-information@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateConditionalMutualInformation();
        private static MathBlockOperation CreateConditionalMutualInformation()
        {
            var joint = MathBlockValue.Vector([0.25f, 0.25f, 0.25f, 0.25f]);
            return MathBlockOperationFactory.Create("information.conditional-mutual-information", InputCount, types =>
            {
                MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
                MathBlockTypeRules.RequireDimensionless(types[0]);
                for (var index = 1; index < InputCount; index++)
                {
                    MathBlockTypeRules.RequireKind(types[index], MathBlockValueKind.Scalar);
                    MathBlockTypeRules.RequireDimensionless(types[index]);
                }

                return MathBlockType.Scalar();
            }, inputs =>
            {
                var values = inputs[0].AsVector();
                if (!TryInteger(inputs[1].AsScalar(), out var firstCount) || firstCount <= 0 || !TryInteger(inputs[2].AsScalar(), out var secondCount) || secondCount <= 0 || !TryInteger(inputs[3].AsScalar(), out var conditionCount) || conditionCount <= 0 || (long)firstCount * secondCount * conditionCount != values.Count || !IsDistribution(values))
                {
                    return MathBlockValue.Invalid(MathBlockType.Scalar(), "The joint distribution shape is invalid.");
                }

                return MathBlockValue.Scalar(MathBlockProbability.ConditionalMutualInformation(values, firstCount, secondCount, conditionCount));
            }, [joint, MathBlockValue.Scalar(2f), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(1f)], MathBlockValue.Scalar(0f), performanceIterations: 8);
        }
    }
}
