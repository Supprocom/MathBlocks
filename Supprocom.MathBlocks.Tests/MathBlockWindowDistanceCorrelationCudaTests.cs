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
        var failures = new List<string>();
        var formOp = Form(Source);
        var validOp = Validity(Source);
        var kinds = MathBlockWindowDistanceCorrelationTests.Kinds;
        var parallelOptions = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount - 1) };
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256, 1024 })
        {
            foreach (var count in new[] { width, width + 1, width < 256 ? 20_000 : 4_000 })
            {
                var formInputsList = new MathBlockValue[kinds][];
                var validInputsList = new MathBlockValue[kinds][];
                var expectedForms = new MathBlockValue[kinds];
                var expectedValids = new MathBlockValue[kinds];
                var actualForms = new MathBlockValue[kinds];
                var actualValids = new MathBlockValue[kinds];
                var fillValue = MathBlockValue.Scalar(-7f);
                for (var kind = 0; kind < kinds; kind++)
                {
                    var (x, y) = MathBlockWindowDistanceCorrelationTests.Data(kind, count, 91 + width + kind);
                    MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];
                    validInputsList[kind] = ValidityInputs(series, width);
                    formInputsList[kind] = FormInputs(series, width, fillValue);
                }

                Parallel.Invoke(
                    () => _ = Parallel.For(
                        0,
                        kinds * 2,
                        parallelOptions,
                        task =>
                        {
                            var kind = task / 2;
                            if ((task & 1) != 0)
                                expectedValids[kind] = validOp.Evaluate(validInputsList[kind]);
                            else
                                expectedForms[kind] = formOp.Evaluate(formInputsList[kind]);
                        }),
                    () =>
                    {
                        actualForms = ExecuteGroup(formOp, formInputsList);
                        actualValids = ExecuteGroup(validOp, validInputsList);
                    });

                for (var kind = 0; kind < kinds; kind++)
                {
                    CheckResult(expectedForms[kind], actualForms[kind], $"w={width} n={count} data {kind}", failures);
                    CheckResult(expectedValids[kind], actualValids[kind], $"valid w={width} n={count} data {kind}", failures);
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>
    /// Checks the CoreCLR bits under block sizes whose warps share a window (a multiple of 32) and whose threads have one each.
    /// </summary>
    [Theory]
    [InlineData(1)]
    [InlineData(7)]
    [InlineData(32)]
    [InlineData(256)]
    public void DeviceRowsHaveTheCoreClrBitsAtEveryBlockSize(int blockSize)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var formOp = Form(Source);
        var validOp = Validity(Source);
        foreach (var width in new[] { 3, 33, 89 })
        {
            for (var kind = 0; kind < MathBlockWindowDistanceCorrelationTests.Kinds; kind++)
            {
                var (x, y) = MathBlockWindowDistanceCorrelationTests.Data(kind, 3_000, 57 + width + kind);
                MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];
                var formInputs = FormInputs(series, width, MathBlockValue.Scalar(-7f));
                var validInputs = ValidityInputs(series, width);
                var name = $"block {blockSize} w={width} data {kind}";
                CheckResult(formOp.Evaluate(formInputs), ExecuteGroup(formOp, [formInputs], blockSize)[0], name, failures);
                CheckResult(validOp.Evaluate(validInputs), ExecuteGroup(validOp, [validInputs], blockSize)[0], $"valid {name}", failures);
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    private static MathBlockValue[] ExecuteGroup(
        MathBlockOperation operation,
        MathBlockValue[][] inputsList,
        int blockSize = MathBlockCudaDeviceModule.DispatcherBlockSize)
    {
        var results = new MathBlockValue[inputsList.Length];
        var program = Build(operation, inputsList[0]);
        for (var kind = 0; kind < inputsList.Length; kind++)
            results[kind] = MathBlockCudaHarness.Run(program, Named(inputsList[kind]), blockSize: blockSize).Outputs["result"];

        return results;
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

    private static MathBlockProgram Build(MathBlockOperation operation, MathBlockValue[] inputs)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        return builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
    }

    private static Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs) =>
        inputs.Select((input, index) => new KeyValuePair<string, MathBlockValue>($"input-{index}", input))
            .ToDictionary(item => item.Key, item => item.Value, StringComparer.Ordinal);
}
