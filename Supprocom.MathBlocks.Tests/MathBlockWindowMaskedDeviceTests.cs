using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Compares the CUDA kernel of the window-masked forms and their validity siblings with their CoreCLR evaluation, bit for bit.</summary>
public sealed class MathBlockWindowMaskedDeviceTests
{
    private const float Fill = -777.25f;

    /// <summary>Gets the admitted sources in usage order.</summary>
    public static TheoryData<string> AdmittedSources => [.. Sources];

    /// <summary>
    /// Verifies each source's form and sibling give the CoreCLR values and validity on the device, bit for bit, over gathered counts from 1 to W,
    /// K = 0, K = W - 1 and in between, sparse and dense masks, all present, all absent, slot t absent, and K absent slots plus one present NaN.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(AdmittedSources))]
    public void CUDAMatchesCoreCLR(string source)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        foreach (var (name, inputs) in Cases(source))
        {
            var mismatch = Compare(source, inputs);
            if (mismatch is not null)
                failures.Add($"{source} {name}: {mismatch}");
        }
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies on both routes that K absent slots plus one present NaN give invalid rows for the windows that hold the NaN (a present non-finite
    /// value is a data error at any K), and valid rows elsewhere, with a sum.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void KAbsentSlotsPlusOnePresentNaNGiveInvalidRows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        const string source = "vector.sum";
        const int length = 24;
        const int width = 5;
        const int missing = 2;
        var values = new float[length];
        for (var index = 0; index < length; index++)
            values[index] = 1f + (index * 0.25f);
        values[13] = float.NaN;
        var presence = new bool[length];
        Array.Fill(presence, true);
        presence[10] = false;
        presence[11] = false;
        var inputs = MaskedInputs(source, [MathBlockValue.Vector(values)], presence, width, missing, Fill, true);
        var sibling = MaskedInputs(source, [MathBlockValue.Vector(values)], presence, width, missing, Fill, false);
        Assert.Null(Compare(source, inputs));
        var cpu = MaskedValidity(source).Evaluate(sibling).AsBooleanVector();
        for (var row = 0; row < length; row++)
        {
            var holdsNaN = row >= 13 && row <= 13 + width - 1;
            if (holdsNaN)
                Assert.False(cpu[row], $"row {row} holds the NaN");
        }
        Assert.True(cpu[12], "row 12 has K absent slots and no NaN");
        Assert.False(cpu[10], "row 10: slot 10 is absent");
        Assert.True(cpu[20], "row 20 is past the NaN");
    }

    // The inputs are those of the source's masked form (series..., presence, params..., width, maxMissing, fill); the sibling takes all but the fill.
    private static string? Compare(string source, MathBlockValue[] inputs)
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
                return $"{identifier}: CoreCLR {coreclr[identifier].IsValid} {coreclr[identifier].Type}, CUDA {cuda[identifier].IsValid} {cuda[identifier].Type}";
        }
        return null;
    }

    private static List<(string Name, MathBlockValue[] Inputs)> Cases(string source)
    {
        var cases = new List<(string, MathBlockValue[])>();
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
                MaskedInputs(source, sourceInputs, presence, width, missing, Fill, true)));
        }

        // K absent slots plus one present NaN in the first series, for the sources whose series is a float vector.
        var nanInputs = CreateSourceInputs(source, 30, 5, 99);
        if (nanInputs[0].Type.Kind == MathBlockValueKind.Vector)
        {
            var values = nanInputs[0].AsVector().ToArray();
            values[13] = float.NaN;
            nanInputs[0] = MathBlockValue.Vector(values, nanInputs[0].Type.Unit);
            var presence = new bool[30];
            Array.Fill(presence, true);
            presence[10] = false;
            presence[11] = false;
            cases.Add(("nan-with-k-absent", MaskedInputs(source, nanInputs, presence, 5, 2, Fill, true)));
        }

        return cases;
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
