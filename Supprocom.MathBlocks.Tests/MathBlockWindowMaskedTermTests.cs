using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The masked forms whose kernels walk the presence instead of gathering have the bits of the direct reference (the source's own
/// operation on the present values of each window) with no, some, alternating and only absent rows, and whatever finite values the
/// absent rows hold. A valid vector cannot hold NaN on CoreCLR, which the last test pins.
/// </summary>
public sealed class MathBlockWindowMaskedTermTests
{
    private static readonly string[] Walked =
    [
        "vector.geometric-mean", "information.shannon-entropy", "information.binary-shannon-entropy",
        "information.renyi-entropy", "information.tsallis-entropy", "information.gini-impurity",
        "path.power-variation", "statistics.raw-moment", "statistics.central-moment", "path.maximum-relative-decline"
    ];

    /// <summary>The sources whose masked kernels walk the presence.</summary>
    public static TheoryData<string> Sources => [.. Walked];

    /// <summary>Verifies the bits against the direct reference for every mask class, maximum missing count and width.</summary>
    [Theory]
    [MemberData(nameof(Sources))]
    public void MaskedRowsHaveTheBitsOfTheDirectReference(string source)
    {
        const int count = 96;
        const float fill = -7.5f;
        var computed = 0;
        foreach (var width in new[] { 1, 2, 5, 12, 13 })
        {
            var inputs = CreateSourceInputs(source, count, width, 11);
            foreach (var presence in Masks(count))
            {
                // The absent rows hold values that would change any result they reached.
                var spoiled = (MathBlockValue[])inputs.Clone();
                var series = inputs[0].AsVector();
                spoiled[0] = MathBlockValue.Vector(
                    Enumerable.Range(0, count)
                        .Select(row => presence[row] ? series[row] : (row % 3) switch { 0 => -1f, 1 => float.MaxValue, _ => 0f }),
                    inputs[0].Type.Unit);
                foreach (var maxMissing in new[] { 0, width / 2, width - 1 }.Distinct())
                {
                    var (valid, values) = Reference(source, inputs, presence, width, maxMissing, fill);
                    var form = MaskedForm(source).Evaluate(MaskedInputs(source, spoiled, presence, width, maxMissing, fill, true));
                    var sibling = MaskedValidity(source).Evaluate(MaskedInputs(source, spoiled, presence, width, maxMissing, fill, false));
                    Assert.True(form.IsValid && sibling.IsValid);
                    for (var row = 0; row < count; row++)
                    {
                        Assert.Equal(valid[row], sibling.AsBooleanVector()[row]);
                        Assert.True(
                            BitsEqual(values[row], form.AsVector()[row]),
                            $"{source} w={width} K={maxMissing} row {row}: {form.AsVector()[row]} != {values[row]}");
                        computed += valid[row] ? 1 : 0;
                    }
                }
            }
        }

        Assert.True(computed > 0, $"{source}: no computed row was compared.");
    }

    /// <summary>Verifies that no valid input holds NaN, in an absent row or anywhere else.</summary>
    [Fact]
    public void AValidVectorHoldsNoNaN() =>
        Assert.Throws<ArgumentException>(() => MathBlockValue.Vector([1f, float.NaN]));

    // No, some, alternating (both phases) and only absent rows.
    private static IEnumerable<bool[]> Masks(int count)
    {
        yield return [.. Enumerable.Repeat(true, count)];
        var random = new Random(3);
        yield return [.. Enumerable.Range(0, count).Select(_ => random.Next(3) != 0)];
        yield return [.. Enumerable.Range(0, count).Select(row => row % 2 == 0)];
        yield return [.. Enumerable.Range(0, count).Select(row => row % 2 != 0)];
        yield return [.. Enumerable.Repeat(false, count)];
    }
}
