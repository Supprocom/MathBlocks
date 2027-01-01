using System.Globalization;
using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies that every reduction returns the same bits for every container its span path reads, that the catalog operation
/// returns the bits of the static method, and that the static method agrees with the textbook formula computed in double.
/// </summary>
public sealed class MathBlockReductionSpanParityTests
{
    private static readonly int[] Lengths = [0, 1, 2, 3, 7, 8, 9, 15, 16, 17, 31, 32, 33, 1023];

    private static readonly (string Name, Func<IReadOnlyList<float>, float> Function)[] Reductions =
    [
        ("Sum", MathBlockVectorMath.Sum),
        ("Mean", MathBlockVectorMath.Mean),
        ("L1Norm", MathBlockVectorMath.L1Norm),
        ("PopulationVariance", MathBlockStatistics.PopulationVariance),
        ("Dot", values => MathBlockVectorMath.Dot(values, Rotate(values))),
        ("Maximum", MathBlockVectorMath.Maximum),
        ("Minimum", MathBlockVectorMath.Minimum),
        ("Product", MathBlockVectorMath.Product),
        ("PopulationSkewness", MathBlockStatistics.PopulationSkewness),
        ("PopulationExcessKurtosis", MathBlockStatistics.PopulationExcessKurtosis),
        ("PopulationCovariance", values => MathBlockStatistics.PopulationCovariance(values, Rotate(values))),
        ("WeightedMean", values => MathBlockStatistics.WeightedMean(values, Rotate(values))),
        ("WeightedPopulationVariance", values => MathBlockStatistics.WeightedPopulationVariance(values, Rotate(values))),
        ("StandardizeChecksum", values => Checksum(MathBlockVectorMath.Standardize(values))),
    ];

    // Folds every element's bits into one float-typed value, so the elementwise result is compared through the same
    // harness: a position-dependent hash of the bit patterns, so any single differing bit changes it.
    private static float Checksum(float[] values)
    {
        var hash = 17u;
        foreach (var value in values)
            hash = unchecked((hash * 31u) + BitConverter.SingleToUInt32Bits(value));
        return BitConverter.UInt32BitsToSingle(hash);
    }

    private static float[] Rotate(IReadOnlyList<float> values)
    {
        var result = new float[values.Count];
        for (var index = 0; index < result.Length; index++)
            result[index] = values[(index + 1) % result.Length];
        return result;
    }

    private static MathBlockVector OwnedVector(float[] values) =>
        (MathBlockVector)typeof(MathBlockVector)
            .GetConstructor(BindingFlags.Instance | BindingFlags.NonPublic, [typeof(float[]), typeof(bool)])!
            .Invoke([values, true]);

    private static IEnumerable<(string Name, float[] Values)> FiniteFills(int length)
    {
        var random = new Random(20_261_201 + length);
        float Next() => (float)((random.NextDouble() * 2 - 1) * Math.Pow(10, random.Next(-6, 7)));
        yield return ("random", Enumerable.Range(0, length).Select(_ => Next()).ToArray());
        yield return ("zeros", Enumerable.Range(0, length).Select(index => index % 3 == 0 ? -0f : 0f).ToArray());
        yield return ("subnormal", Enumerable.Range(0, length).Select(index => BitConverter.UInt32BitsToSingle((uint)(1 + index % 7) | (index % 2 == 0 ? 0u : 0x8000_0000u))).ToArray());
        yield return ("max", Enumerable.Range(0, length).Select(index => index % 2 == 0 ? float.MaxValue : -float.MaxValue).ToArray());
        yield return ("max-same-sign", Enumerable.Range(0, length).Select(_ => float.MaxValue).ToArray());
        yield return ("alternating", Enumerable.Range(0, length).Select(index => index % 2 == 0 ? 0.1f * (index + 1) : -0.1f * index).ToArray());
        yield return ("cancellation", Enumerable.Range(0, length).Select(index => (index % 3) switch { 0 => 1e8f, 1 => 1f, _ => -1e8f }).ToArray());
        yield return ("tiny-and-huge", Enumerable.Range(0, length).Select(index => index % 2 == 0 ? 1e-30f : 1e30f).ToArray());
    }

    private static IEnumerable<(string Name, float[] Values)> NonFiniteFills(int length)
    {
        if (length == 0)
            yield break;
        foreach (var (name, bad) in new[] { ("nan", float.NaN), ("pos-inf", float.PositiveInfinity), ("neg-inf", float.NegativeInfinity) })
        {
            foreach (var position in new[] { 0, length / 2, length - 1 }.Distinct())
            {
                var values = new float[length];
                for (var index = 0; index < length; index++)
                    values[index] = (index % 5) - 2f;
                values[position] = bad;
                yield return ($"{name}@{position}", values);
            }
        }

        if (length >= 2)
        {
            var mixed = new float[length];
            for (var index = 0; index < length; index++)
                mixed[index] = index + 1f;
            mixed[0] = float.PositiveInfinity;
            mixed[length - 1] = float.NegativeInfinity;
            yield return ("inf-minus-inf", mixed);
        }
    }

    // The result bits, or the type of the exception the call throws.
    private static string Outcome(Func<IReadOnlyList<float>, float> function, IReadOnlyList<float> values)
    {
        try
        {
            return BitConverter.SingleToInt32Bits(function(values)).ToString("x8", CultureInfo.InvariantCulture);
        }
        catch (ArgumentException exception)
        {
            return exception.GetType().Name;
        }
        catch (IndexOutOfRangeException exception)
        {
            return exception.GetType().Name;
        }
    }

    // The float[], a List<float>, a read-only list outside the span paths, and the two kinds of MathBlockVector (only an
    // owned one can hold values that are not finite).
    private static IEnumerable<(string Name, IReadOnlyList<float> Values)> Containers(float[] values, bool finite)
    {
        yield return ("float[]", values);
        yield return ("List<float>", new List<float>(values));
        yield return ("the interface fallback", Array.AsReadOnly(values));
        if (finite)
            yield return ("MathBlockVector", MathBlockValue.Vector(values).AsVector());
        yield return ("an owned MathBlockVector", OwnedVector(values));
    }

    private static void AssertIdentical(string context, float[] values, bool finite)
    {
        foreach (var (name, function) in Reductions)
        {
            var ofArray = Outcome(function, values);
            foreach (var (kind, container) in Containers(values, finite))
            {
                // An empty list has no maximum or minimum: each container throws what its own indexer throws.
                var expected = values.Length == 0 && (string.Equals(name, "Maximum", StringComparison.Ordinal) || string.Equals(name, "Minimum", StringComparison.Ordinal)) ? Outcome(items => items[0], container) : ofArray;
                Assert.True(string.Equals(expected, Outcome(function, container), StringComparison.Ordinal), $"{name} on {kind} {context}");
            }
        }
    }

    /// <summary>Every reduction gives the same bits, or throws, alike for every container across the class matrix and lengths.</summary>
    [Fact]
    public void EveryContainerGivesTheSameBits()
    {
        foreach (var length in Lengths)
        {
            foreach (var (name, values) in FiniteFills(length))
                AssertIdentical($"{name} length {length}", values, finite: true);
            foreach (var (name, values) in NonFiniteFills(length))
                AssertIdentical($"{name} length {length}", values, finite: false);
        }
    }

    /// <summary>A 4,194,304-element fixed-seed random series is bit-identical for every reduction and container.</summary>
    [Fact]
    public void LargeRandomSeriesIsBitIdentical()
    {
        var random = new Random(20_261_201);
        var values = new float[4_194_304];
        for (var index = 0; index < values.Length; index++)
            values[index] = (float)((random.NextDouble() * 2 - 1) * 1000);
        var vector = OwnedVector(values);
        var list = Array.AsReadOnly(values);
        foreach (var (name, function) in Reductions)
        {
            var expected = Outcome(function, values);
            Assert.True(string.Equals(expected, Outcome(function, vector), StringComparison.Ordinal), $"{name} on MathBlockVector");
            Assert.True(string.Equals(expected, Outcome(function, list), StringComparison.Ordinal), $"{name} on the interface fallback");
        }
    }

    /// <summary>The public catalog operations give the bits of the static methods, valid exactly when the static result is finite.</summary>
    [Fact]
    public void CatalogEvaluateIsBitIdenticalToTheStaticMethods()
    {
        var operations = new (string Identifier, Func<IReadOnlyList<float>, float> Function)[]
        {
            ("vector.sum", MathBlockVectorMath.Sum),
            ("vector.mean", MathBlockVectorMath.Mean),
            ("vector.l1-norm", MathBlockVectorMath.L1Norm),
            ("statistics.population-variance", MathBlockStatistics.PopulationVariance),
            ("vector.maximum", MathBlockVectorMath.Maximum),
            ("vector.minimum", MathBlockVectorMath.Minimum),
            ("vector.product", MathBlockVectorMath.Product),
            ("statistics.population-skewness", MathBlockStatistics.PopulationSkewness),
            ("statistics.population-excess-kurtosis", MathBlockStatistics.PopulationExcessKurtosis),
        };
        var lengths = Lengths.Where(length => length > 0).Append(100_000).ToArray();
        foreach (var length in lengths)
        {
            foreach (var (fill, values) in FiniteFills(length))
            {
                var input = MathBlockValue.VectorOwned(values.ToArray(), default);
                foreach (var (identifier, function) in operations)
                {
                    var expected = function(values);
                    var result = MathBlockCatalog.Standard.Get(identifier).Evaluate(input);
                    var context = $"{identifier} {fill} length {length}";
                    if (float.IsFinite(expected))
                    {
                        Assert.True(result.IsValid, context);
                        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(result.AsScalar()));
                    }
                    else
                    {
                        Assert.False(result.IsValid, context);
                    }
                }

                foreach (var (identifier, function) in new (string, Func<IReadOnlyList<float>, IReadOnlyList<float>, float>)[]
                {
                    ("statistics.population-covariance", MathBlockStatistics.PopulationCovariance),
                    ("statistics.weighted-mean", MathBlockStatistics.WeightedMean),
                    ("statistics.weighted-population-variance", MathBlockStatistics.WeightedPopulationVariance),
                })
                {
                    var expected = function(values, values);
                    var result = MathBlockCatalog.Standard.Get(identifier).Evaluate(input, input);
                    Assert.Equal(float.IsFinite(expected), result.IsValid);
                    if (result.IsValid)
                        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(result.AsScalar()));
                }

                var standardized = MathBlockCatalog.Standard.Get("vector.standardize").Evaluate(input);
                var standardizedExpected = MathBlockVectorMath.Standardize(values);
                Assert.Equal(standardizedExpected.All(float.IsFinite), standardized.IsValid);
                if (standardized.IsValid)
                    Assert.True(standardizedExpected.Select(BitConverter.SingleToInt32Bits).SequenceEqual(standardized.AsVector().Select(BitConverter.SingleToInt32Bits)));

                var dot = MathBlockCatalog.Standard.Get("vector.dot").Evaluate(input, input);
                var dotExpected = MathBlockVectorMath.Dot(values, values);
                Assert.Equal(float.IsFinite(dotExpected), dot.IsValid);
                if (dot.IsValid)
                    Assert.Equal(BitConverter.SingleToInt32Bits(dotExpected), BitConverter.SingleToInt32Bits(dot.AsScalar()));
            }
        }
    }

    // Magnitudes from 1e-3 to 1e3 in reciprocal pairs, so a product of any length stays in the range of a float.
    private static float[] OrdinaryFill(Random random, int length, bool signed)
    {
        var values = new float[length];
        for (var index = 0; index < length; index++)
        {
            var magnitude = index % 2 == 0 ? (float)Math.Pow(10, random.NextDouble() * 6 - 3) : 1f / MathF.Abs(values[index - 1]);
            values[index] = signed && random.Next(2) == 0 ? -magnitude : magnitude;
        }

        return values;
    }

    // The bound of a float result: 8 * length units of 2^-24 of the sum of the absolute terms of its formula.
    private static void AssertNear(string name, int length, double expected, float actual, double absoluteTerms) =>
        Assert.True(
            Math.Abs(actual - expected) <= 8.0 * length * Math.ScaleB(1.0, -24) * absoluteTerms,
            $"{name} length {length}: {actual:R} is not {expected:R}");

    /// <summary>Holds each of the 14 reductions to its textbook formula computed in double, on fills of ordinary size.</summary>
    [Fact]
    public void EveryReductionMatchesItsTextbookFormulaInDouble()
    {
        foreach (var length in new[] { 2, 3, 8, 17, 1023 })
        {
            var random = new Random(20_270_101 + length);
            var x = OrdinaryFill(random, length, signed: true);
            var y = OrdinaryFill(random, length, signed: true);
            var w = OrdinaryFill(random, length, signed: false);
            var indices = Enumerable.Range(0, length).ToArray();

            var sum = indices.Sum(i => (double)x[i]);
            var l1 = indices.Sum(i => Math.Abs((double)x[i]));
            var mean = sum / length;
            var meanY = indices.Sum(i => (double)y[i]) / length;
            var variance = indices.Sum(i => Math.Pow(x[i] - mean, 2)) / length;
            var third = indices.Sum(i => Math.Pow(x[i] - mean, 3)) / length;
            var absoluteThird = indices.Sum(i => Math.Pow(Math.Abs(x[i] - mean), 3)) / length;
            var fourth = indices.Sum(i => Math.Pow(x[i] - mean, 4)) / length;
            var deviation = Math.Sqrt(variance);
            var product = indices.Aggregate(1.0, (running, i) => running * x[i]);
            var weight = indices.Sum(i => (double)w[i]);
            var weightedMean = indices.Sum(i => (double)w[i] * x[i]) / weight;

            // Sum, mean and L1 norm: the terms x, x / n and x.
            AssertNear("Sum", length, sum, MathBlockVectorMath.Sum(x), l1);
            AssertNear("Mean", length, mean, MathBlockVectorMath.Mean(x), l1 / length);
            AssertNear("L1Norm", length, l1, MathBlockVectorMath.L1Norm(x), l1);

            // Dot: the terms x y. Product: its one term.
            AssertNear("Dot", length, indices.Sum(i => (double)x[i] * y[i]), MathBlockVectorMath.Dot(x, y), indices.Sum(i => Math.Abs((double)x[i] * y[i])));
            AssertNear("Product", length, product, MathBlockVectorMath.Product(x), Math.Abs(product));
            Assert.Equal(x.Max(), MathBlockVectorMath.Maximum(x));
            Assert.Equal(x.Min(), MathBlockVectorMath.Minimum(x));

            // Variance: the squared differences / n. Covariance: the products of the two differences / n.
            AssertNear("PopulationVariance", length, variance, MathBlockStatistics.PopulationVariance(x), variance);
            AssertNear(
                "PopulationCovariance",
                length,
                indices.Sum(i => (x[i] - mean) * (y[i] - meanY)) / length,
                MathBlockStatistics.PopulationCovariance(x, y),
                indices.Sum(i => Math.Abs((x[i] - mean) * (y[i] - meanY))) / length);

            // Skewness: the cubed differences / n / deviation^3. Kurtosis: the fourth powers / n / variance^2, and 3.
            AssertNear("PopulationSkewness", length, third / Math.Pow(deviation, 3), MathBlockStatistics.PopulationSkewness(x), absoluteThird / Math.Pow(deviation, 3));
            AssertNear(
                "PopulationExcessKurtosis",
                length,
                fourth / (variance * variance) - 3,
                MathBlockStatistics.PopulationExcessKurtosis(x),
                fourth / (variance * variance) + 3);

            // Weighted mean: the terms w x / sum of w. Weighted variance: w times the squared differences / sum of w.
            AssertNear("WeightedMean", length, weightedMean, MathBlockStatistics.WeightedMean(x, w), indices.Sum(i => Math.Abs((double)w[i] * x[i])) / weight);
            var weightedVariance = indices.Sum(i => w[i] * Math.Pow(x[i] - weightedMean, 2)) / weight;
            AssertNear("WeightedPopulationVariance", length, weightedVariance, MathBlockStatistics.WeightedPopulationVariance(x, w), weightedVariance);

            // Standardize: the terms x / deviation and mean / deviation of each element.
            var standardized = MathBlockVectorMath.Standardize(x);
            Assert.Equal(length, standardized.Length);
            foreach (var i in indices)
                AssertNear($"Standardize[{i}]", length, (x[i] - mean) / deviation, standardized[i], (Math.Abs((double)x[i]) + Math.Abs(mean)) / deviation);
        }
    }
}
