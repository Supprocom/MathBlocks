using System.Collections;
using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies that the span paths of the reductions return exactly the bits of the enumeration path of pack 0.8.1-local.1
/// (<see cref="MathBlockFrozenReductions"/>), for every container the paths read, and times both.
/// </summary>
public sealed class MathBlockReductionSpanParityTests(ITestOutputHelper output)
{
    private static readonly int[] Lengths = [0, 1, 2, 3, 7, 8, 9, 15, 16, 17, 31, 32, 33, 1023];

    private static readonly (string Name, Func<IReadOnlyList<float>, float> Actual, Func<IReadOnlyList<float>, float> Frozen)[] Reductions =
    [
        ("Sum", MathBlockVectorMath.Sum, MathBlockFrozenReductions.Sum),
        ("Mean", MathBlockVectorMath.Mean, MathBlockFrozenReductions.Mean),
        ("L1Norm", MathBlockVectorMath.L1Norm, MathBlockFrozenReductions.L1Norm),
        ("PopulationVariance", MathBlockStatistics.PopulationVariance, MathBlockFrozenReductions.PopulationVariance),
        ("Dot", values => MathBlockVectorMath.Dot(values, Rotate(values)), values => MathBlockFrozenReductions.Dot(values, Rotate(values))),
        ("Maximum", MathBlockVectorMath.Maximum, MathBlockFrozenReductions.Maximum),
        ("Minimum", MathBlockVectorMath.Minimum, MathBlockFrozenReductions.Minimum),
        ("Product", MathBlockVectorMath.Product, MathBlockFrozenReductions.Product),
        ("PopulationSkewness", MathBlockStatistics.PopulationSkewness, MathBlockFrozenReductions.PopulationSkewness),
        ("PopulationExcessKurtosis", MathBlockStatistics.PopulationExcessKurtosis, MathBlockFrozenReductions.PopulationExcessKurtosis),
        ("PopulationCovariance", values => MathBlockStatistics.PopulationCovariance(values, Rotate(values)), values => MathBlockFrozenReductions.PopulationCovariance(values, Rotate(values))),
        ("WeightedPopulationVariance", values => MathBlockStatistics.WeightedPopulationVariance(values, Rotate(values)), values => MathBlockFrozenReductions.WeightedPopulationVariance(values, Rotate(values))),
        ("StandardizeChecksum", values => Checksum(MathBlockVectorMath.Standardize(values)), values => Checksum(MathBlockFrozenReductions.Standardize(values))),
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
        yield return ("subnormal", Enumerable.Range(0, length).Select(index => BitConverter.Int32BitsToSingle((index % 2 == 0 ? 1 : -1) * (1 + index % 7))).ToArray());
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

    private static void AssertIdentical(string context, float[] values, bool finite)
    {
        foreach (var (name, actual, frozen) in Reductions)
        {
            var expected = Outcome(frozen, values);
            Assert.True(string.Equals(expected, Outcome(actual, values), StringComparison.Ordinal), $"{name} on float[] {context}");
            Assert.True(string.Equals(expected, Outcome(actual, new List<float>(values)), StringComparison.Ordinal), $"{name} on List<float> {context}");
            Assert.True(string.Equals(expected, Outcome(actual, new ListView(values)), StringComparison.Ordinal), $"{name} on the interface fallback {context}");
            if (finite)
                Assert.True(string.Equals(expected, Outcome(actual, MathBlockValue.Vector(values).AsVector()), StringComparison.Ordinal), $"{name} on MathBlockVector {context}");
            Assert.True(string.Equals(expected, Outcome(actual, OwnedVector(values)), StringComparison.Ordinal), $"{name} on an owned MathBlockVector {context}");
        }
    }

    /// <summary>Every changed reduction is bit-identical to the frozen enumeration path across the class matrix and lengths.</summary>
    [Fact]
    public void SpanPathsAreBitIdenticalToTheFrozenEnumerationPath()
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
        foreach (var (name, actual, frozen) in Reductions)
        {
            var expected = Outcome(frozen, values);
            Assert.True(string.Equals(expected, Outcome(actual, values), StringComparison.Ordinal), $"{name} on float[]");
            Assert.True(string.Equals(expected, Outcome(actual, OwnedVector(values)), StringComparison.Ordinal), $"{name} on MathBlockVector");
            Assert.True(string.Equals(expected, Outcome(actual, new ListView(values)), StringComparison.Ordinal), $"{name} on the interface fallback");
        }
    }

    /// <summary>The public catalog operations give the bits of the frozen path, valid exactly when the frozen result is finite.</summary>
    [Fact]
    public void CatalogEvaluateIsBitIdenticalToTheFrozenPath()
    {
        var operations = new (string Identifier, Func<IReadOnlyList<float>, float> Frozen)[]
        {
            ("vector.sum", MathBlockFrozenReductions.Sum),
            ("vector.mean", MathBlockFrozenReductions.Mean),
            ("vector.l1-norm", MathBlockFrozenReductions.L1Norm),
            ("statistics.population-variance", MathBlockFrozenReductions.PopulationVariance),
            ("vector.maximum", MathBlockFrozenReductions.Maximum),
            ("vector.minimum", MathBlockFrozenReductions.Minimum),
            ("vector.product", MathBlockFrozenReductions.Product),
            ("statistics.population-skewness", MathBlockFrozenReductions.PopulationSkewness),
            ("statistics.population-excess-kurtosis", MathBlockFrozenReductions.PopulationExcessKurtosis),
        };
        var lengths = Lengths.Where(length => length > 0).Append(100_000).ToArray();
        foreach (var length in lengths)
        {
            foreach (var (fill, values) in FiniteFills(length))
            {
                var input = MathBlockValue.VectorOwned(values.ToArray(), default);
                foreach (var (identifier, frozen) in operations)
                {
                    var expected = frozen(values);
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

                foreach (var (identifier, frozen) in new (string, Func<IReadOnlyList<float>, IReadOnlyList<float>, float>)[]
                {
                    ("statistics.population-covariance", MathBlockFrozenReductions.PopulationCovariance),
                    ("statistics.weighted-population-variance", MathBlockFrozenReductions.WeightedPopulationVariance),
                })
                {
                    var expected = frozen(values, values);
                    var result = MathBlockCatalog.Standard.Get(identifier).Evaluate(input, input);
                    Assert.Equal(float.IsFinite(expected), result.IsValid);
                    if (result.IsValid)
                        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(result.AsScalar()));
                }

                var standardized = MathBlockCatalog.Standard.Get("vector.standardize").Evaluate(input);
                var standardizedExpected = MathBlockFrozenReductions.Standardize(values);
                Assert.Equal(standardizedExpected.All(float.IsFinite), standardized.IsValid);
                if (standardized.IsValid)
                    Assert.True(standardizedExpected.Select(BitConverter.SingleToInt32Bits).SequenceEqual(standardized.AsVector().Select(BitConverter.SingleToInt32Bits)));

                var dot = MathBlockCatalog.Standard.Get("vector.dot").Evaluate(input, input);
                var dotExpected = MathBlockFrozenReductions.Dot(values, values);
                Assert.Equal(float.IsFinite(dotExpected), dot.IsValid);
                if (dot.IsValid)
                    Assert.Equal(BitConverter.SingleToInt32Bits(dotExpected), BitConverter.SingleToInt32Bits(dot.AsScalar()));
            }
        }
    }

    /// <summary>
    /// Times the frozen enumeration path against the new path at 1M rows, best of 7 after a warm-up, and asserts the new
    /// path is at most 5 percent slower. The numbers are indicative on a loaded machine.
    /// </summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void NewPathIsNotSlowerThanTheFrozenEnumerationPath()
    {
        const int rows = 1_000_000;
        var random = new Random(20_261_201);
        var values = new float[rows];
        for (var index = 0; index < rows; index++)
            values[index] = (float)((random.NextDouble() * 2 - 1) * 100);
        var vector = OwnedVector(values);
        var cases = new (string Name, Func<IReadOnlyList<float>, float> Old, Func<IReadOnlyList<float>, float> New)[]
        {
            ("Sum", MathBlockFrozenReductions.Sum, MathBlockVectorMath.Sum),
            ("PopulationVariance", MathBlockFrozenReductions.PopulationVariance, MathBlockStatistics.PopulationVariance),
            ("L1Norm", MathBlockFrozenReductions.L1Norm, MathBlockVectorMath.L1Norm),
        };
        foreach (var (name, oldPath, newPath) in cases)
        {
            var sink = oldPath(vector) + newPath(vector);
            var oldBest = double.MaxValue;
            var newBest = double.MaxValue;
            for (var repeat = 0; repeat < 7; repeat++)
            {
                var watch = Stopwatch.StartNew();
                sink += oldPath(vector);
                oldBest = Math.Min(oldBest, watch.Elapsed.TotalMilliseconds);
                watch.Restart();
                sink += newPath(vector);
                newBest = Math.Min(newBest, watch.Elapsed.TotalMilliseconds);
            }

            output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{name}: old {oldBest:F3} ms, new {newBest:F3} ms, ratio {newBest / oldBest:F3} (sink {sink})"));
            Assert.True(newBest <= oldBest * 1.05, $"{name}: new {newBest} ms exceeds old {oldBest} ms by more than 5 percent.");
        }
    }

    // A list that is neither an array, a List<float> nor a MathBlockVector, so the interface fallback runs.
    private sealed class ListView(float[] values) : IReadOnlyList<float>
    {
        public int Count => values.Length;

        public float this[int index] => values[index];

        public IEnumerator<float> GetEnumerator() => ((IEnumerable<float>)values).GetEnumerator();

        IEnumerator IEnumerable.GetEnumerator() => values.GetEnumerator();
    }
}
