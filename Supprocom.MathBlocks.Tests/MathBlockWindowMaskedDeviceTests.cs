using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using Supprocom.MathBlocks.Tests.Proof;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;
using static Supprocom.MathBlocks.Tests.ValueBits;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Compares the CUDA kernel of the window-masked forms and their validity siblings with their CoreCLR evaluation, bit for bit.</summary>
[Collection("CudaCard")]
public sealed class MathBlockWindowMaskedDeviceTests
{
    private const float Fill = -777.25f;

    /// <summary>Gets the admitted sources in usage order.</summary>
    public static TheoryData<string> AdmittedSources => [.. Sources];

    /// <summary>
    /// Verifies each source's form and sibling give the CoreCLR values and validity on the device, bit for bit, over gathered counts from 1 to W,
    /// K = 0, K = W - 1 and in between, sparse and dense masks, all present, all absent, slot t absent, and an invalid series with K absent slots.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(AdmittedSources))]
    public void CUDAMatchesCoreCLR(string source)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        foreach (var (name, inputs, prototype) in Cases(source))
        {
            var mismatch = Compare(source, inputs, prototype);
            if (mismatch is not null)
                failures.Add($"{source} {name}: {mismatch}");
        }
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies a non-finite series value is a data error at any K, with K absent slots in the window, for sources that give a finite result
    /// on their other values. A valid vector cannot hold a non-finite value (MathBlockVector.cs, MathBlockValue.cs), so it reaches the op as an invalid
    /// series input; the operation contract (MathBlockOperation.EvaluateWith on CoreCLR, the input validity check of mathblocks_window_masked_run on the
    /// device) makes the whole result invalid. Both routes must agree bit for bit and be invalid.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData("vector.arg-minimum")]
    [InlineData("vector.arg-maximum")]
    [InlineData("vector.minimum")]
    [InlineData("vector.maximum")]
    [InlineData("vector.rank")]
    [InlineData("path.turning-point-count")]
    [InlineData("path.zero-crossing-count")]
    [InlineData("path.longest-true-run")]
    [InlineData("vector.sum")]
    public void KAbsentSlotsPlusAnInvalidSeriesGiveAnInvalidResult(string source)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        const int length = 30;
        const int width = 5;
        var sourceInputs = CreateSourceInputs(source, length, width, 99);
        var presence = new bool[length];
        Array.Fill(presence, true);
        presence[10] = false;
        presence[11] = false;
        var prototype = MaskedInputs(source, sourceInputs, presence, width, 2, Fill, true);
        sourceInputs[0] = MathBlockValue.Invalid(sourceInputs[0].Type, "A series value is not finite.");
        var inputs = MaskedInputs(source, sourceInputs, presence, width, 2, Fill, true);
        Assert.False(MaskedForm(source).Evaluate(inputs).IsValid);
        Assert.False(MaskedValidity(source).Evaluate(inputs[..^1]).IsValid);
        Assert.Null(Compare(source, inputs, prototype));
    }

    /// <summary>
    /// Verifies the packing of the present values at its limits, bit for bit: no row absent, every second row absent, one long gap, and the
    /// first and last rows absent, over series of one row, of one block of threads and of one row more.
    /// </summary>
    /// <param name="source">The source identity.</param>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(AdmittedSources))]
    public void CUDAMatchesCoreCLRAtTheLimitsOfThePacking(string source)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        const int block = 128;
        var failures = new List<string>();
        (string Name, Func<int, int, bool> Present)[] patterns =
        [
            ("none-absent", static (_, _) => true),
            ("every-second-absent", static (slot, _) => slot % 2 == 0),
            ("long-gap", static (slot, length) => slot < length / 4 || slot >= 3 * length / 4),
            ("ends-absent", static (slot, length) => slot != 0 && slot != length - 1)
        ];
        foreach (var length in new[] { 1, block, block + 1 })
        {
            var width = Math.Min(8, length);
            foreach (var (name, present) in patterns)
            {
                var presence = new bool[length];
                for (var slot = 0; slot < length; slot++)
                    presence[slot] = present(slot, length);
                var sourceInputs = CreateSourceInputs(source, length, width, length);
                var mismatch = Compare(source, MaskedInputs(source, sourceInputs, presence, width, width - 1, Fill, true), null);
                if (mismatch is not null)
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"{source} {name} n{length}: {mismatch}"));
            }
        }
        // The stretches of scales with every second slot absent.
        var everySecond = Enumerable.Range(0, OwnScaleRows).Select(static slot => slot % 2 == 0).ToArray();
        var scaled = AtOwnScales(CreateSourceInputs(source, OwnScaleRows, 8, OwnScaleRows));
        var scaledMismatch = Compare(source, MaskedInputs(source, scaled, everySecond, 8, 7, Fill, true), null);
        if (scaledMismatch is not null)
            failures.Add($"{source} own-scales every-second-absent: {scaledMismatch}");
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies the card gives an invalid result for the masked opcodes of a source without a masked form. The dispatches are planned for the
    /// Pearson correlation, which takes the same inputs as the distance correlation, and then given the opcodes of the latter.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void AMaskedOpcodeWithoutAMaskedFormIsInvalid()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        const string source = "statistics.pearson-correlation";
        var presence = new bool[30];
        Array.Fill(presence, true);
        var inputs = MaskedInputs(source, CreateSourceInputs(source, presence.Length, 5, 99), presence, 5, 2, Fill, true);
        var call = new VectorBlockCall($"window-masked.{source}@1", "dispatch", "5", 5f, 0f, [$"window-masked.{source}@1", $"window-masked-valid.{source}@1"], 2);
        var firstMasked = MathBlockCudaDeviceModule.GetOperation($"window-masked.{source}@1").Opcode
            - MathBlockCudaDeviceModule.GetOperation($"window.{source}@1").Opcode;
        var opcode = firstMasked + MathBlockCudaDeviceModule.GetOperation("window.statistics.distance-correlation@1").Opcode;
        using var device = new VectorBlockDevice();
        using var run = new VectorBlockRun(device, call, [inputs, inputs[..^1]]);
        Assert.All(run.Execute(), output => Assert.True(output.IsValid));

        run.SetOpcode(0, opcode);
        run.SetOpcode(1, opcode + 1);

        Assert.All(run.Execute(), output => Assert.False(output.IsValid));
    }

    // The inputs are those of the source's masked form (series..., presence, params..., width, maxMissing, fill); the sibling takes all but the fill.
    // The plan is sized from valid prototype inputs; an invalid input is uploaded and executed on a program compiled from its valid counterpart,
    // as the elementwise device tests do.
    private static string? Compare(string source, MathBlockValue[] inputs, MathBlockValue[]? prototype)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var named = inputs.Select((input, index) => (Name: $"input-{index}", Input: input))
            .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);
        var planned = prototype is null
            ? named
            : prototype.Select((input, index) => (Name: $"input-{index}", Input: input))
                .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);
        var form = $"window-masked.{source}";
        var sibling = $"window-masked-valid.{source}";
        builder.Output(form, builder.Apply(form, 1, nodes));
        builder.Output(sibling, builder.Apply(sibling, 1, nodes[..^1]));
        var program = builder.Build();
        var coreclr = program.Evaluate(named);
        using var compiled = new MathBlocksCUDAWorker().Compile(program, planned);
        compiled.UploadInputs(named);
        compiled.ExecuteResident();
        var cuda = compiled.ReadOutputs();
        foreach (var identifier in new[] { form, sibling })
        {
            if (!IsExact(coreclr[identifier], cuda[identifier]))
                return $"{identifier}: CoreCLR {coreclr[identifier].IsValid} {coreclr[identifier].Type}, CUDA {cuda[identifier].IsValid} {cuda[identifier].Type}";
        }
        return null;
    }

    private static List<(string Name, MathBlockValue[] Inputs, MathBlockValue[]? Prototype)> Cases(string source)
    {
        var cases = new List<(string, MathBlockValue[], MathBlockValue[]?)>();
        (int Width, int Missing, int Length, int Percent)[] shapes =
        [
            (8, 7, 64, 50), (8, 7, 64, 25), (13, 12, 90, 40), (3, 2, 40, 50), (5, 1, 50, 30), (5, 0, 50, 95), (5, 4, 50, 70),
            (1, 0, 20, 50), (8, 3, 64, 80), (5, 4, 20, 100), (5, 4, 20, 0)
        ];
        for (var shape = 0; shape < shapes.Length; shape++)
        {
            var (width, missing, length, percent) = shapes[shape];
            var random = new Random(0x5eed + shape);
            var presence = new bool[length];
            for (var slot = 0; slot < length; slot++)
                presence[slot] = random.Next(100) < percent;
            var sourceInputs = CreateSourceInputs(source, length, width, shape + 1);
            cases.Add((
                string.Create(CultureInfo.InvariantCulture, $"w{width}-k{missing}-n{length}-p{percent}"),
                MaskedInputs(source, sourceInputs, presence, width, missing, Fill, true),
                null));
        }

        // Stretches of one series at the scales from subnormal to near the largest single, a few slots missing in each.
        foreach (var (width, missing) in new[] { (3, 2), (33, 32) })
        {
            var random = new Random(width);
            var presence = new bool[OwnScaleRows];
            for (var slot = 0; slot < OwnScaleRows; slot++)
                presence[slot] = random.Next(5) != 0;
            var sourceInputs = AtOwnScales(CreateSourceInputs(source, OwnScaleRows, width, width));
            cases.Add((
                string.Create(CultureInfo.InvariantCulture, $"own-scales-w{width}-k{missing}"),
                MaskedInputs(source, sourceInputs, presence, width, missing, Fill, true),
                null));
        }

        // K absent slots and an invalid (non-finite) series: the whole call is invalid on both routes.
        var brokenInputs = CreateSourceInputs(source, 30, 5, 99);
        var brokenPresence = new bool[30];
        Array.Fill(brokenPresence, true);
        brokenPresence[10] = false;
        brokenPresence[11] = false;
        var validPrototype = MaskedInputs(source, brokenInputs, brokenPresence, 5, 2, Fill, true);
        brokenInputs[0] = MathBlockValue.Invalid(brokenInputs[0].Type, "A series value is not finite.");
        cases.Add(("invalid-series-with-k-absent", MaskedInputs(source, brokenInputs, brokenPresence, 5, 2, Fill, true), validPrototype));

        return cases;
    }
}
