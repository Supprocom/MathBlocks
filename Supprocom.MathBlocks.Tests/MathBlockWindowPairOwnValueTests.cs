using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// A window's value is the value of the operation on the window's present values, also where the products of very small or very
/// large values leave the range of a single.
/// </summary>
public sealed class MathBlockWindowPairOwnValueTests
{
    private const int BlockRows = 48;

    // Ordinary, subnormal, near 1e-25, near 1e25 and near 1e38. A block of rows for each, and one block that mixes them.
    private static readonly float[] Scales = [1f, 1e-40f, 1e-25f, 1e25f, 1e38f];

    /// <summary>The window sources that have a masked form.</summary>
    public static TheoryData<string> WindowSources => [.. Sources];

    /// <summary>Every row of the plain and the masked form equals the operation on that window's present values, bit for bit.</summary>
    [Theory]
    [MemberData(nameof(WindowSources))]
    public void EveryRowIsTheOperationOnItsPresentValues(string source)
    {
        const int Count = BlockRows * 6;
        const float Fill = -7f;
        foreach (var width in new[] { 2, 3, 12, 33 })
        {
            var inputs = Rescaled(CreateSourceInputs(source, Count, width, width));
            var random = new Random(width);
            foreach (var allPresent in new[] { true, false })
            {
                var presence = new bool[Count];
                for (var row = 0; row < Count; row++)
                    presence[row] = allPresent || random.Next(5) != 0;
                var maxMissing = allPresent ? 0 : width - 1;
                var (valid, values) = Reference(source, inputs, presence, width, maxMissing, Fill);
                var checkedRows = new bool[Count];
                Array.Fill(checkedRows, true);
                var masked = MaskedInputs(source, inputs, presence, width, maxMissing, Fill, true);
                var maskedSibling = MaskedInputs(source, inputs, presence, width, maxMissing, Fill, false);
                var failures = Compare(
                    source, width, Fill, MaskedForm(source).Evaluate(masked), MaskedValidity(source).Evaluate(maskedSibling),
                    (checkedRows, valid, values));
                if (allPresent)
                {
                    failures.AddRange(Compare(
                        source, width, Fill,
                        Form(source).Evaluate(UnmaskedInputs(source, inputs, width, Fill)),
                        Validity(source).Evaluate(ValidityInputs(inputs, width)),
                        (checkedRows, valid, values)));
                }

                Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
            }
        }
    }

    // Each vector series with its blocks of rows at the scales; values of every scale but the first keep their sign and stay below it.
    private static MathBlockValue[] Rescaled(MathBlockValue[] inputs)
    {
        var random = new Random(71);
        var result = (MathBlockValue[])inputs.Clone();
        for (var index = 0; index < result.Length; index++)
        {
            if (result[index].Type.Kind != MathBlockValueKind.Vector)
                continue;
            var values = result[index].AsVector().ToArray();
            for (var row = 0; row < values.Length; row++)
            {
                var block = row / BlockRows;
                var scale = Scales[block < Scales.Length ? block : random.Next(Scales.Length)];
                if (scale != 1f)
                    values[row] = values[row] / (1f + Math.Abs(values[row])) * scale;
            }

            result[index] = MathBlockValue.Vector(values, result[index].Type.Unit);
        }

        return result;
    }
}
