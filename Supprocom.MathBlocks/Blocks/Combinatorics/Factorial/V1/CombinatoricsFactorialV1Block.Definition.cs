namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    /// <summary>Factorial of an integer from 0 to 34: in single precision 34! is the largest finite value and 35! is +infinity, which is invalid.</summary>
    internal static readonly MathBlockFeature CombinatoricsFactorialV1 = new(
        "combinatorics.factorial@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Probability, 2,
        () => CreateIntegerUnary("combinatorics.factorial", MathBlockProbability.Factorial, 5, 120f));
    private const int LargestSingleFactorial = 34;

    private static MathBlockOperation CreateIntegerUnary(string identifier, Func<int, float> function, int sample, float expected)
    {
        var operation = MathBlockOperationFactory.Create(
            identifier,
            MathBlockTypeRules.DimensionlessScalar,
            inputs =>
            {
                if (TryInteger(inputs[0].AsScalar(), out var value) && value >= 0)
                {
                    if (value > LargestSingleFactorial)
                    {
                        MathBlockTrace.RecordLimit(319, value, LargestSingleFactorial);
                        return MathBlockValue.Invalid(MathBlockType.Scalar(), "The input is not a supported integer.");
                    }

                    return MathBlockValue.Scalar(function(value));
                }

                return MathBlockValue.Invalid(MathBlockType.Scalar(), "The input is not a supported integer.");
            },
            [MathBlockValue.Scalar(sample)],
            MathBlockValue.Scalar(expected),
            performanceIterations: 128);
        operation.UnaryKernel = value =>
        {
            if (!TryInteger(value, out var integer) || integer < 0)
                return float.NaN;
            if (integer > LargestSingleFactorial)
            {
                MathBlockTrace.RecordLimit(320, integer, LargestSingleFactorial);
                return float.NaN;
            }

            return function(integer);
        };
        return operation;
    }
}
