namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies scale invariance and equivariance at extreme magnitudes, on CoreCLR with no device. Scaling an input by a power of two is exact in every
/// floating-point step, so as long as nothing overflows or underflows, f(x * 2^k) equals f(x) * 2^(d * k) bit for bit (d is 0 for a correlation or
/// a standardized value, 1 for a slope's y scale, and so on). An operation whose intermediate overflows must return an invalid value instead of a
/// finite one computed from an infinity; this is the property the zero-from-infinity defect broke.
/// </summary>
public sealed class MathBlockScaleInvarianceTests
{
    // Operation, the inputs scaled by 2^k, and the degree d.
    private static readonly Dictionary<string, (string Identity, int[] Scaled, int Degree, Func<Random, MathBlockValue[]> Inputs)> Rules =
        new(StringComparer.Ordinal)
        {
            ["pearson/x"] = ("statistics.pearson-correlation", [0], 0, Pair),
            ["pearson/y"] = ("statistics.pearson-correlation", [1], 0, Pair),
            ["pearson/both"] = ("statistics.pearson-correlation", [0, 1], 0, Pair),
            ["linear-r-squared/x"] = ("statistics.linear-r-squared", [0], 0, Pair),
            ["linear-r-squared/y"] = ("statistics.linear-r-squared", [1], 0, Pair),
            ["population-covariance/x"] = ("statistics.population-covariance", [0], 1, Pair),
            ["population-covariance/y"] = ("statistics.population-covariance", [1], 1, Pair),
            ["population-covariance/both"] = ("statistics.population-covariance", [0, 1], 2, Pair),
            ["sample-covariance/x"] = ("statistics.sample-covariance", [0], 1, Pair),
            ["sample-covariance/y"] = ("statistics.sample-covariance", [1], 1, Pair),
            ["linear-r-squared/both"] = ("statistics.linear-r-squared", [0, 1], 0, Pair),
            ["spearman/both"] = ("statistics.spearman-correlation", [0, 1], 0, Pair),
            ["kendall/both"] = ("statistics.kendall-tau-b", [0, 1], 0, Pair),
            ["distance-correlation/x"] = ("statistics.distance-correlation", [0], 0, Pair),
            ["distance-correlation/both"] = ("statistics.distance-correlation", [0, 1], 0, Pair),
            ["autocorrelation/series"] = ("statistics.autocorrelation", [0], 0, Series),
            ["linear-slope/both"] = ("statistics.linear-slope", [0, 1], 0, Pair),
            ["linear-slope/x"] = ("statistics.linear-slope", [0], -1, Pair),
            ["linear-slope/y"] = ("statistics.linear-slope", [1], 1, Pair),
            ["linear-intercept/y"] = ("statistics.linear-intercept", [1], 1, Pair),
            ["linear-intercept/x"] = ("statistics.linear-intercept", [0], 0, Pair),
            ["linear-intercept/both"] = ("statistics.linear-intercept", [0, 1], 1, Pair),
            ["standardize/series"] = ("vector.standardize", [0], 0, Single)
        };

    /// <summary>Gets the rule names.</summary>
    public static TheoryData<string> RuleNames => [.. Rules.Keys.Order(StringComparer.Ordinal)];

    /// <summary>
    /// Verifies that with all the sampled inputs, the scaled result is either invalid or exactly the scaled result, and that the
    /// moderate scales (where nothing overflows) give the exact result.
    /// </summary>
    [Theory]
    [MemberData(nameof(RuleNames))]
    public void ScalingByAPowerOfTwoGivesTheScaledResultOrAnInvalidValue(string name)
    {
        ArgumentException.ThrowIfNullOrEmpty(name);
        var (identity, scaled, degree, create) = Rules[name];
        var operation = MathBlockCatalog.Standard.Get(identity);
        var random = new Random(20261101);
        var failures = new List<string>();
        var moderate = 0;
        for (var trial = 0; trial < 60; trial++)
        {
            var inputs = create(random);
            var expected = operation.Evaluate(inputs);
            if (!expected.IsValid)
                continue;
            foreach (var k in new[] { -120, -100, -20, -5, 5, 20, 100, 120 })
            {
                if (!TryScale(inputs, scaled, k, out var scaledInputs) || !TryScaleScalar(ToNumbers(expected), degree * k, out var expectedScaled))
                    continue;
                var actual = operation.Evaluate(scaledInputs);
                if (Math.Abs(k) == 5)
                {
                    moderate++;
                    if (!Same(expectedScaled, actual))
                        failures.Add($"{name} trial {trial} k={k}: {Describe(actual)}, expected {string.Join(',', expectedScaled)}");
                    continue;
                }

                if (!actual.IsValid)
                    continue;
                if (!Same(expectedScaled, actual))
                    failures.Add($"{name} trial {trial} k={k}: valid {Describe(actual)}, expected {string.Join(',', expectedScaled)}");
            }
        }

        Assert.True(moderate > 20, $"Only {moderate} moderate-scale cases ran.");
        Assert.True(failures.Count == 0, $"{failures.Count} cases give a valid result that is not the scaled result; first 5:{Environment.NewLine}{string.Join(Environment.NewLine, failures.Take(5))}");
    }

    /// <summary>Verifies the covariance of a tiny series and an ordinary one, on either side, where products of the unscaled values lose bits.</summary>
    [Fact]
    public void CovarianceOfOneTinySeriesKeepsItsBits()
    {
        float[] first = [3.6569171f, -0.68884182f, 2.0107384f, 2.0215459f, 4f];
        float[] second = [-0.68720317f, -2.3182690f, -2.3723919f, -3.9646437f, -2.7107291f];
        var operation = MathBlockCatalog.Standard.Get("statistics.population-covariance");
        var expected = MathF.ScaleB(operation.Evaluate(MathBlockValue.Vector(first), MathBlockValue.Vector(second)).AsScalar(), -120);
        var tinyFirst = first.Select(value => MathF.ScaleB(value, -120)).ToArray();
        var tinySecond = second.Select(value => MathF.ScaleB(value, -120)).ToArray();

        Assert.True(Same([expected], operation.Evaluate(MathBlockValue.Vector(tinyFirst), MathBlockValue.Vector(second))));
        Assert.True(Same([expected], operation.Evaluate(MathBlockValue.Vector(first), MathBlockValue.Vector(tinySecond))));
    }

    /// <summary>Verifies the intercept of a tiny y against an ordinary x, where products of the unscaled y lose bits.</summary>
    [Fact]
    public void InterceptOfATinyYKeepsItsBits()
    {
        float[] x = [3.9675536f, 2.7237206f, -4f, 0.42302656f];
        float[] y = [3f, 0.40417147f, 2.1174774f, 0.6961565f];
        var operation = MathBlockCatalog.Standard.Get("statistics.linear-intercept");
        var expected = MathF.ScaleB(operation.Evaluate(MathBlockValue.Vector(x), MathBlockValue.Vector(y)).AsScalar(), -120);
        var tiny = y.Select(value => MathF.ScaleB(value, -120)).ToArray();

        Assert.True(Same([expected], operation.Evaluate(MathBlockValue.Vector(x), MathBlockValue.Vector(tiny))));
    }

    /// <summary>Verifies that at ordinary magnitude the covariance, the slope and the intercept have the bits of the plain float formula, with no scale.</summary>
    [Fact]
    public void OrdinaryMagnitudesKeepTheBitsOfThePlainFormula()
    {
        var covariance = MathBlockCatalog.Standard.Get("statistics.population-covariance");
        var slope = MathBlockCatalog.Standard.Get("statistics.linear-slope");
        var intercept = MathBlockCatalog.Standard.Get("statistics.linear-intercept");
        var random = new Random(20261101);
        for (var trial = 0; trial < 200; trial++)
        {
            var inputs = Pair(random);
            float[] x = [.. inputs[0].AsVector()];
            float[] y = [.. inputs[1].AsVector()];
            var plain = PlainCovariance(x, y);

            Assert.True(Same([plain], covariance.Evaluate(inputs)), $"covariance, trial {trial}");
            var plainSlope = plain / PlainCovariance(x, x);
            Assert.True(Same([plainSlope], slope.Evaluate(inputs)), $"slope, trial {trial}");
            Assert.True(Same([(CompensatedSum(y) / y.Length) - (plainSlope * (CompensatedSum(x) / x.Length))], intercept.Evaluate(inputs)), $"intercept, trial {trial}");
        }
    }

    private static float PlainCovariance(float[] left, float[] right)
    {
        var leftMean = CompensatedSum(left) / left.Length;
        var rightMean = CompensatedSum(right) / right.Length;
        var sum = 0f;
        for (var index = 0; index < left.Length; index++)
            sum += (left[index] - leftMean) * (right[index] - rightMean);
        return sum / left.Length;
    }

    private static float CompensatedSum(float[] values)
    {
        var sum = 0f;
        var correction = 0f;
        foreach (var value in values)
        {
            var next = sum + value;
            correction += MathF.Abs(sum) >= MathF.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    private static MathBlockValue[] Pair(Random random)
    {
        var length = 4 + random.Next(6);
        return [Draw(random, length), Draw(random, length)];
    }

    private static MathBlockValue[] Single(Random random) => [Draw(random)];

    private static MathBlockValue[] Series(Random random) => [Draw(random, 6), MathBlockValue.Scalar(1f + random.Next(2))];

    private static MathBlockValue Draw(Random random, int length = -1)
    {
        var count = length > 0 ? length : 4 + random.Next(6);
        var values = new float[count];
        for (var index = 0; index < count; index++)
            values[index] = random.Next(5) == 0 ? MathF.Round((random.NextSingle() - 0.5f) * 10f, MidpointRounding.ToEven) : (random.NextSingle() - 0.5f) * 8f;
        return MathBlockValue.Vector(values);
    }

    private static bool TryScale(MathBlockValue[] inputs, int[] scaled, int k, out MathBlockValue[] result)
    {
        result = (MathBlockValue[])inputs.Clone();
        foreach (var index in scaled)
        {
            var source = inputs[index].AsVector().ToArray();
            var values = new float[source.Length];
            for (var item = 0; item < source.Length; item++)
            {
                if (!TryScaleOne(source[item], k, out values[item]))
                    return false;
            }

            result[index] = MathBlockValue.Vector(values);
        }

        return true;
    }

    private static bool TryScaleScalar(float[] values, float exponent, out float[] result)
    {
        result = new float[values.Length];
        for (var index = 0; index < values.Length; index++)
        {
            if (exponent != MathF.Round(exponent, MidpointRounding.ToEven) || !TryScaleOne(values[index], (int)exponent, out result[index]))
                return false;
        }

        return true;
    }

    // x * 2^exponent when that is exact (no overflow, no subnormal result, no lost bits).
    private static bool TryScaleOne(float value, int exponent, out float result)
    {
        result = value;
        if (value == 0f)
            return true;
        result = MathF.ScaleB(value, exponent);
        return float.IsFinite(result) && Math.Abs(result) >= float.Epsilon * 8388608f && MathF.ScaleB(result, -exponent) == value;
    }

    private static bool Same(float[] expected, MathBlockValue actual)
    {
        if (!actual.IsValid)
            return false;
        var values = ToNumbers(actual);
        return values.Length == expected.Length &&
            values.Zip(expected).All(pair => BitConverter.SingleToInt32Bits(pair.First) == BitConverter.SingleToInt32Bits(pair.Second));
    }

    private static string Describe(MathBlockValue value) =>
        value.IsValid ? string.Join(',', ToNumbers(value)) : "invalid";

    private static float[] ToNumbers(MathBlockValue value) =>
        value.Type.Kind == MathBlockValueKind.Scalar ? [value.AsScalar()] : [.. value.AsVector()];
}
