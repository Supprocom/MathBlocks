using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies that every reduction returns the same bits for every vector construction path, that the catalog operation
/// matches the CUDA contract CoreCLR evaluator bit for bit, and that every reduction agrees with the textbook formula computed in double.
/// </summary>
public sealed class MathBlockReductionSpanParityTests
{
    private static readonly int[] Lengths = [0, 1, 2, 3, 7, 8, 9, 15, 16, 17, 31, 32, 33, 1023];

    private static readonly (string Name, string Identifier, bool Binary)[] Reductions =
    [
        ("Sum", "vector.sum", false),
        ("Mean", "vector.mean", false),
        ("L1Norm", "vector.l1-norm", false),
        ("PopulationVariance", "statistics.population-variance", false),
        ("Dot", "vector.dot", true),
        ("Maximum", "vector.maximum", false),
        ("Minimum", "vector.minimum", false),
        ("Product", "vector.product", false),
        ("PopulationSkewness", "statistics.population-skewness", false),
        ("PopulationExcessKurtosis", "statistics.population-excess-kurtosis", false),
        ("PopulationCovariance", "statistics.population-covariance", true),
        ("WeightedMean", "statistics.weighted-mean", true),
        ("WeightedPopulationVariance", "statistics.weighted-population-variance", true),
        ("StandardizeChecksum", "vector.standardize", false),
    ];

    // Folds every element's bits into one float-typed value, so the elementwise result is compared through the same
    // harness: a position-dependent hash of the bit patterns, so any single differing bit changes it.
    private static float Checksum(MathBlockVector values)
    {
        var hash = 17u;
        foreach (var value in values)
            hash = unchecked((hash * 31u) + BitConverter.SingleToUInt32Bits(value));
        return BitConverter.UInt32BitsToSingle(hash);
    }

    private static float[] Rotate(float[] values)
    {
        var result = new float[values.Length];
        for (var index = 0; index < result.Length; index++)
            result[index] = values[(index + 1) % result.Length];
        return result;
    }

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

    // The result bits (or checksum bits for vector outputs), or "invalid" when the operation refuses the input.
    private static string Outcome(MathBlockValue value)
    {
        if (!value.IsValid)
            return "invalid";
        var scalar = value.Type.Kind == MathBlockValueKind.Vector ? Checksum(value.AsVector()) : value.AsScalar();
        return BitConverter.SingleToInt32Bits(scalar).ToString("x8", CultureInfo.InvariantCulture);
    }

    private static string EvaluateOutcome(string identifier, bool binary, MathBlockValue input, MathBlockValue rotated)
    {
        var operation = MathBlockCatalog.Standard.Get(identifier);
        var result = binary ? operation.Evaluate([input, rotated]) : operation.Evaluate([input]);
        return Outcome(result);
    }

    private static IEnumerable<(string Name, MathBlockValue Value)> VectorRepresentations(float[] values)
    {
        yield return ("float[]", MathBlockValue.Vector(values));
        yield return ("List<float>", MathBlockValue.Vector(new List<float>(values)));
        yield return ("ReadOnlyCollection<float>", MathBlockValue.Vector(Array.AsReadOnly(values)));
        yield return ("VectorOwned", MathBlockValue.VectorOwned(values.ToArray(), default));
    }

    private static void AssertIdentical(string context, float[] values)
    {
        var rotated = MathBlockValue.Vector(Rotate(values));
        foreach (var (name, identifier, binary) in Reductions)
        {
            var expected = EvaluateOutcome(identifier, binary, MathBlockValue.Vector(values), rotated);
            foreach (var (kind, container) in VectorRepresentations(values))
                Assert.True(string.Equals(expected, EvaluateOutcome(identifier, binary, container, rotated), StringComparison.Ordinal), $"{name} on {kind} {context}");
        }
    }

    /// <summary>Every reduction gives the same bits for every vector container across the class matrix and lengths.</summary>
    [Fact]
    public void EveryContainerGivesTheSameBits()
    {
        foreach (var length in Lengths)
        {
            foreach (var (name, values) in FiniteFills(length))
                AssertIdentical($"{name} length {length}", values);
            foreach (var (_, values) in NonFiniteFills(length))
            {
                Assert.Throws<ArgumentException>(() => MathBlockValue.Vector(values));
                Assert.Throws<ArgumentException>(() => MathBlockValue.VectorOwned(values.ToArray(), default));
                var invalid = MathBlockValue.Invalid(MathBlockType.Vector(length: length), "Non-finite value.");
                foreach (var (_, identifier, binary) in Reductions)
                    Assert.Equal("invalid", EvaluateOutcome(identifier, binary, invalid, invalid));
            }
        }
    }

    /// <summary>A 4,194,304-element fixed-seed random series is bit-identical for every reduction and vector representation.</summary>
    [Fact]
    public void LargeRandomSeriesIsBitIdentical()
    {
        var random = new Random(20_261_201);
        var values = new float[4_194_304];
        for (var index = 0; index < values.Length; index++)
            values[index] = (float)((random.NextDouble() * 2 - 1) * 1000);
        var fromArray = MathBlockValue.Vector(values);
        var owned = MathBlockValue.VectorOwned(values.ToArray(), default);
        var readOnly = MathBlockValue.Vector(Array.AsReadOnly(values));
        var rotated = MathBlockValue.Vector(Rotate(values));
        foreach (var (name, identifier, binary) in Reductions)
        {
            var expected = EvaluateOutcome(identifier, binary, fromArray, rotated);
            Assert.True(string.Equals(expected, EvaluateOutcome(identifier, binary, owned, rotated), StringComparison.Ordinal), $"{name} on VectorOwned");
            Assert.True(string.Equals(expected, EvaluateOutcome(identifier, binary, readOnly, rotated), StringComparison.Ordinal), $"{name} on ReadOnlyCollection");
        }
    }

    /// <summary>The public catalog operations give the exact bits of the CUDA contract CoreCLR evaluator.</summary>
    [Fact]
    public void CatalogEvaluateIsBitIdenticalToTheStaticMethods()
    {
        var unaryIdentifiers = new[]
        {
            "vector.sum",
            "vector.mean",
            "vector.l1-norm",
            "statistics.population-variance",
            "vector.maximum",
            "vector.minimum",
            "vector.product",
            "statistics.population-skewness",
            "statistics.population-excess-kurtosis",
        };
        var binaryIdentifiers = new[]
        {
            "statistics.population-covariance",
            "statistics.weighted-mean",
            "statistics.weighted-population-variance",
            "vector.dot",
        };
        var lengths = Lengths.Where(length => length > 0).Append(100_000).ToArray();
        foreach (var length in lengths)
        {
            foreach (var (_, values) in FiniteFills(length))
            {
                var input = MathBlockValue.VectorOwned(values.ToArray(), default);
                foreach (var identifier in unaryIdentifiers)
                {
                    var expected = MathBlockCudaDeviceModule.GetOperation($"{identifier}@1").EvaluateCoreCLR([input]);
                    var result = MathBlockCatalog.Standard.Get(identifier).Evaluate([input]);
                    Assert.Equal(expected.IsValid, result.IsValid);
                    if (result.IsValid)
                        Assert.Equal(BitConverter.SingleToInt32Bits(expected.AsScalar()), BitConverter.SingleToInt32Bits(result.AsScalar()));
                }

                foreach (var identifier in binaryIdentifiers)
                {
                    var expected = MathBlockCudaDeviceModule.GetOperation($"{identifier}@1").EvaluateCoreCLR([input, input]);
                    var result = MathBlockCatalog.Standard.Get(identifier).Evaluate([input, input]);
                    Assert.Equal(expected.IsValid, result.IsValid);
                    if (result.IsValid)
                        Assert.Equal(BitConverter.SingleToInt32Bits(expected.AsScalar()), BitConverter.SingleToInt32Bits(result.AsScalar()));
                }

                var standardized = MathBlockCatalog.Standard.Get("vector.standardize").Evaluate([input]);
                var standardizedExpected = MathBlockCudaDeviceModule.GetOperation("vector.standardize@1").EvaluateCoreCLR([input]);
                Assert.Equal(standardizedExpected.IsValid, standardized.IsValid);
                if (standardized.IsValid)
                    Assert.True(standardizedExpected.AsVector().Select(BitConverter.SingleToInt32Bits).SequenceEqual(standardized.AsVector().Select(BitConverter.SingleToInt32Bits)));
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

    private static float Scalar(string identifier, MathBlockValue input) =>
        MathBlockCatalog.Standard.Get(identifier).Evaluate([input]).AsScalar();

    private static float Scalar(string identifier, MathBlockValue left, MathBlockValue right) =>
        MathBlockCatalog.Standard.Get(identifier).Evaluate([left, right]).AsScalar();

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
            var xValue = MathBlockValue.Vector(x);
            var yValue = MathBlockValue.Vector(y);
            var wValue = MathBlockValue.Vector(w);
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
            AssertNear("Sum", length, sum, Scalar("vector.sum", xValue), l1);
            AssertNear("Mean", length, mean, Scalar("vector.mean", xValue), l1 / length);
            AssertNear("L1Norm", length, l1, Scalar("vector.l1-norm", xValue), l1);

            // Dot: the terms x y. Product: its one term.
            AssertNear("Dot", length, indices.Sum(i => (double)x[i] * y[i]), Scalar("vector.dot", xValue, yValue), indices.Sum(i => Math.Abs((double)x[i] * y[i])));
            AssertNear("Product", length, product, Scalar("vector.product", xValue), Math.Abs(product));
            Assert.Equal(x.Max(), Scalar("vector.maximum", xValue));
            Assert.Equal(x.Min(), Scalar("vector.minimum", xValue));

            // Variance: the squared differences / n. Covariance: the products of the two differences / n.
            AssertNear("PopulationVariance", length, variance, Scalar("statistics.population-variance", xValue), variance);
            AssertNear(
                "PopulationCovariance",
                length,
                indices.Sum(i => (x[i] - mean) * (y[i] - meanY)) / length,
                Scalar("statistics.population-covariance", xValue, yValue),
                indices.Sum(i => Math.Abs((x[i] - mean) * (y[i] - meanY))) / length);

            // Skewness: the cubed differences / n / deviation^3. Kurtosis: the fourth powers / n / variance^2, and 3.
            AssertNear("PopulationSkewness", length, third / Math.Pow(deviation, 3), Scalar("statistics.population-skewness", xValue), absoluteThird / Math.Pow(deviation, 3));
            AssertNear(
                "PopulationExcessKurtosis",
                length,
                fourth / (variance * variance) - 3,
                Scalar("statistics.population-excess-kurtosis", xValue),
                fourth / (variance * variance) + 3);

            // Weighted mean: the terms w x / sum of w. Weighted variance: w times the squared differences / sum of w.
            AssertNear("WeightedMean", length, weightedMean, Scalar("statistics.weighted-mean", xValue, wValue), indices.Sum(i => Math.Abs((double)w[i] * x[i])) / weight);
            var weightedVariance = indices.Sum(i => w[i] * Math.Pow(x[i] - weightedMean, 2)) / weight;
            AssertNear("WeightedPopulationVariance", length, weightedVariance, Scalar("statistics.weighted-population-variance", xValue, wValue), weightedVariance);

            // Standardize: the terms x / deviation and mean / deviation of each element.
            var standardized = MathBlockCatalog.Standard.Get("vector.standardize").Evaluate([xValue]).AsVector();
            Assert.Equal(length, standardized.Count);
            foreach (var i in indices)
                AssertNear($"Standardize[{i}]", length, (x[i] - mean) / deviation, standardized[i], (Math.Abs((double)x[i]) + Math.Abs(mean)) / deviation);
        }
    }
}
