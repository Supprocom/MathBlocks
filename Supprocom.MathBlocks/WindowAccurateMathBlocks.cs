namespace Supprocom.MathBlocks;

/// <summary>
/// The six <c>window-accurate.*</c> forms <c>(x, width, fill)</c> and their <c>window-accurate-valid.*</c> siblings
/// <c>(x, width)</c>, computed from exact window sums and, for the variances, from differences to a value of the window.
/// Row t depends only on rows t - width + 1 .. t; the last bits of a variance or deviation also on t modulo the width.
/// </summary>
/// <remarks>
/// <para>Guarantees, with u = 2^-24 and v the exact window variance:</para>
/// <list type="bullet">
/// <item><description><c>window-accurate.sum@1</c>: the exact window sum, correctly rounded.</description></item>
/// <item><description><c>window-accurate.mean@1</c>: the exact window sum divided by the width, correctly
/// rounded.</description></item>
/// <item><description><c>window-accurate.population-variance@1</c> and <c>window-accurate.sample-variance@1</c>:
/// +0 when every value of the window compares equal, otherwise within u v + 32 u^2 kappa_d v of the exact variance
/// v, where kappa_d = 1 + (mean - a)^2 / v_population &lt;= w for a value a of the window; so within 2u v for widths
/// up to 2^19 and v &gt;= 2^-115 (an absolute 2^-139 covers underflow below that). Valid input range: a row is computed
/// only when S2 = sum x^2, S1^2 and S1^2 / w are 0 (S1 exactly 0) or within [2^-101, the largest single], S1^2 / w is
/// at most 2^115 and S2 - S1^2 / w is at least 2^-101, roughly windows of values between 4e-16 and 2e17 in magnitude;
/// other rows hold the fill and the sibling is false.</description></item>
/// <item><description><c>window-accurate.population-standard-deviation@1</c> and
/// <c>window-accurate.sample-standard-deviation@1</c>: the square root of that variance, within
/// min(B / (sqrt(max(v - B, 0)) + sqrt(v)), sqrt(B)) + u sqrt(v + B) of the exact deviation, B the variance bound,
/// for a correctly rounded square root (the current MathBlockPrimitives.Sqrt needs 3u/2 + 4u^2 in place of
/// u). Same valid input range as the variances.</description></item>
/// </list>
/// <para>Each form has the length, warm-up and fill rules of the window lift; a row whose result is not finite holds
/// the fill. Its source operation supplies the types (the result unit and the fill unit); the rows and the derivation
/// of the bounds are in MathBlockWindowAccurateSegment.</para>
/// </remarks>
internal static class WindowAccurateMathBlocks
{
    internal const string FormFamily = "window-accurate";
    internal const string ValidityFamily = "window-accurate-valid";

    private static readonly MathBlockValue Level = MathBlockValue.Vector([2f, 2f, 2f, 5f, 1f, 4f]);

    // Name, type source and regression rows for the sample Level at width 3; NaN marks a filled row.
    private static readonly AccurateDefinition[] Definitions =
    [
        new("sum", MathBlockWindowAccurateStatistic.Sum, VectorMathBlocks.VectorSumV1Block.Create,
            [float.NaN, float.NaN, 6f, 9f, 8f, 10f]),
        new("mean", MathBlockWindowAccurateStatistic.Mean, VectorMathBlocks.VectorMeanV1Block.Create,
            [float.NaN, float.NaN, 2f, 3f, 8f / 3f, 10f / 3f]),
        new("population-variance", MathBlockWindowAccurateStatistic.PopulationVariance,
            StatisticalMathBlocks.StatisticsPopulationVarianceV1Block.Create,
            [float.NaN, float.NaN, 0f, 2f, 78f / 27f, 78f / 27f]),
        new("sample-variance", MathBlockWindowAccurateStatistic.SampleVariance,
            StatisticalMathBlocks.StatisticsSampleVarianceV1Block.Create,
            [float.NaN, float.NaN, 0f, 3f, 78f / 18f, 78f / 18f]),
        new("population-standard-deviation", MathBlockWindowAccurateStatistic.PopulationStandardDeviation,
            StatisticalMathBlocks.StatisticsPopulationStandardDeviationV1Block.Create,
            [float.NaN, float.NaN, 0f, Math.Sqrt(2f), Math.Sqrt(78f / 27f), Math.Sqrt(78f / 27f)]),
        new("sample-standard-deviation", MathBlockWindowAccurateStatistic.SampleStandardDeviation,
            StatisticalMathBlocks.StatisticsSampleStandardDeviationV1Block.Create,
            [float.NaN, float.NaN, 0f, Math.Sqrt(3f), Math.Sqrt(78f / 18f), Math.Sqrt(78f / 18f)])
    ];

    internal static MathBlockWindowEntry[] CreateEntries()
    {
        var result = new MathBlockWindowEntry[Definitions.Length];
        for (var index = 0; index < Definitions.Length; index++)
        {
            var definition = Definitions[index];
            var form = new MathBlockWindowForm(
                definition.TypeSource(),
                MathBlockWindowLift.Scalar,
                [true],
                new MathBlockWindowAccurateKernel(definition.Statistic));
            result[index] = new MathBlockWindowEntry(
                form,
                CreateForm(definition, form),
                CreateValidity(definition, form));
        }
        return result;
    }

    private static MathBlockOperation CreateForm(AccurateDefinition definition, MathBlockWindowForm form)
    {
        var unit = form.ResolveResultUnit([Level.Type]);
        var expected = new float[definition.Expected.Length];
        for (var index = 0; index < expected.Length; index++)
        {
            expected[index] = float.IsNaN(definition.Expected[index])
                ? WindowMathBlocks.SampleFill
                : definition.Expected[index];
        }
        var operation = MathBlockOperationFactory.Create(
            $"{FormFamily}.{definition.Name}",
            form.FormArity,
            form.FormTypeResolver,
            form.EvaluateForm,
            [Level, MathBlockValue.Scalar(WindowMathBlocks.SampleWidth), MathBlockValue.Scalar(WindowMathBlocks.SampleFill, unit)],
            MathBlockValue.Vector(expected, unit),
            2e-6f,
            64,
            MathBlockCausalityInfo.Trailing(form.FormArity - 2));
        operation.TypeSignatureFactory = () => form.CreateSignature(operation.Identity, validity: false);
        return operation;
    }

    private static MathBlockOperation CreateValidity(AccurateDefinition definition, MathBlockWindowForm form)
    {
        var expected = new bool[definition.Expected.Length];
        for (var index = 0; index < expected.Length; index++)
            expected[index] = !float.IsNaN(definition.Expected[index]);
        var operation = MathBlockOperationFactory.Create(
            $"{ValidityFamily}.{definition.Name}",
            form.ValidityArity,
            form.ValidityTypeResolver,
            form.EvaluateValidity,
            [Level, MathBlockValue.Scalar(WindowMathBlocks.SampleWidth)],
            MathBlockValue.BooleanVector(expected),
            performanceIterations: 64,
            causality: MathBlockCausalityInfo.Trailing(form.ValidityArity - 1));
        operation.TypeSignatureFactory = () => form.CreateSignature(operation.Identity, validity: true);
        return operation;
    }

    private sealed record AccurateDefinition(
        string Name,
        MathBlockWindowAccurateStatistic Statistic,
        Func<MathBlockOperation> TypeSource,
        float[] Expected);
}
