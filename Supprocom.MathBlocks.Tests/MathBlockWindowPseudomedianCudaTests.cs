using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// window.statistics.pseudomedian on the device: the bits of CoreCLR on every kind of value. Filter: Category=WindowPseudomedianCuda.
/// </summary>
[Trait("Category", "CudaDevice")]
[Trait("Category", "WindowPseudomedianCuda")]
[Collection("CudaCard")]
public sealed class MathBlockWindowPseudomedianCudaTests
{
    private const string Source = "statistics.pseudomedian";

    /// <summary>Checks that the device gives the CoreCLR bits of the form and its validity sibling.</summary>
    [Fact]
    public void DeviceRowsHaveTheCoreClrBits()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        var formOp = Form(Source);
        var validOp = Validity(Source);
        var parallelOptions = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256, 2500 })
        {
            foreach (var count in new[] { width, width + 1, 40_000 })
            {
                const int kinds = 6;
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
                        MathBlockValue[] inputs = [MathBlockValue.Vector(Data(kind, count, 91 + width + kind)), MathBlockValue.Scalar(width)];
                        if (isValidOp)
                        {
                            validInputsList[kind] = inputs;
                            expectedValids[kind] = validOp.Evaluate(inputs);
                        }
                        else
                        {
                            var withFill = (MathBlockValue[])[.. inputs, MathBlockValue.Scalar(-7f)];
                            formInputsList[kind] = withFill;
                            expectedForms[kind] = formOp.Evaluate(withFill);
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

    // Ordinary, tied, mixed with signed zeros, subnormal, extreme, and a mix of the last two.
    private static float[] Data(int kind, int count, int seed)
    {
        var random = new Random(seed);
        var result = new float[count];
        for (var row = 0; row < count; row++)
        {
            result[row] = kind switch
            {
                0 => 100f + (random.NextSingle() * 10f),
                1 => random.Next(4),
                2 => random.Next(5) switch { 0 => 0f, 1 => -0f, 2 => -1f, 3 => 1f, _ => random.NextSingle() - 0.5f },
                3 => BitConverter.Int32BitsToSingle(random.Next(0, 6)) * (random.Next(2) == 0 ? 1f : -1f),
                4 => random.Next(4) switch { 0 => float.MaxValue, 1 => -float.MaxValue, 2 => float.MaxValue / 2, _ => random.NextSingle() * 1e38f },
                _ => random.Next(5) switch { 0 => 1e-45f, 1 => -0f, 2 => 1e30f, 3 => -1e30f, _ => random.NextSingle() * 1e-40f }
            };
        }

        return result;
    }

    private static MathBlocksCUDAProgram Compile(MathBlocksCUDAWorker worker, MathBlockOperation operation, Dictionary<string, MathBlockValue> named, MathBlockValue[] inputs)
    {
        var builder = new MathBlockProgramBuilder(Windowed);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        return worker.Compile(program, named);
    }

    private static Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs) =>
        inputs.Select((input, index) => new KeyValuePair<string, MathBlockValue>($"input-{index}", input))
            .ToDictionary(item => item.Key, item => item.Value, StringComparer.Ordinal);
}
