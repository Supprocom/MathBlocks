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
        var formOp = Form(Source);
        var validOp = Validity(Source);
        var kinds = MathBlockWindowDistanceCorrelationTests.Kinds;
        var parallelOptions = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256, 1024 })
        {
            foreach (var count in new[] { width, width + 1, width < 256 ? 20_000 : 4_000 })
            {
                var formInputsList = new MathBlockValue[kinds][];
                var validInputsList = new MathBlockValue[kinds][];
                var expectedForms = new MathBlockValue[kinds];
                var expectedValids = new MathBlockValue[kinds];
                _ = Parallel.For(
                    0,
                    kinds * 2,
                    parallelOptions,
                    task =>
                    {
                        var kind = task / 2;
                        var isValidOp = (task & 1) != 0;
                        var (x, y) = MathBlockWindowDistanceCorrelationTests.Data(kind, count, 91 + width + kind);
                        MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];
                        if (isValidOp)
                        {
                            var inputs = ValidityInputs(series, width);
                            validInputsList[kind] = inputs;
                            expectedValids[kind] = validOp.Evaluate(inputs);
                        }
                        else
                        {
                            var inputs = FormInputs(series, width, MathBlockValue.Scalar(-7f));
                            formInputsList[kind] = inputs;
                            expectedForms[kind] = formOp.Evaluate(inputs);
                        }
                    });

                CompareGroup(worker, formOp, formInputsList, expectedForms, width, count, "w=", failures);
                CompareGroup(worker, validOp, validInputsList, expectedValids, width, count, "valid w=", failures);
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    private static void CompareGroup(
        MathBlocksCUDAWorker worker,
        MathBlockOperation operation,
        MathBlockValue[][] inputsList,
        MathBlockValue[] expectedList,
        int width,
        int count,
        string prefix,
        List<string> failures)
    {
        var firstNamed = Named(inputsList[0]);
        using var compiled = Compile(worker, operation, firstNamed, inputsList[0]);
        for (var kind = 0; kind < inputsList.Length; kind++)
        {
            var named = kind == 0 ? firstNamed : Named(inputsList[kind]);
            if (kind > 0)
                compiled.UploadInputs(named);
            compiled.ExecuteResident();
            var actual = compiled.ReadOutputs()["result"];
            CheckResult(expectedList[kind], actual, $"{prefix}{width} n={count} data {kind}", failures);
        }
    }

    private static void CheckResult(MathBlockValue expected, MathBlockValue actual, string name, List<string> failures)
    {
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
}
