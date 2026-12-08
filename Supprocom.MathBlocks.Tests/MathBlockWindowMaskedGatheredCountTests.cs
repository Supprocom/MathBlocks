using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies a masked row on n present slots equals today's unmasked window operation on those n values at width n, bit for bit.</summary>
public sealed class MathBlockWindowMaskedGatheredCountTests
{
    private const float Fill = -777.25f;
    private const int Width = 8;
    private const int Length = 40;

    /// <summary>Gets the admitted sources in usage order.</summary>
    public static TheoryData<string> AdmittedSources => [.. Sources];

    /// <summary>
    /// Verifies, for every gathered count n = 1 .. W - 1, that the masked form and its sibling give on the row the unmasked window form and
    /// sibling run on the gathered n values with width n (an index source's index mapped back to the original window slot), in value bits and
    /// validity. A mismatch for one source at one n names a difference of today's unmasked operation at that width.
    /// </summary>
    [Theory]
    [MemberData(nameof(AdmittedSources))]
    public void MaskedRowEqualsTheUnmaskedOperationOnTheGatheredValues(string source)
    {
        var indexSource = string.Equals(source, "vector.arg-minimum", StringComparison.Ordinal) ||
            string.Equals(source, "vector.arg-maximum", StringComparison.Ordinal);
        var series = SeriesCount(source);
        var seen = new bool[Width];
        var failures = new List<string>();
        for (var seed = 1; seed <= 60 && failures.Count < 6; seed++)
        {
            var random = new Random((seed * 7919) + 13);
            var inputs = CreateSourceInputs(source, Length, Width, seed);
            var presence = new bool[Length];
            for (var slot = 0; slot < Length; slot++)
                presence[slot] = random.Next(100) < 20 + (seed % 5 * 15);
            var form = MaskedForm(source).Evaluate(MaskedInputs(source, inputs, presence, Width, Width - 1, Fill, true));
            var sibling = MaskedValidity(source).Evaluate(MaskedInputs(source, inputs, presence, Width, Width - 1, Fill, false));
            Assert.True(form.IsValid && sibling.IsValid, source);
            for (var end = Width - 1; end < Length; end++)
            {
                if (!presence[end])
                    continue;
                var offsets = new List<int>();
                for (var slot = 0; slot < Width; slot++)
                    if (presence[end - Width + 1 + slot])
                        offsets.Add(slot);
                var count = offsets.Count;
                if (count == Width)
                    continue;
                seen[count] = true;
                var gathered = new MathBlockValue[inputs.Length];
                for (var index = 0; index < inputs.Length; index++)
                {
                    if (index >= series)
                        gathered[index] = inputs[index];
                    else if (inputs[index].Type.Kind == MathBlockValueKind.Vector)
                        gathered[index] = MathBlockValue.Vector(
                            offsets.Select(slot => inputs[index].AsVector()[end - Width + 1 + slot]).ToArray(), inputs[index].Type.Unit);
                    else
                        gathered[index] = MathBlockValue.BooleanVector(
                            offsets.Select(slot => inputs[index].AsBooleanVector()[end - Width + 1 + slot]).ToArray());
                }
                var plain = Form(source).Evaluate(UnmaskedInputs(source, gathered, count, Fill));
                var plainValid = Validity(source).Evaluate(ValidityInputs(gathered, count));
                Assert.True(plain.IsValid && plainValid.IsValid, $"{source} n={count}: the unmasked operation is invalid as a whole.");
                var expectedValid = plainValid.AsBooleanVector()[count - 1];
                var expected = plain.AsVector()[count - 1];
                if (expectedValid && indexSource)
                    expected = offsets[(int)expected];
                var actual = form.AsVector()[end];
                var actualValid = sibling.AsBooleanVector()[end];
                if (actualValid != expectedValid || (expectedValid && !BitsEqual(expected, actual)) || (!expectedValid && !BitsEqual(Fill, actual)))
                    failures.Add($"{source} n={count} seed {seed} row {end}: masked {actual:R}/{actualValid}, unmasked at width n {expected:R}/{expectedValid}.");
            }
        }
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
        for (var count = 1; count < Width; count++)
            Assert.True(seen[count], $"{source}: no row with {count} gathered slots was compared.");
    }
}
