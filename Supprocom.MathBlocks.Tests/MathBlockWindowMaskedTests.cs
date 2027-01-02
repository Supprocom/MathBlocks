using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using Xunit.Abstractions;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the CoreCLR window-masked forms and their validity siblings.</summary>
public sealed class MathBlockWindowMaskedTests(ITestOutputHelper output)
{
    private const float Fill = -777.25f;
    private const int MillionRowsPerWidth = 250_000;

    private static readonly int[] MillionWidths = [2, 3, 5, 9];
    private static readonly MathBlockValue ZeroScalar = MathBlockValue.Scalar(0f);
    private static readonly MathBlockValue[] MillionWidthScalars = [.. MillionWidths.Select(width => MathBlockValue.Scalar(width))];
    private static readonly MathBlockValue[] MillionPresentVectors = BuildMillionPresentVectors();

    private static MathBlockValue[] BuildMillionPresentVectors()
    {
        var result = new MathBlockValue[MillionWidths.Length];
        for (var index = 0; index < MillionWidths.Length; index++)
        {
            var present = new bool[MillionRowsPerWidth + MillionWidths[index] - 1];
            Array.Fill(present, true);
            result[index] = CreateOwnedBooleanVector(present, true);
        }

        return result;
    }

    private sealed record AllPresentContext(
        string Source,
        int SeriesCount,
        MathBlockUnit FillUnit,
        MathBlockOperation WindowForm,
        MathBlockOperation WindowValidity,
        MathBlockOperation MaskedFormOp,
        MathBlockOperation MaskedValidityOp)
    {
        public static AllPresentContext Create(string source) =>
            new(
                source,
                MathBlockWindowMaskedTestSupport.SeriesCount(source),
                MathBlockWindowMaskedTestSupport.FillUnit(source),
                Windowed.Get($"window.{source}"),
                Windowed.Get($"window-valid.{source}"),
                MaskedForm(source),
                MaskedValidity(source));
    }

    /// <summary>Verifies the source numbers that the card takes for masked forms are those of the sources that have one.</summary>
    [Fact]
    public void TheSourceNumbersWithAMaskedFormAreThoseOfTheMaskedSources()
    {
        var assembly = typeof(MathBlockCatalog).Assembly;
        var sources = (string[])assembly.GetType("Supprocom.MathBlocks.WindowMaskedMathBlocks", throwOnError: true)!
            .GetField("Sources", BindingFlags.Static | BindingFlags.NonPublic)!.GetValue(null)!;
        var hasMaskedForm = assembly.GetType("Supprocom.MathBlocks.MathBlockWindowSource", throwOnError: true)!
            .GetMethod("HasMaskedForm")!;
        var firstMasked = (int)hasMaskedForm.DeclaringType!
            .GetField("FirstMasked", BindingFlags.Static | BindingFlags.NonPublic)!.GetRawConstantValue()!;

        Assert.Equal(
            sources.Select(source => Supprocom.MathBlocks.Cuda.MathBlockCudaDeviceModule.GetOperation($"window.{source}@1").Opcode / 2).Order(),
            Enumerable.Range(0, firstMasked).Where(number => (bool)hasMaskedForm.Invoke(null, [number])!));
    }

    /// <summary>Gets the admitted sources in usage order.</summary>
    public static TheoryData<string> AdmittedSources => [.. Sources];

    /// <summary>Verifies the registry holds the 46 admitted forms and siblings, and Standard registers the same instances.</summary>
    [Fact]
    public void RegistryHoldsTheAdmittedFormsAndSiblingsAndStandardRegistersThem()
    {
        Assert.Equal(46, Sources.Length);
        Assert.Equal(46, Sources.Distinct(StringComparer.Ordinal).Count());
        var expected = Sources
            .SelectMany(source => new[] { $"window-masked.{source}@1", $"window-masked-valid.{source}@1" })
            .Order(StringComparer.Ordinal);
        Assert.Equal(expected, Masked.Operations.Select(operation => operation.Identity), StringComparer.Ordinal);
        var standard = MathBlockCatalog.Standard.Operations.Select(operation => operation.Identity).ToHashSet(StringComparer.Ordinal);
        Assert.All(Masked.Operations, operation => Assert.Contains(operation.Identity, standard));
        foreach (var source in Sources)
        {
            Assert.Equal(SourceArity(source) + 4, MaskedForm(source).Arity);
            Assert.Equal(SourceArity(source) + 3, MaskedValidity(source).Arity);
            Assert.Equal(MathBlockCausality.Trailing, MaskedForm(source).Causality.Kind);
            Assert.Equal(SourceArity(source) + 1, MaskedForm(source).Causality.WidthInputIndex);
        }
    }

    /// <summary>Checks each masked operation's regression case, which is the unmasked case with every slot present.</summary>
    [Theory]
    [MemberData(nameof(AdmittedSources))]
    public void RegressionCaseMatchesTheUnmaskedCase(string source)
    {
        foreach (var operation in new[] { MaskedForm(source), MaskedValidity(source) })
        {
            foreach (var regression in operation.RegressionCases)
            {
                var actual = operation.Evaluate(regression.Inputs);
                Assert.True(actual.ApproximatelyEquals(regression.Expected, regression.Tolerance), operation.Identity);
            }
        }
    }

    /// <summary>Verifies that with every slot present and maxMissing 0 each row equals today's row bit for bit.</summary>
    [Theory]
    [MemberData(nameof(AdmittedSources))]
    public void AllPresentWithNoMissingEqualsTheUnmaskedFormBitForBit(string source)
    {
        var context = AllPresentContext.Create(source);
        foreach (var width in new[] { 2, 3, 5 })
        {
            for (var seed = 1; seed <= 3; seed++)
                AssertAllPresentEquality(context, 40, width, seed);
        }
    }

    /// <summary>Verifies the rows against the naive reference over the mask class matrix.</summary>
    [Theory]
    [MemberData(nameof(AdmittedSources))]
    public void RowsMatchTheNaiveReferenceOverTheMaskClasses(string source)
    {
        const int count = 28;
        const int width = 5;
        var inputs = CreateSourceInputs(source, count, width, 11);
        var seriesCount = SeriesCount(source);
        var fillUnit = FillUnit(source);
        var maskedOp = MaskedForm(source);
        var maskedValidOp = MaskedValidity(source);
        var maxMissingValues = new[] { 0, 1, 2, width - 1 };
        var widthScalar = MathBlockValue.Scalar(width);
        var fillScalar = MathBlockValue.Scalar(Fill, fillUnit);
        var checkedRows = 0;
        foreach (var presence in MaskClasses(count, width))
        {
            var presenceValue = CreateOwnedBooleanVector(presence, true);
            foreach (var maxMissing in maxMissingValues)
            {
                var (valid, values) = Reference(source, inputs, presence, width, maxMissing, Fill);
                var missingScalar = MathBlockValue.Scalar(maxMissing);
                var form = maskedOp.Evaluate(BuildMaskedInputs(seriesCount, inputs, presenceValue, widthScalar, missingScalar, fillScalar, true));
                var sibling = maskedValidOp.Evaluate(BuildMaskedInputs(seriesCount, inputs, presenceValue, widthScalar, missingScalar, fillScalar, false));
                Assert.True(form.IsValid && sibling.IsValid);
                var formVector = form.AsVector();
                var siblingVector = sibling.AsBooleanVector();
                for (var row = 0; row < count; row++)
                {
                    if (valid[row] != siblingVector[row])
                        Assert.Fail(string.Create(CultureInfo.InvariantCulture, $"{source} row {row} K={maxMissing}: valid {siblingVector[row]} != {valid[row]}"));
                    var expectedValue = values[row];
                    var actualValue = formVector[row];
                    if (!BitsEqual(expectedValue, actualValue))
                        Assert.Fail(string.Create(CultureInfo.InvariantCulture, $"{source} row {row} K={maxMissing}: {actualValue} != {expectedValue}"));
                    if (valid[row])
                        checkedRows++;
                }
            }
        }
        Assert.True(checkedRows > 0, $"{source}: no computed row was compared.");
    }

    /// <summary>Verifies the row classes with a sum: counts 0, 1, K and K+1 absent, start, middle and end, slot t, warm-up.</summary>
    [Fact]
    public void RowValidityFollowsTheMissingCountAndTheLastSlot()
    {
        const int count = 20;
        const int width = 6;
        const int maxMissing = 2;
        var series = Enumerable.Range(1, count).Select(index => (float)index).ToArray();
        var cases = new (string Name, int[] Absent)[]
        {
            ("none", []), ("one at start", [3]), ("one in middle", [6]), ("K at the end minus one", [9, 10]),
            ("K+1", [8, 9, 10]), ("run of K over the edge", [7, 8]), ("slot t absent", [12]), ("many", [4, 5, 6, 7, 8, 9, 10, 11])
        };
        foreach (var (name, absent) in cases)
        {
            var presence = Enumerable.Repeat(true, count).ToArray();
            foreach (var slot in absent)
                presence[slot] = false;
            var inputs = new[]
            {
                MathBlockValue.Vector(series), MathBlockValue.BooleanVector(presence), MathBlockValue.Scalar(width),
                MathBlockValue.Scalar(maxMissing), MathBlockValue.Scalar(Fill)
            };
            var form = MaskedForm("vector.sum").Evaluate(inputs).AsVector();
            var sibling = MaskedValidity("vector.sum").Evaluate(
                [inputs[0], inputs[1], inputs[2], inputs[3]]).AsBooleanVector();
            for (var row = 0; row < count; row++)
            {
                var start = row - width + 1;
                var missing = start < 0 ? 0 : Enumerable.Range(start, width).Count(slot => !presence[slot]);
                var expectedValid = start >= 0 && presence[row] && missing <= maxMissing;
                Assert.True(expectedValid == sibling[row], $"{name} row {row}");
                var expected = expectedValid
                    ? Enumerable.Range(start, width).Where(slot => presence[slot]).Sum(slot => series[slot])
                    : Fill;
                Assert.Equal(expected, form[row]);
            }
        }
    }

    /// <summary>Verifies all-missing windows, maxMissing = width - 1 and a lone present slot t.</summary>
    [Fact]
    public void AllMissingAndMaximumMissingBehave()
    {
        var series = Enumerable.Range(1, 8).Select(index => (float)index).ToArray();
        var none = Enumerable.Repeat(false, 8).ToArray();
        var allMissing = MaskedForm("vector.sum").Evaluate(
            MaskedInputs("vector.sum", [MathBlockValue.Vector(series)], none, 4, 3, Fill, true)).AsVector();
        Assert.All(allMissing.ToArray(), value => Assert.Equal(Fill, value));
        var lone = Enumerable.Repeat(false, 8).ToArray();
        lone[6] = true;
        var result = MaskedForm("vector.sum").Evaluate(
            MaskedInputs("vector.sum", [MathBlockValue.Vector(series)], lone, 4, 3, Fill, true)).AsVector();
        Assert.Equal(7f, result[6]);
        Assert.Equal(Fill, result[5]);
        Assert.Equal(Fill, result[7]);
    }

    /// <summary>Verifies arg-minimum and arg-maximum return the offset in the original window.</summary>
    [Fact]
    public void IndexSourcesAreMappedBackToTheWindowOffset()
    {
        float[] series = [5f, 1f, 9f, 3f, 2f, 8f];
        bool[] presence = [true, false, true, true, true, true];
        var argMinimum = MaskedForm("vector.arg-minimum").Evaluate(
            MaskedInputs("vector.arg-minimum", [MathBlockValue.Vector(series)], presence, 5, 1, Fill, true)).AsVector();
        // Window 0..4 holds 5, (1 absent), 9, 3, 2: the minimum 2 sits at offset 4, the maximum 9 at offset 2.
        Assert.Equal(4f, argMinimum[4]);
        var argMaximum = MaskedForm("vector.arg-maximum").Evaluate(
            MaskedInputs("vector.arg-maximum", [MathBlockValue.Vector(series)], presence, 5, 1, Fill, true)).AsVector();
        Assert.Equal(2f, argMaximum[4]);
        // Window 1..5 holds (1 absent), 9, 3, 2, 8: the maximum 9 at offset 1.
        Assert.Equal(1f, argMaximum[5]);
    }

    /// <summary>Verifies an absent slot does not break a true run, and that a present false does.</summary>
    [Fact]
    public void AbsentSlotsDoNotBreakARunButAPresentFalseDoes()
    {
        var flags = MathBlockValue.BooleanVector([true, true, false, true, true, true]);
        var gap = MaskedForm("path.longest-true-run").Evaluate(
            MaskedInputs("path.longest-true-run", [flags], [true, true, false, true, true, true], 6, 1, Fill, true)).AsVector();
        Assert.Equal(5f, gap[5]);
        var broken = MaskedForm("path.longest-true-run").Evaluate(
            MaskedInputs("path.longest-true-run", [flags], [true, true, true, true, true, true], 6, 0, Fill, true)).AsVector();
        Assert.Equal(3f, broken[5]);
    }

    /// <summary>
    /// Verifies a non-finite series value is a data error at any maxMissing. A vector cannot hold one (the public
    /// constructor throws and the internal wrapper returns an invalid value), so it reaches the op as an invalid
    /// series input, and the operation contract returns an invalid result for it, with absent slots or without.
    /// </summary>
    [Theory]
    [MemberData(nameof(AdmittedSources))]
    public void AnInvalidSeriesInputGivesAnInvalidResultAtAnyMaxMissing(string source)
    {
        const int count = 16;
        const int width = 5;
        var inputs = CreateSourceInputs(source, count, width, 7);
        var presence = Enumerable.Repeat(true, count).ToArray();
        presence[3] = false;
        presence[9] = false;
        var broken = (MathBlockValue[])inputs.Clone();
        broken[0] = MathBlockValue.Invalid(inputs[0].Type, "A series value is not finite.");
        var unmasked = Windowed.Get($"window.{source}").Evaluate(UnmaskedInputs(source, broken, width, Fill));
        Assert.False(unmasked.IsValid);
        foreach (var maxMissing in new[] { 0, 2, width - 1 })
        {
            Assert.False(MaskedForm(source).Evaluate(
                MaskedInputs(source, broken, presence, width, maxMissing, Fill, true)).IsValid);
            Assert.False(MaskedValidity(source).Evaluate(
                MaskedInputs(source, broken, presence, width, maxMissing, Fill, false)).IsValid);
        }
    }

    /// <summary>Verifies the lifts that act on slot t are invalid when slot t is absent.</summary>
    [Theory]
    [InlineData("vector.rank")]
    [InlineData("vector.standardize")]
    public void LastRowLiftsNeedSlotT(string source)
    {
        var inputs = CreateSourceInputs(source, 30, 4, 5);
        var presence = Enumerable.Repeat(true, 30).ToArray();
        presence[22] = false;
        var form = MaskedForm(source).Evaluate(MaskedInputs(source, inputs, presence, 4, 2, Fill, true)).AsVector();
        Assert.Equal(Fill, form[22]);
        Assert.NotEqual(Fill, form[23]);
    }

    /// <summary>Verifies the shape rules: a width beyond the series and a presence of another length are invalid, a maxMissing of at least the width is invalid.</summary>
    [Fact]
    public void ExtentAndParameterRules()
    {
        float[] series = [1f, 2f, 3f, 4f];
        var operation = MaskedForm("vector.sum");
        var tooWide = operation.Evaluate(
            MaskedInputs("vector.sum", [MathBlockValue.Vector(series)], [true, true, true, true], 5, 0, Fill, true));
        Assert.False(tooWide.IsValid);
        var shortMask = operation.Evaluate(
            MaskedInputs("vector.sum", [MathBlockValue.Vector(series)], [true, true, true], 2, 0, Fill, true));
        Assert.False(shortMask.IsValid);
        // maxMissing must be below the width; the operation contract turns the rejected input into an invalid result.
        var badMissing = operation.Evaluate(
            MaskedInputs("vector.sum", [MathBlockValue.Vector(series)], [true, true, true, true], 2, 2, Fill, true));
        Assert.False(badMissing.IsValid);
    }

    /// <summary>Verifies the all-present equality over 10^6 windows per source (width 2, 3, 5 and 9) by bits.</summary>
    [Theory]
    [MemberData(nameof(AdmittedSources))]
    [Trait("Category", "Exhaustive")]
    public void AllPresentEqualsTheUnmaskedFormOnAMillionWindows(string source)
    {
        var stopwatch = Stopwatch.StartNew();
        var context = AllPresentContext.Create(source);
        var counts = new long[MillionWidths.Length];
        var degree = Math.Clamp(Environment.ProcessorCount, 1, MillionWidths.Length);
        _ = Parallel.For(0, MillionWidths.Length, new ParallelOptions { MaxDegreeOfParallelism = degree }, index =>
        {
            var width = MillionWidths[index];
            counts[index] = AssertAllPresentEquality(
                context,
                MillionRowsPerWidth + width - 1,
                width,
                1000 + width,
                MillionPresentVectors[index],
                MillionWidthScalars[index]);
        });
        long windows = 0;
        for (var index = 0; index < counts.Length; index++)
            windows += counts[index];
        output.WriteLine(string.Create(
            CultureInfo.InvariantCulture, $"{source}: {windows} windows bit-identical in {stopwatch.Elapsed.TotalSeconds:F1} s"));
        Assert.Equal(1_000_000, windows);
    }

    private static MathBlockValue[] BuildMaskedInputs(
        int seriesCount,
        MathBlockValue[] sourceInputs,
        MathBlockValue presence,
        MathBlockValue widthScalar,
        MathBlockValue maxMissingScalar,
        MathBlockValue fillScalar,
        bool withFill)
    {
        var result = new MathBlockValue[sourceInputs.Length + (withFill ? 4 : 3)];
        var write = 0;
        for (var index = 0; index < seriesCount; index++)
            result[write++] = sourceInputs[index];
        result[write++] = presence;
        for (var index = seriesCount; index < sourceInputs.Length; index++)
            result[write++] = sourceInputs[index];
        result[write++] = widthScalar;
        result[write++] = maxMissingScalar;
        if (withFill)
            result[write] = fillScalar;
        return result;
    }

    private static long AssertAllPresentEquality(
        AllPresentContext context,
        int count,
        int width,
        int seed,
        MathBlockValue? cachedPresent = null,
        MathBlockValue? cachedWidthScalar = null)
    {
        var inputs = CreateSourceInputs(context.Source, count, width, seed);
        MathBlockValue presentValue;
        if (cachedPresent is { } existingPresent)
        {
            presentValue = existingPresent;
        }
        else
        {
            var present = new bool[count];
            Array.Fill(present, true);
            presentValue = CreateOwnedBooleanVector(present, true);
        }

        var widthScalar = cachedWidthScalar ?? MathBlockValue.Scalar(width);
        var fillScalar = MathBlockValue.Scalar(Fill, context.FillUnit);

        var unmaskedFormInputs = new MathBlockValue[inputs.Length + 2];
        Array.Copy(inputs, unmaskedFormInputs, inputs.Length);
        unmaskedFormInputs[inputs.Length] = widthScalar;
        unmaskedFormInputs[inputs.Length + 1] = fillScalar;

        var unmaskedValidInputs = new MathBlockValue[inputs.Length + 1];
        Array.Copy(inputs, unmaskedValidInputs, inputs.Length);
        unmaskedValidInputs[inputs.Length] = widthScalar;

        var expected = context.WindowForm.Evaluate(unmaskedFormInputs).AsVector();
        var expectedValid = context.WindowValidity.Evaluate(unmaskedValidInputs).AsBooleanVector();
        var form = context.MaskedFormOp.Evaluate(
            BuildMaskedInputs(context.SeriesCount, inputs, presentValue, widthScalar, ZeroScalar, fillScalar, true)).AsVector();
        var valid = context.MaskedValidityOp.Evaluate(
            BuildMaskedInputs(context.SeriesCount, inputs, presentValue, widthScalar, ZeroScalar, fillScalar, false)).AsBooleanVector();
        for (var row = 0; row < count; row++)
        {
            var expectedValue = expected[row];
            var actualValue = form[row];
            if (!BitsEqual(expectedValue, actualValue))
                Assert.Fail(string.Create(CultureInfo.InvariantCulture, $"{context.Source} W={width} row {row}: {actualValue} != {expectedValue}"));
            var expectedFlag = expectedValid[row];
            var actualFlag = valid[row];
            if (expectedFlag != actualFlag)
                Assert.Fail(string.Create(CultureInfo.InvariantCulture, $"{context.Source} W={width} row {row}: valid {actualFlag} != {expectedFlag}"));
        }
        return count - width + 1;
    }

    // The mask classes: all present, all absent, one absent at every position, runs of 1..4 absent at every third
    // start (so across both window edges), and random masks.
    private static IEnumerable<bool[]> MaskClasses(int count, int width)
    {
        var allPresent = new bool[count];
        Array.Fill(allPresent, true);
        yield return allPresent;
        yield return new bool[count];
        for (var length = 1; length < width; length++)
        {
            for (var start = 0; start + length <= count; start += length == 1 ? 1 : 3)
            {
                var presence = new bool[count];
                Array.Fill(presence, true);
                for (var slot = start; slot < start + length; slot++)
                    presence[slot] = false;
                yield return presence;
            }
        }
        foreach (var (seed, absent) in new[] { (1, 10), (2, 4), (3, 2) })
        {
            var random = new Random(seed);
            var presence = new bool[count];
            for (var slot = 0; slot < count; slot++)
                presence[slot] = random.Next(absent) != 0;
            yield return presence;
        }
    }
}
