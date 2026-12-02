using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Proves the sliding fast path of the masked extreme kernel (window-masked(.valid).vector.minimum, maximum, arg-minimum, arg-maximum) bit for bit
/// against the gather path, on CoreCLR and on the device.
/// </summary>
public sealed class MathBlockWindowMaskedSlidingTests(ITestOutputHelper output)
{
    private const float Fill = -777.25f;

    private static readonly int[] Widths = [1, 2, 3, 5, 8, 13, 34, 89];

    private static readonly string[] PatternNames =
        ["all-present", "all-absent", "alternating", "bursts", "random10", "random50", "random90"];

    /// <summary>Gets the four sources of the extreme kernel.</summary>
    public static TheoryData<string> ExtremeSources =>
    [
        "vector.minimum", "vector.maximum", "vector.arg-minimum", "vector.arg-maximum"
    ];

    /// <summary>Gets the extreme sources and the fold sources (sum, mean, root-mean-square, total-variation), which keep the gather window and fold it without allocation.</summary>
    public static TheoryData<string> AllSources =>
    [
        "vector.minimum", "vector.maximum", "vector.arg-minimum", "vector.arg-maximum",
        "vector.sum", "vector.mean", "statistics.root-mean-square", "path.total-variation"
    ];

    /// <summary>
    /// Verifies the fast rows equal the gather rows, values by bits and validity, for each source and both forms over the widths, K in {0, 1, W - 1},
    /// seven presence patterns, value patterns with ties and signed zeros, and series lengths 1, W - 1, W, W + 1 and 1000.
    /// </summary>
    [Theory]
    [MemberData(nameof(AllSources))]
    public void SlidingEqualsGatherOverTheMatrix(string source)
    {
        var gatherForm = GatherReference(source, validity: false);
        var gatherValidity = GatherReference(source, validity: true);
        var cases = 0;
        var counter = 0;
        foreach (var width in Widths)
        {
            foreach (var missing in MissingValues(width))
            {
                foreach (var length in new[] { 1, Math.Max(1, width - 1), width, width + 1, 1000 }.Distinct())
                {
                    foreach (var pattern in PatternNames)
                    {
                        var random = new Random(HashCode.Combine(width, missing, length, pattern.Length, counter));
                        var presence = Presence(pattern, length, missing, random);
                        var values = Series(counter % 5, length, width, random);
                        AssertEqual(source, gatherForm, gatherValidity, values, presence, width, missing);
                        cases++;
                        counter++;
                    }
                }
            }
        }
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{source}: {cases} cases bit-identical"));
    }

    /// <summary>Verifies a few hand-built rows: the tie, the signed zero and the original-slot index per ruling (b).</summary>
    [Fact]
    public void TiesAndSignedZerosKeepTheGatherChoice()
    {
        // Slots: 0 absent, 1 present 2, 2 present 2, 3 absent, 4 present 2, 5 present -0, 6 present +0. Width 6, K 2.
        float[] values = [9f, 2f, 2f, 9f, 2f, -0f, 0f];
        bool[] presence = [false, true, true, false, true, true, true];
        var first = MaskedForm("vector.arg-minimum").Evaluate(MaskedInputs("vector.arg-minimum", [MathBlockValue.Vector(values)], presence, 6, 2, Fill, true));
        // Row 5: window slots 0..5, present 1,2,4,5 with values 2,2,2,-0: the minimum -0 is at slot 5, original offset 5.
        Assert.Equal(5f, first.AsVector()[5]);
        // Row 6: window slots 1..6, values 2,2,absent,2,-0,+0: -0 equals +0, the first lowest is -0 at offset 4.
        Assert.Equal(4f, first.AsVector()[6]);
        var minimum = MaskedForm("vector.minimum").Evaluate(MaskedInputs("vector.minimum", [MathBlockValue.Vector(values)], presence, 6, 2, Fill, true));
        Assert.Equal(BitConverter.SingleToInt32Bits(-0f), BitConverter.SingleToInt32Bits(minimum.AsVector()[6]));
        var maximum = MaskedForm("vector.arg-maximum").Evaluate(MaskedInputs("vector.arg-maximum", [MathBlockValue.Vector(values)], presence, 6, 2, Fill, true));
        // Row 6: values 2,2,absent,2,-0,+0: the first highest is 2 at offset 0.
        Assert.Equal(0f, maximum.AsVector()[6]);
    }

    /// <summary>Verifies 10^6 random rows per source and form against the gather path.</summary>
    [Theory]
    [MemberData(nameof(AllSources))]
    [Trait("Category", "Exhaustive")]
    public void SlidingEqualsGatherOnAMillionRows(string source)
    {
        ArgumentNullException.ThrowIfNull(source);
        var gatherForm = GatherReference(source, validity: false);
        var gatherValidity = GatherReference(source, validity: true);
        var random = new Random(0x6d6f + source.Length);
        var stopwatch = Stopwatch.StartNew();
        long rows = 0;
        var round = 0;
        while (rows < 1_000_000)
        {
            var width = Widths[random.Next(Widths.Length)];
            var missing = random.Next(3) == 0 ? width - 1 : random.Next(width);
            var length = width + random.Next(2000);
            var presence = Presence(PatternNames[random.Next(PatternNames.Length)], length, missing, random);
            var values = Series(round % 5, length, width, random);
            AssertEqual(source, gatherForm, gatherValidity, values, presence, width, missing);
            rows += length;
            round++;
        }
        output.WriteLine(string.Create(
            CultureInfo.InvariantCulture, $"{source}: {rows} rows in {round} series bit-identical in {stopwatch.Elapsed.TotalSeconds:F1} s"));
    }

    /// <summary>Verifies the device sliding rows equal the CoreCLR rows, values by bits and validity, over a smaller sample of the matrix.</summary>
    [Theory]
    [MemberData(nameof(ExtremeSources))]
    [Trait("Category", "CudaDevice")]
    public void DeviceSlidingEqualsCoreClr(string source)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var counter = 0;
        foreach (var width in new[] { 1, 2, 5, 13, 34, 89 })
        {
            foreach (var missing in MissingValues(width))
            {
                foreach (var length in new[] { width + 1, 300 })
                {
                    foreach (var pattern in new[] { "all-present", "all-absent", "alternating", "bursts", "random10", "random50", "random90" })
                    {
                        var random = new Random(HashCode.Combine(width, missing, length, pattern.Length, 17));
                        var presence = Presence(pattern, length, missing, random);
                        var values = Series(counter % 5, length, width, random);
                        counter++;
                        if (counter % 3 != 0)
                            continue;
                        var inputs = MaskedInputs(source, [MathBlockValue.Vector(values)], presence, width, missing, Fill, true);
                        var mismatch = CompareDevice(source, inputs);
                        if (mismatch is not null)
                            failures.Add($"{source} w{width} k{missing} n{length} {pattern}: {mismatch}");
                    }
                }
            }
        }
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Prints the gather and fast-path cost of the masked extreme, sum, mean, root-mean-square and total-variation on 10^6 rows, best of 7.</summary>
    [Theory]
    [InlineData("vector.minimum", 34)]
    [InlineData("vector.minimum", 89)]
    [InlineData("vector.arg-minimum", 34)]
    [InlineData("vector.arg-minimum", 89)]
    [InlineData("vector.sum", 34)]
    [InlineData("vector.sum", 89)]
    [InlineData("vector.mean", 34)]
    [InlineData("vector.mean", 89)]
    [InlineData("statistics.root-mean-square", 34)]
    [InlineData("statistics.root-mean-square", 89)]
    [InlineData("path.total-variation", 34)]
    [InlineData("path.total-variation", 89)]
    [Trait("Category", "Performance")]
    public void SlidingCostAgainstGather(string source, int width)
    {
        const int count = 1_000_000;
        var random = new Random(31);
        var values = Series(0, count, width, random);
        var presence = new bool[count];
        for (var row = 0; row < count; row++)
            presence[row] = random.Next(10) != 0;
        var gather = GatherReference(source, validity: false);
        var inputs = MaskedInputs(source, [MathBlockValue.Vector(values)], presence, width, 2, Fill, true);
        var gatherMilliseconds = Time(() => gather.Evaluate(inputs));
        var slidingMilliseconds = Time(() => MaskedForm(source).Evaluate(inputs));
        output.WriteLine(string.Create(
            CultureInfo.InvariantCulture,
            $"{source} W={width} K=2 10% absent, 1e6 rows: gather {gatherMilliseconds:F1} ms, sliding {slidingMilliseconds:F1} ms ({gatherMilliseconds / slidingMilliseconds:F1}x)"));
        Assert.True(slidingMilliseconds < gatherMilliseconds, "The sliding path must be faster than the gather path.");
    }

    private static MathBlockOperation GatherReference(string source, bool validity) =>
        (MathBlockOperation)typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.WindowMaskedMathBlocks", throwOnError: true)!
            .GetMethod("CreateGatherReference", BindingFlags.Static | BindingFlags.NonPublic)!
            .Invoke(null, [source, validity])!;

    private static int[] MissingValues(int width) => [.. new[] { 0, 1, width - 1 }.Where(missing => missing < width).Distinct()];

    private static void AssertEqual(
        string source,
        MathBlockOperation gatherForm,
        MathBlockOperation gatherValidity,
        float[] values,
        bool[] presence,
        int width,
        int missing)
    {
        var form = MaskedInputs(source, [MathBlockValue.Vector(values)], presence, width, missing, Fill, true);
        var sibling = MaskedInputs(source, [MathBlockValue.Vector(values)], presence, width, missing, Fill, false);
        var label = string.Create(CultureInfo.InvariantCulture, $"{source} w{width} k{missing} n{values.Length}");
        var expected = gatherForm.Evaluate(form);
        var actual = MaskedForm(source).Evaluate(form);
        Assert.Equal(expected.IsValid, actual.IsValid);
        if (expected.IsValid)
        {
            var left = expected.AsVector();
            var right = actual.AsVector();
            Assert.Equal(left.Count, right.Count);
            for (var row = 0; row < left.Count; row++)
                Assert.True(BitsEqual(left[row], right[row]), $"{label} row {row}: gather {left[row]}, sliding {right[row]}");
        }
        var expectedValid = gatherValidity.Evaluate(sibling);
        var actualValid = MaskedValidity(source).Evaluate(sibling);
        Assert.Equal(expectedValid.IsValid, actualValid.IsValid);
        if (expectedValid.IsValid)
            Assert.True(expectedValid.AsBooleanVector().SequenceEqual(actualValid.AsBooleanVector()), $"{label}: validity differs");
    }

    private static bool[] Presence(string pattern, int length, int missing, Random random)
    {
        var presence = new bool[length];
        for (var slot = 0; slot < length; slot++)
        {
            presence[slot] = pattern switch
            {
                "all-present" => true,
                "all-absent" => false,
                "alternating" => slot % 2 == 0,
                // Runs of K + 1 absent slots (longer than K) with present slots between them.
                "bursts" => slot % (missing + 1 + 4) >= missing + 1,
                "random10" => random.Next(100) >= 10,
                "random50" => random.Next(100) >= 50,
                _ => random.Next(100) >= 90
            };
        }
        return presence;
    }

    // 0: values from a small alphabet with +0 and -0 (ties everywhere); 1: constant runs; 2: repeated extremes with period width;
    // 3: random finite floats.
    private static float[] Series(int kind, int length, int width, Random random)
    {
        var values = new float[length];
        float[] alphabet = [-2f, -1f, -0f, 0f, 0f, 1f, 2f];
        var run = 0;
        var current = 0f;
        for (var slot = 0; slot < length; slot++)
        {
            switch (kind)
            {
                case 0:
                    values[slot] = alphabet[random.Next(alphabet.Length)];
                    break;
                case 1:
                    if (run == 0)
                    {
                        run = 1 + random.Next(2 * width + 1);
                        current = alphabet[random.Next(alphabet.Length)];
                    }
                    values[slot] = current;
                    run--;
                    break;
                case 4:
                    // Large values: sums, squares and path lengths overflow in some windows, so rows go invalid.
                    values[slot] = random.Next(3) == 0 ? 3e38f : random.Next(2) == 0 ? -3e38f : (float)random.NextDouble();
                    break;
                case 2:
                    values[slot] = slot % Math.Max(width, 2) == 0 ? -5f : slot % Math.Max(width, 2) == 1 ? 5f : 1f;
                    break;
                default:
                    values[slot] = (float)((random.NextDouble() - 0.5) * 200.0);
                    break;
            }
        }
        return values;
    }

    private static double Time(Action action)
    {
        action();
        var best = double.MaxValue;
        for (var run = 0; run < 7; run++)
        {
            var stopwatch = Stopwatch.StartNew();
            action();
            best = Math.Min(best, stopwatch.Elapsed.TotalMilliseconds);
        }
        return best;
    }

    // The inputs are those of the masked form (series, presence, width, maxMissing, fill); the sibling takes all but the fill.
    private static string? CompareDevice(string source, MathBlockValue[] inputs)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var named = inputs.Select((input, index) => (Name: $"input-{index}", Input: input))
            .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);
        var form = $"window-masked.{source}";
        var sibling = $"window-masked-valid.{source}";
        builder.Output(form, builder.Apply(form, 1, nodes));
        builder.Output(sibling, builder.Apply(sibling, 1, nodes[..^1]));
        var program = builder.Build();
        var coreclr = program.Evaluate(named);
        using var compiled = new MathBlocksCUDAWorker().Compile(program, named);
        compiled.UploadInputs(named);
        compiled.ExecuteResident();
        var cuda = compiled.ReadOutputs();
        foreach (var identifier in new[] { form, sibling })
        {
            if (!IsExact(coreclr[identifier], cuda[identifier]))
                return $"{identifier}: CoreCLR {coreclr[identifier].IsValid}, CUDA {cuda[identifier].IsValid}";
        }
        return null;
    }

    private static bool IsExact(MathBlockValue expected, MathBlockValue actual)
    {
        if (expected.IsValid != actual.IsValid || expected.Type.Kind != actual.Type.Kind)
            return false;
        if (!expected.IsValid)
            return true;
        if (expected.Type.Kind == MathBlockValueKind.BooleanVector)
            return expected.AsBooleanVector().SequenceEqual(actual.AsBooleanVector());
        return expected.AsVector().Select(BitConverter.SingleToInt32Bits)
            .SequenceEqual(actual.AsVector().Select(BitConverter.SingleToInt32Bits));
    }
}
