using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Compares the CUDA kernels of the masked expanding and recursive forms with their CoreCLR evaluation, bit for bit.</summary>
[Collection("CudaCard")]
public sealed class MathBlockMaskedExpansionDeviceTests
{
    private static readonly string[] Bases =
    [
        "sequence.exponential-moving-average",
        "vector.cumulative-sum",
        "path.cumulative-deviation",
        "path.hysteresis",
        "path.reflected-cumulative-sum"
    ];

    private const int Length = 12;

    /// <summary>Gets the case names, one per input combination.</summary>
    public static TheoryData<string> CaseNames => [.. Cases().Keys.Order(StringComparer.Ordinal)];

    /// <summary>
    /// Verifies the five masked operations and their five validity siblings give the CoreCLR values and validity on the device, bit for
    /// bit, over the mask classes (0, 1, K and K+1 absent slots; absent at the start, end and middle; runs of K across window edges;
    /// all missing; K = 0; K = W-1; slot t absent; overflow, which invalidates the whole output), random series and every whole-call invalid input.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(CaseNames))]
    public void CUDAMatchesCoreCLR(string name)
    {
        ArgumentException.ThrowIfNullOrEmpty(name);
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var inputs = Cases()[name];
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var named = inputs.Select((input, index) => (Name: $"input-{index}", Input: input))
            .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);
        var outputs = new List<string>();
        for (var kind = 0; kind < Bases.Length; kind++)
        {
            foreach (var validity in new[] { false, true })
            {
                var identifier = Bases[kind] + (validity ? "-masked-valid" : "-masked");
                var arguments = new List<int> { nodes[0], nodes[1] };
                if (kind is 0 or 2 or 3)
                    arguments.Add(nodes[kind == 0 ? 2 : (kind == 2 ? 3 : 4)]);
                if (kind == 3)
                    arguments.Add(nodes[5]);
                arguments.Add(nodes[6]);
                arguments.Add(nodes[7]);
                if (!validity)
                    arguments.Add(nodes[8]);
                builder.Output(identifier, builder.Apply(identifier, 1, arguments.ToArray()));
                outputs.Add(identifier);
            }
        }

        var program = builder.Build();
        var coreclr = program.Evaluate(named);
        using var compiled = new MathBlocksCUDAWorker().Compile(program, named);
        compiled.UploadInputs(named);
        compiled.ExecuteResident();
        var cuda = compiled.ReadOutputs();
        foreach (ref readonly var identifier in System.Runtime.InteropServices.CollectionsMarshal.AsSpan(outputs))
            Assert.True(IsExact(coreclr[identifier], cuda[identifier]), $"{identifier} {name}: CoreCLR {coreclr[identifier].IsValid} {coreclr[identifier].Type}, CUDA {cuda[identifier].IsValid} {cuda[identifier].Type}");
    }

    // Inputs by index: 0 series, 1 presence, 2 alpha, 3 reference, 4 lower, 5 upper, 6 width, 7 maximum missing, 8 fill.
    private static MathBlockValue[] Make(float[] x, bool[] present, float width, float missing, float alpha = 0.3f, float lower = -2f, float upper = 3f) =>
    [
        MathBlockValue.Vector(x),
        MathBlockValue.BooleanVector(present),
        MathBlockValue.Scalar(alpha),
        MathBlockValue.Scalar(0.75f),
        MathBlockValue.Scalar(lower),
        MathBlockValue.Scalar(upper),
        MathBlockValue.Scalar(width),
        MathBlockValue.Scalar(missing),
        MathBlockValue.Scalar(-99f)
    ];

    private static float[] Series(Random random, int count)
    {
        var values = new float[count];
        for (var index = 0; index < count; index++)
        {
            values[index] = random.Next(6) switch
            {
                0 => 0f,
                1 => -0f,
                _ => random.Next(-40, 40) * 0.25f,
            };
        }

        return values;
    }

    private static Dictionary<string, MathBlockValue[]> Cases()
    {
        var cases = new Dictionary<string, MathBlockValue[]>(StringComparer.Ordinal);
        var random = new Random(0x5eed);
        int[][] absentSets =
        [
            [], [0], [Length - 1], [5], [4, 5], [3, 4, 5], [2, 3, 4, 5, 6], [1, 2, 3, 4], [0, 2, 4, 6, 8, 10],
            [.. Enumerable.Range(0, Length)]
        ];
        (int Width, int Missing)[] windows = [(1, 0), (3, 0), (3, 1), (3, 2), (5, 2), (5, 4)];
        foreach (var (width, missing) in windows)
        {
            for (var set = 0; set < absentSets.Length; set++)
            {
                var present = new bool[Length];
                Array.Fill(present, true);
                foreach (var slot in absentSets[set])
                    present[slot] = false;
                cases[string.Create(CultureInfo.InvariantCulture, $"mask-w{width}-k{missing}-set{set}")] = Make(Series(random, Length), present, width, missing);
            }
        }

        var allPresent = new bool[Length];
        Array.Fill(allPresent, true);
        // A result that overflows invalidates the whole output on both routes, at any K, also with absent slots.
        var overflow = Series(random, Length);
        overflow[3] = float.MaxValue;
        overflow[4] = float.MaxValue;
        cases["overflow-present"] = Make(overflow, allPresent, 3f, 1f);
        var overflowGap = (bool[])allPresent.Clone();
        overflowGap[1] = false;
        overflowGap[2] = false;
        cases["overflow-with-gap"] = Make(overflow, overflowGap, 3f, 2f);
        var plain = Series(random, Length);
        foreach (var (width, missing, label) in new (float, float, string)[]
                 {
                     (0f, 0f, "width-zero"), (2.5f, 0f, "width-fraction"), (float.NaN, 0f, "width-nan"), (3f, 3f, "missing-equals-width"),
                     (3f, -1f, "missing-negative"), (3f, 0.5f, "missing-fraction"), (1e9f, 0f, "width-huge"), (3f, 2f, "valid-reference"),
                     (4f, 3.16e37f, "missing-huge")
                 })
        {
            cases["call-" + label] = Make(plain, allPresent, width, missing);
        }

        cases["alpha-zero"] = Make(plain, allPresent, 1f, 0f, alpha: 0f);
        cases["alpha-above-one"] = Make(plain, allPresent, 1f, 0f, alpha: 1.5f);
        cases["alpha-one"] = Make(plain, allPresent, 1f, 0f, alpha: 1f);
        cases["thresholds-equal"] = Make(plain, allPresent, 1f, 0f, lower: 1f, upper: 1f);
        cases["short-presence"] = Make(plain, allPresent[..(Length - 1)], 3f, 1f);
        for (var trial = 0; trial < 12; trial++)
        {
            var length = random.Next(1, 300);
            var present = new bool[length];
            for (var index = 0; index < length; index++)
                present[index] = random.Next(4) != 0;
            var width = random.Next(1, 9);
            cases[$"random-{trial.ToString(CultureInfo.InvariantCulture)}"] = Make(Series(random, length), present, width, random.Next(0, width));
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
