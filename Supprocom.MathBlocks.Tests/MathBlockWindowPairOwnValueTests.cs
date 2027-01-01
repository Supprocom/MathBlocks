using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// A window's value is the value of the operation on the window's present values, also where the products of very small or very
/// large values leave the range of a single.
/// </summary>
public sealed class MathBlockWindowPairOwnValueTests
{
    /// <summary>The window sources that have a masked form.</summary>
    public static TheoryData<string> WindowSources => [.. Sources];

    /// <summary>Every row of the plain and the masked form equals the operation on that window's present values, bit for bit.</summary>
    [Theory]
    [MemberData(nameof(WindowSources))]
    public void EveryRowIsTheOperationOnItsPresentValues(string source)
    {
        var count = StretchRows * (PairScales.Length + 1);
        const float Fill = -7f;
        foreach (var width in new[] { 2, 3, 12, 33 })
        {
            var inputs = AtOwnScales(CreateSourceInputs(source, count, width, width), PairScales);
            var random = new Random(width);
            foreach (var allPresent in new[] { true, false })
            {
                var presence = new bool[count];
                for (var row = 0; row < count; row++)
                    presence[row] = allPresent || random.Next(5) != 0;
                var maxMissing = allPresent ? 0 : width - 1;
                var (valid, values) = Reference(source, inputs, presence, width, maxMissing, Fill);
                var checkedRows = new bool[count];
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
}
