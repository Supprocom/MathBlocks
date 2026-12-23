using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

public sealed partial class MathBlockCudaWorkerTests
{
    /// <summary>
    /// Verifies no kernel relies on the content of the arena past the upload: every byte there is set to 0xFF before each
    /// launch, and every operation's regression cases, run twice, keep the bits of CoreCLR.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void EveryCUDABlockMatchesTheCPUWithItsScratchAndResultsFilledWithOnes()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var worker = new MathBlocksCUDAWorker();
        foreach (var identity in MathBlocksCUDAWorker.SupportedBlockIdentities)
        {
            var separator = identity.LastIndexOf('@');
            var operation = MathBlockCatalog.Standard.Get(
                identity[..separator],
                int.Parse(identity[(separator + 1)..], System.Globalization.CultureInfo.InvariantCulture));
            var cases = CreateParityCases(operation).ToArray();
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var nodes = cases[0].Inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
            var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
            var prototype = NameArenaInputs(cases[0].Inputs);
            using var compiled = worker.Compile(program, prototype);
            foreach (var regression in cases)
            {
                var cpu = operation.Evaluate(regression.Inputs);
                compiled.UploadInputs(NameArenaInputs(regression.Inputs));
                for (var run = 0; run < 2; run++)
                {
                    FillPastTheUpload(compiled, program, prototype);
                    compiled.ExecuteResident();
                    var cuda = compiled.ReadOutputs()["result"];
                    if (!IsExact(cpu, cuda))
                        failures.Add($"{identity}/{regression.Name} run {run}: CPU={Describe(cpu)}, CUDA={Describe(cuda)}");
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(60)));
    }

    /// <summary>Verifies the same on the longer series of the window forms' sample and edge cases.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCuda")]
    public void CUDAWindowFormsMatchTheCPUWithTheirScratchAndResultsFilledWithOnes()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var worker = new MathBlocksCUDAWorker();
        foreach (var windowCase in SourceIdentifiers.SelectMany(CreateWindowCases).Concat(CreateAccurateCases()))
        {
            var builder = new MathBlockProgramBuilder(Windowed);
            var nodes = windowCase.Prototype.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
            var program = builder.Output(
                "result",
                builder.Apply(windowCase.Operation.Identifier, windowCase.Operation.Version, nodes)).Build();
            var prototype = NameArenaInputs(windowCase.Prototype);
            var coreclr = windowCase.Operation.Evaluate(windowCase.Inputs);
            using var compiled = worker.Compile(program, prototype);
            compiled.UploadInputs(NameArenaInputs(windowCase.Inputs));
            for (var run = 0; run < 2; run++)
            {
                FillPastTheUpload(compiled, program, prototype);
                compiled.ExecuteResident();
                if (DescribeWindowDifference(coreclr, compiled.ReadOutputs()["result"]) is { } difference)
                    failures.Add($"{windowCase.Operation.Identity}/{windowCase.Name} run {run}: {difference}");
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(60)));
    }

    /// <summary>
    /// Verifies the results of a program whose outputs are an input, a constant and an always-invalid operation, on the
    /// first launch and on the next.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAOutputsThatNoKernelWritesKeepTheirValues()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var x = MathBlockValue.Vector(Enumerable.Range(0, 100).Select(row => (float)row).ToArray());
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var input = builder.Input("x", x.Type);
        var constant = builder.Constant(MathBlockValue.Vector(new[] { 3f, -0f, 7f }));
        var width = builder.Constant(MathBlockValue.Scalar(0f));
        var fill = builder.Constant(MathBlockValue.Scalar(0f));
        var invalid = builder.Apply("window.vector.mean", 1, input, width, fill);
        var program = builder
            .Output("input", input)
            .Output("constant", constant)
            .Output("invalid", invalid)
            .Build();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = x };
        var cpu = program.Evaluate(inputs);
        Assert.False(cpu["invalid"].IsValid);
        using var compiled = new MathBlocksCUDAWorker().Compile(program, inputs);
        compiled.UploadInputs(inputs);
        for (var run = 0; run < 2; run++)
        {
            FillPastTheUpload(compiled, program, inputs);
            compiled.ExecuteResident();
            var cuda = compiled.ReadOutputs();
            foreach (var name in cpu.Keys)
                Assert.True(IsExact(cpu[name], cuda[name]), $"{name} run {run}: CUDA={Describe(cuda[name])}");
        }
    }

    private static Dictionary<string, MathBlockValue> NameArenaInputs(IEnumerable<MathBlockValue> inputs) =>
        inputs.Select((input, index) => (Name: $"input-{index}", Input: input))
            .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);

    // Sets every byte of the device arena past the upload, which the program's own plan gives, to 0xFF.
    private static void FillPastTheUpload(
        object compiled,
        MathBlockProgram program,
        Dictionary<string, MathBlockValue> prototype)
    {
        var programType = compiled.GetType();
        var plan = programType.GetMethod("PlanArena", BindingFlags.Static | BindingFlags.NonPublic)!
            .Invoke(null, [program, prototype])!;
        int Read(string name) => (int)plan.GetType().GetProperty(name)!.GetValue(plan)!;
        T Field<T>(string name) =>
            (T)programType.GetField(name, BindingFlags.Instance | BindingFlags.NonPublic)!.GetValue(compiled)!;
        var start = Read("UploadSize");
        var bytes = Read("ArenaSize") - start;
        if (bytes == 0)
            return;
        var native = programType.Assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!;
        var result = (int)native.GetMethod("cuMemsetD8OnStream", BindingFlags.Static | BindingFlags.NonPublic)!
            .Invoke(null, [Field<ulong>("deviceArena") + (ulong)start, (byte)0xFF, new UIntPtr((uint)bytes), Field<IntPtr>("stream")])!;
        Assert.Equal(0, result);
    }
}
