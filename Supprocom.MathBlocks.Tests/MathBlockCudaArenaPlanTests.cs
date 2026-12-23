using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains tests of the three regions of the CUDA arena plan: uploaded, cleared on the device, and scratch.</summary>
public sealed class MathBlockCudaArenaPlanTests
{
    private static readonly Assembly Library = typeof(MathBlockCudaDeviceModule).Assembly;

    private static readonly MethodInfo PlanArena = Library
        .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCUDAProgram", throwOnError: true)!
        .GetMethod("PlanArena", BindingFlags.Static | BindingFlags.NonPublic)!;

    private static readonly MethodInfo PayloadByteCount = Library
        .GetType("Supprocom.MathBlocks.Cuda.MathBlockCudaValueCodec", throwOnError: true)!
        .GetMethod("GetPayloadByteCount", BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic, [typeof(MathBlockValueKind), typeof(int), typeof(MathBlockPrecision)])!;

    /// <summary>
    /// Verifies for every operation that the upload is the headers, the input payloads and the input pointer table and
    /// nothing else: the payload of the operation lies in the cleared region and its scratch behind it.
    /// </summary>
    [Fact]
    public void TheUploadOfEveryOperationHoldsNeitherItsPayloadNorItsScratch()
    {
        var failures = new List<string>();
        var scratchCount = 0;
        foreach (var identity in MathBlocksCUDAWorker.SupportedBlockIdentities)
        {
            var separator = identity.LastIndexOf('@');
            var operation = MathBlockCatalog.Standard.Get(
                identity[..separator],
                int.Parse(identity[(separator + 1)..], System.Globalization.CultureInfo.InvariantCulture));
            var values = operation.RegressionCases[0].Inputs.ToArray();
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var nodes = values.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
            var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
            var named = values.Select((input, index) => (Name: $"input-{index}", Input: input))
                .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);
            var plan = Plan.Of(program, named);
            var output = values.Length;

            var expected = 0;
            for (var index = 0; index < values.Length; index++)
            {
                expected = Align(expected) + MathBlockCudaSlotLayout.Size;
                var inputBytes = PayloadBytes(plan, index);
                if (inputBytes != 0)
                    expected = Align(expected) + inputBytes;
            }
            expected = Align(expected) + (values.Length * sizeof(ulong));
            expected = Align(Align(expected) + MathBlockCudaSlotLayout.Size);
            if (plan.UploadSize != expected)
                failures.Add($"{identity}: uploads {plan.UploadSize} bytes, the inputs need {expected}.");

            var clearedEnd = plan.UploadSize + plan.ClearedSize;
            var bytes = PayloadBytes(plan, output);
            var payload = plan.PayloadOffsets[output];
            if (bytes != 0 && (payload < plan.UploadSize || payload + bytes > clearedEnd))
                failures.Add($"{identity}: the payload at {payload} is outside the cleared region {plan.UploadSize} .. {clearedEnd}.");
            var scratch = plan.ScratchOffsets[output];
            if (scratch >= 0)
            {
                scratchCount++;
                if (scratch < clearedEnd)
                    failures.Add($"{identity}: the scratch at {scratch} begins before the end {clearedEnd} of the cleared region.");
            }
            if (plan.DownloadArenaOffset + plan.DownloadArenaSize > clearedEnd)
                failures.Add($"{identity}: the download reaches into the scratch.");
        }

        Assert.True(scratchCount > 0, "No operation planned scratch.");
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(60)));
    }

    /// <summary>
    /// Verifies the regions of a program with an intermediate operation whose outputs are an operation, an input and a
    /// constant: what the host writes is uploaded, what the operations write is cleared, and the download holds every output.
    /// </summary>
    [Fact]
    public void OutputsOfTheHostAreUploadedAndOutputsOfOperationsAreCleared()
    {
        var x = MathBlockValue.Vector(Enumerable.Range(0, 1000).Select(row => (float)row).ToArray());
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var input = builder.Input("x", x.Type);
        var width = builder.Constant(MathBlockValue.Scalar(17f));
        var fill = builder.Constant(MathBlockValue.Scalar(0f));
        var mean = builder.Apply("window.vector.mean", 1, input, width, fill);
        var again = builder.Apply("window.vector.mean", 1, mean, width, fill);
        var program = builder.Output("result", again).Output("input", input).Output("width", width).Build();
        var plan = Plan.Of(program, new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = x });
        var clearedEnd = plan.UploadSize + plan.ClearedSize;

        foreach (var node in new[] { input, width, fill })
            Assert.True(plan.PayloadOffsets[node] < plan.UploadSize);
        foreach (var node in new[] { mean, again })
        {
            Assert.InRange(plan.PayloadOffsets[node], plan.UploadSize, clearedEnd - (1000 * sizeof(float)));
        }
        var downloadEnd = plan.DownloadArenaOffset + plan.DownloadArenaSize;
        foreach (var node in new[] { again, input, width })
        {
            Assert.InRange(plan.SlotOffsets[node], plan.DownloadArenaOffset, downloadEnd - MathBlockCudaSlotLayout.Size);
            var bytes = PayloadBytes(plan, node);
            if (bytes != 0)
                Assert.InRange(plan.PayloadOffsets[node], plan.DownloadArenaOffset, downloadEnd - bytes);
        }
        Assert.True(plan.PayloadOffsets[mean] >= downloadEnd);
    }

    private static int Align(int offset) => (offset + 7) & ~7;

    private static int PayloadBytes(Plan plan, int node) =>
        (int)PayloadByteCount.Invoke(
            null,
            [plan.ResolvedTypes[node].Kind, plan.Capacities[node], MathBlockPrecision.Single])!;

    private sealed record Plan(
        int[] Capacities,
        IReadOnlyList<MathBlockType> ResolvedTypes,
        int[] SlotOffsets,
        int[] PayloadOffsets,
        int[] ScratchOffsets,
        int UploadSize,
        int ClearedSize,
        int DownloadArenaOffset,
        int DownloadArenaSize)
    {
        internal static Plan Of(MathBlockProgram program, Dictionary<string, MathBlockValue> inputs)
        {
            var plan = PlanArena.Invoke(null, [program, inputs])!;
            T Read<T>(string name) => (T)plan.GetType().GetProperty(name)!.GetValue(plan)!;
            var layout = Read<object>("Layout");
            T Layout<T>(string name) => (T)layout.GetType().GetProperty(name)!.GetValue(layout)!;
            return new Plan(
                Layout<int[]>("Capacities"),
                Layout<IReadOnlyList<MathBlockType>>("ResolvedTypes"),
                Read<int[]>("SlotOffsets"),
                Read<int[]>("PayloadOffsets"),
                Read<int[]>("ScratchOffsets"),
                Read<int>("UploadSize"),
                Read<int>("ClearedSize"),
                Read<int>("DownloadArenaOffset"),
                Read<int>("DownloadArenaSize"));
        }
    }
}
