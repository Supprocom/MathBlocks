using System.Globalization;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The masked order statistics (vector.median, vector.quantile, statistics.interquartile-range,
/// statistics.median-absolute-deviation, vector.rank) against the direct reference: the source on the present values of each window.
/// </summary>
public sealed class MathBlockWindowMaskedOrderStatisticTests
{
    private const float Fill = -777.25f;

    // Three groups of rows at every width of the test (MathBlockOrderRows takes at least 4096 rows per group).
    private const int Count = 9_000;

    /// <summary>Verifies the bits of the rows and of their validity with no, some, alternating, long runs of and only absent slots.</summary>
    [Theory]
    [InlineData("vector.median", 0.5f)]
    [InlineData("vector.quantile", 0f)]
    [InlineData("vector.quantile", 0.3333f)]
    [InlineData("vector.quantile", 0.9f)]
    [InlineData("vector.quantile", 1f)]
    [InlineData("vector.quantile", 1.5f)]
    [InlineData("statistics.interquartile-range", 0.5f)]
    [InlineData("statistics.median-absolute-deviation", 0.5f)]
    [InlineData("vector.rank", 0.5f)]
    public void RowsHaveTheBitsOfTheDirectReference(string source, float probability)
    {
        foreach (var width in new[] { 1, 2, 3, 12, 89, 300 })
        {
            for (var pattern = 0; pattern < 6; pattern++)
            {
                var random = new Random((31 * width) + pattern);
                var series = Series(pattern, random);
                var presence = Presence(pattern, random);
                foreach (var maxMissing in new[] { 0, width / 2, width - 1 }.Distinct())
                {
                    var label = string.Create(
                        CultureInfo.InvariantCulture, $"{source} p={probability} w={width} k={maxMissing} pattern {pattern}");
                    AssertRows(source, series, series, presence, probability, width, maxMissing, label);
                }
            }
        }
    }

    /// <summary>
    /// Verifies that a value in an absent slot never enters a row: the series hold NaN there. A vector rejects NaN when it
    /// is made, so the array the vector owns is changed afterwards.
    /// </summary>
    [Theory]
    [InlineData("vector.median", 0.5f)]
    [InlineData("vector.quantile", 0.9f)]
    [InlineData("statistics.interquartile-range", 0.5f)]
    [InlineData("statistics.median-absolute-deviation", 0.5f)]
    [InlineData("vector.rank", 0.5f)]
    public void NaNInAbsentSlotsChangesNoRow(string source, float probability)
    {
        foreach (var width in new[] { 2, 12, 89 })
        {
            var random = new Random(width);
            var clean = Series(3, random);
            var presence = Presence(3, random);
            var owned = (float[])clean.Clone();
            var vector = MathBlockValue.VectorOwned(owned, default);
            for (var slot = 0; slot < owned.Length; slot++)
                if (!presence[slot])
                    owned[slot] = float.NaN;
            AssertRows(source, clean, vector, presence, probability, width, width - 1, $"{source} w={width} NaN");
        }
    }

    /// <summary>
    /// Verifies the median absolute deviation when it counts the members below the median and more than half of the sorted
    /// group is NaN of absent slots. The two middle members are the negative value nearest zero, whose interpolated median
    /// rounds to -0, above both of them, so the count is taken; the distances below the median are not all equal.
    /// </summary>
    [Fact]
    public void NaNInAbsentSlotsDoesNotMoveTheCountBelowTheMedian()
    {
        float[] clean = [0f, 0f, 0f, 0f, 0f, -1f, -float.Epsilon, -float.Epsilon, 5f];
        bool[] presence = [false, false, false, false, false, true, true, true, true];
        var owned = (float[])clean.Clone();
        var vector = MathBlockValue.VectorOwned(owned, default);
        Array.Fill(owned, float.NaN, 0, 5);
        AssertRows("statistics.median-absolute-deviation", clean, vector, presence, 0.5f, 4, 0, "median below zero");
    }

    /// <summary>
    /// Verifies every row of the median absolute deviation against its definition, the window sorted and then its distances
    /// from the median sorted, while the window slides: noise, a trend, steps, few levels, a constant, both zeros with
    /// subnormal values, values near the largest and infinities, with every slot present and with changing members.
    /// </summary>
    [Fact]
    public void TheSlidDeviationHasTheBitsOfItsDefinition()
    {
        const string source = "statistics.median-absolute-deviation";
        foreach (var width in new[] { 1, 2, 3, 4, 5, 12, 13, 89, 256 })
        {
            for (var kind = 0; kind < 8; kind++)
            {
                foreach (var changing in new[] { false, true })
                {
                    var random = new Random((31 * width) + kind);
                    var owned = new float[Count];
                    var vector = MathBlockValue.VectorOwned(owned, default);
                    for (var slot = 0; slot < Count; slot++)
                        owned[slot] = SlidValue(kind, slot, random);
                    var presence = new bool[Count];
                    for (var slot = 0; slot < Count; slot++)
                        presence[slot] = !changing || random.Next(5) != 0;
                    var inputs = MaskedInputs(source, [vector], presence, width, width - 1, Fill, true);
                    var actual = MaskedForm(source).Evaluate(inputs).AsVector();
                    var valid = MaskedValidity(source)
                        .Evaluate(MaskedInputs(source, [vector], presence, width, width - 1, Fill, false))
                        .AsBooleanVector();
                    for (var row = 0; row < actual.Length; row++)
                    {
                        var expected = row >= width - 1 && presence[row]
                            ? Deviation(owned, presence, row - width + 1, width)
                            : float.NaN;
                        var finite = float.IsFinite(expected);
                        Assert.True(
                            BitsEqual(finite ? expected : Fill, actual[row]) && finite == valid[row],
                            $"w={width} kind {kind} changing {changing} row {row}: {actual[row]}, expected {expected}");
                    }
                }
            }
        }
    }

    private static float SlidValue(int kind, int slot, Random random)
    {
        var noise = (random.NextSingle() * 2f) - 1f;
        return kind switch
        {
            0 => noise,
            1 => (slot * 0.01f) + (noise * 0.05f),
            2 => slot / 37 % 5,
            3 => random.Next(4) - 1,
            4 => 3.5f,
            5 => random.Next(3) == 0 ? noise : random.Next(2) == 0 ? 0f : -0f,
            6 => (random.Next(21) - 10) * float.Epsilon,
            _ => random.Next(10) switch
            {
                0 => float.PositiveInfinity,
                1 => float.NegativeInfinity,
                _ => noise * 3e38f
            }
        };
    }

    // The definition on the present values of the window that starts at first.
    private static float Deviation(float[] series, bool[] presence, int first, int width)
    {
        var members = Enumerable.Range(first, width).Where(slot => presence[slot]).Select(slot => series[slot]).ToArray();
        Array.Sort(members);
        var position = 0.5f * (members.Length - 1);
        var lower = (int)MathF.Floor(position);
        var upper = (int)MathF.Ceiling(position);
        var weight = position - lower;
        var median = members.Length == 1 ? members[0] : (members[lower] * (1.0f - weight)) + (members[upper] * weight);
        var distances = Array.ConvertAll(members, value => MathF.Abs(value - median));
        Array.Sort(distances);
        return (distances[lower] * (1.0f - weight)) + (distances[upper] * weight);
    }

    private static void AssertRows(
        string source,
        float[] reference,
        float[] series,
        bool[] presence,
        float probability,
        int width,
        int maxMissing,
        string label) =>
        AssertRows(source, reference, MathBlockValue.Vector(series), presence, probability, width, maxMissing, label);

    private static void AssertRows(
        string source,
        float[] reference,
        MathBlockValue series,
        bool[] presence,
        float probability,
        int width,
        int maxMissing,
        string label)
    {
        var isQuantile = string.Equals(source, "vector.quantile", StringComparison.Ordinal);
        MathBlockValue[] clean = isQuantile
            ? [MathBlockValue.Vector(reference), MathBlockValue.Scalar(probability)]
            : [MathBlockValue.Vector(reference)];
        MathBlockValue[] inputs = isQuantile ? [series, clean[1]] : [series];
        var (valid, values) = Reference(source, clean, presence, width, maxMissing, Fill);
        var form = MaskedForm(source).Evaluate(MaskedInputs(source, inputs, presence, width, maxMissing, Fill, true));
        var sibling = MaskedValidity(source).Evaluate(MaskedInputs(source, inputs, presence, width, maxMissing, Fill, false));
        Assert.True(form.IsValid && sibling.IsValid, label);
        var actual = form.AsVector();
        var actualValid = sibling.AsBooleanVector();
        for (var row = 0; row < values.Length; row++)
        {
            Assert.True(BitsEqual(values[row], actual[row]), $"{label} row {row}: {actual[row]}, reference {values[row]}");
            Assert.True(valid[row] == actualValid[row], $"{label} row {row}: validity {actualValid[row]}");
        }
    }

    // Ordinary values for the even patterns, ties with signed zeros and subnormal values for the odd ones.
    private static float[] Series(int pattern, Random random)
    {
        var series = new float[Count];
        float[] few = [-2f, -1f, -0f, 0f, 1e-45f, -1e-45f, 1f, 2f];
        for (var slot = 0; slot < Count; slot++)
            series[slot] = pattern % 2 == 0 ? 100f + (random.NextSingle() * 10f) : few[random.Next(few.Length)];
        return series;
    }

    // All present, all absent, alternating, one slot in ten absent, one in two, and long runs of absent slots that cross the
    // groups of rows.
    private static bool[] Presence(int pattern, Random random)
    {
        var presence = new bool[Count];
        for (var slot = 0; slot < Count; slot++)
        {
            presence[slot] = pattern switch
            {
                0 => true,
                1 => false,
                2 => slot % 2 == 0,
                3 => random.Next(10) != 0,
                4 => random.Next(2) == 0,
                _ => slot % 5_000 < 3_500
            };
        }

        return presence;
    }
}
