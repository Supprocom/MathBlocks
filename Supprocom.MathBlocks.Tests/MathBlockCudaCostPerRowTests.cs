using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the card's cost per row does not grow with the length of the series: at 1,000,000 rows it is at most 1.25 times the cost at 4,096
/// rows. Every window operation at a fixed width, and the rolling median and quantile over the full history. Only times of one run are compared.
/// </summary>
public sealed class MathBlockCudaCostPerRowTests
{
    private const int Width = 17;
    private const int Launches = 5;
    private const double AllowedGrowth = 1.25;
    private const string FullHistory = "full-history ";

    private static readonly int[] RowCounts = [4_096, 100_000, 1_000_000];

    private readonly ITestOutputHelper output;

    /// <summary>Initializes the test with its output.</summary>
    public MathBlockCudaCostPerRowTests(ITestOutputHelper output) => this.output = output;

    /// <summary>Gets every window operation, and the two order statistics over the full history.</summary>
    public static TheoryData<string> Cases =>
    [
        .. MathBlockCudaDeviceModule.Operations
            .Where(contract => contract.Family == MathBlockCudaOperationFamily.Window)
            .Select(contract => contract.Identity)
            .Order(StringComparer.Ordinal),
        FullHistory + "sequence.rolling-median",
        FullHistory + "sequence.rolling-quantile"
    ];

    /// <summary>Verifies the cost per row of the longest series against that of the shortest.</summary>
    [Theory]
    [Trait("Category", "Performance")]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(Cases))]
    public void CUDADeviceCostPerRowDoesNotGrowWithTheSeries(string operation)
    {
        ArgumentException.ThrowIfNullOrEmpty(operation);
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var perRow = new double[RowCounts.Length];
        for (var index = 0; index < RowCounts.Length; index++)
        {
            var rows = RowCounts[index];
            var (program, inputs) = operation.StartsWith(FullHistory, StringComparison.Ordinal)
                ? OverTheFullHistory(operation[FullHistory.Length..], rows)
                : MathBlockCudaWindowScratchTests.Case(operation, rows, Width);
            var result = MathBlockCudaHarness.Run(program, inputs, launches: Launches);
            // An invalid result ends early, so its time says nothing.
            var value = result.Outputs["output"];
            Assert.True(value.IsValid, value.InvalidReason);
            perRow[index] = result.KernelTime.TotalNanoseconds / rows;
            output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{operation}: {rows} rows, {perRow[index]:F2} ns per row"));
        }

        Assert.True(
            perRow[^1] <= perRow[0] * AllowedGrowth,
            string.Create(
                CultureInfo.InvariantCulture,
                $"{operation}: {perRow[0]:F2} ns per row at {RowCounts[0]} rows, {perRow[^1]:F2} at {RowCounts[^1]}."));
    }

    // The order statistic of the whole series: the width is the row count.
    private static (MathBlockProgram Program, Dictionary<string, MathBlockValue> Inputs) OverTheFullHistory(string identifier, int rows)
    {
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["values"] = MathBlockValue.Vector(Enumerable.Range(0, rows).Select(index => (float)(((index * 104_729L) + 17) % 1_000_003))),
            ["width"] = MathBlockValue.Scalar((float)rows)
        };
        if (identifier.EndsWith("quantile", StringComparison.Ordinal))
            inputs.Add("probability", MathBlockValue.Scalar(0.375f));
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select(item => builder.Input(item.Key, item.Value.Type)).ToArray();
        var operation = MathBlockCatalog.Standard.Get(identifier);
        return (builder.Output("output", builder.Apply(operation.Identifier, operation.Version, nodes)).Build(), inputs);
    }
}
