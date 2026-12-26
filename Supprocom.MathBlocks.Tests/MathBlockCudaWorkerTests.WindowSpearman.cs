using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

public sealed partial class MathBlockCudaWorkerTests
{
    /// <summary>
    /// Verifies the Spearman window forms keep the bits of CoreCLR where the block's shared ranks change their shape: widths
    /// around the words of a set, groups longer than one stored set, the peak of stored sets at group size 2,111, tables that
    /// hold only part of a group, ties of many lengths, both zeros, and more rows than one block takes.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCuda")]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(31)]
    [InlineData(33)]
    [InlineData(129)]
    [InlineData(700)]
    [InlineData(1_984)]
    [InlineData(2_500)]
    public void CUDAWindowSpearmanMatchesCoreCLRWithTiesAndWideWindows(int width)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        const int count = 5_000;
        const string source = "statistics.spearman-correlation";
        var formOperation = Form(source);
        var validityOperation = Validity(source);
        var worker = new MathBlocksCUDAWorker();
        var random = new Random(4_100 + width);
        var failures = new List<string>();
        foreach (var (name, value) in new (string, Func<int, float>)[]
                 {
                     ("noise", _ => random.NextSingle() - 0.5f),
                     ("three values and both zeros", _ => random.Next(5) switch { 0 => -1f, 1 => 1f, 2 => -0f, _ => 0f }),
                     ("thirty values", _ => random.Next(30)),
                     ("falling", row => count - row),
                     ("constant runs", row => row / 400)
                 })
        {
            var first = new float[count];
            var second = new float[count];
            for (var row = 0; row < count; row++)
            {
                first[row] = value(row);
                second[row] = value(row);
            }

            MathBlockValue[] series = [MathBlockValue.Vector(first), MathBlockValue.Vector(second)];
            var unit = formOperation.ResolveOutputType(
                [.. series.Select(input => input.Type), MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
            var form = FormInputs(series, width, MathBlockValue.Scalar(WindowSentinel, unit));
            MathBlockValue expectedForm = default;
            MathBlockValue actualForm = default;
            Parallel.Invoke(
                () => expectedForm = formOperation.Evaluate(form),
                () => actualForm = ExecuteWindowCase(worker, formOperation, form, form));
            if (DescribeWindowDifference(expectedForm, actualForm) is { } difference)
                failures.Add($"{name}: {difference}");
            var validity = ValidityInputs(series, width);
            MathBlockValue expectedValidity = default;
            MathBlockValue actualValidity = default;
            Parallel.Invoke(
                () => expectedValidity = validityOperation.Evaluate(validity),
                () => actualValidity = ExecuteWindowCase(worker, validityOperation, validity, validity));
            if (DescribeWindowDifference(expectedValidity, actualValidity) is { } sibling)
                failures.Add($"{name}, valid: {sibling}");
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }
}
