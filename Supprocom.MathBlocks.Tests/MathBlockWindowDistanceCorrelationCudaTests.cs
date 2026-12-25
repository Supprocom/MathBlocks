using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// window.statistics.distance-correlation on the device: the bits of CoreCLR.
/// Filter: Category=WindowDistanceCuda.
/// </summary>
[Trait("Category", "CudaDevice")]
[Trait("Category", "WindowDistanceCuda")]
[Collection("CudaCard")]
public sealed class MathBlockWindowDistanceCorrelationCudaTests
{
    private const string Source = "statistics.distance-correlation";

    /// <summary>Checks that the device gives the CoreCLR bits of the form and its validity sibling.</summary>
    [Fact]
    public void DeviceRowsHaveTheCoreClrBits()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256, 1024 })
        {
            foreach (var count in new[] { width, width + 1, width < 256 ? 20_000 : 4_000 })
            {
                for (var kind = 0; kind < MathBlockWindowDistanceCorrelationTests.Kinds; kind++)
                {
                    var (x, y) = MathBlockWindowDistanceCorrelationTests.Data(kind, count, 91 + width + kind);
                    MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];
                    Compare(worker, Form(Source), FormInputs(series, width, MathBlockValue.Scalar(-7f)), $"w={width} n={count} data {kind}", failures);
                    Compare(worker, Validity(Source), ValidityInputs(series, width), $"valid w={width} n={count} data {kind}", failures);
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    private static MathBlocksCUDAProgram Compile(MathBlocksCUDAWorker worker, MathBlockOperation operation, Dictionary<string, MathBlockValue> named, MathBlockValue[] inputs)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        return worker.Compile(program, named);
    }

    private static Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs) =>
        inputs.Select((input, index) => new KeyValuePair<string, MathBlockValue>($"input-{index}", input))
            .ToDictionary(item => item.Key, item => item.Value, StringComparer.Ordinal);

    private static void Compare(
        MathBlocksCUDAWorker worker, MathBlockOperation operation, MathBlockValue[] inputs, string name, List<string> failures)
    {
        var expected = operation.Evaluate(inputs);
        var named = Named(inputs);
        using var compiled = Compile(worker, operation, named, inputs);
        var actual = compiled.Execute(named)["result"];
        if (expected.IsValid != actual.IsValid)
        {
            failures.Add($"{name}: valid {actual.IsValid}, expected {expected.IsValid}");
            return;
        }

        if (!expected.IsValid)
            return;
        var same = expected.Type.Kind == MathBlockValueKind.BooleanVector
            ? expected.AsBooleanVector().SequenceEqual(actual.AsBooleanVector())
            : expected.AsVector().Select(BitConverter.SingleToInt32Bits).SequenceEqual(actual.AsVector().Select(BitConverter.SingleToInt32Bits));
        if (!same)
            failures.Add($"{name}: different rows");
    }
}
