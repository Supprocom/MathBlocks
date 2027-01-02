using System.Globalization;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using DeviceTimer = Supprocom.MathBlocks.Tests.MathBlockWindowCostBarTests.DeviceTimer;

namespace Supprocom.MathBlocks.Tests;

// One window operation over several blocks, through mathblocks_window_run: the bits and validity of CoreCLR at every number of blocks.
public sealed partial class MathBlockCudaWorkerTests
{
    private static readonly (int Rows, int Width)[] BlockShapes = [(3_000, 12), (3_000, 2_016), (100_000, 12), (100_000, 2_016)];

    /// <summary>Gets every window operation, plain, accurate and masked, forms and siblings.</summary>
    public static TheoryData<string> BlockWindowOperations => [.. WindowIdentifiers()];

    /// <summary>Verifies one block, two blocks and as many as the card runs at once against CoreCLR.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCudaBlocks")]
    [MemberData(nameof(BlockWindowOperations))]
    public void CUDAWindowOverSeveralBlocksMatchesCoreCLR(string identifier)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var operation = NewestOperation(identifier);
        var atOnce = MathBlockCudaHarness.WindowBlocksAtOnce();
        var failures = new List<string>();
        foreach (var (rows, width) in BlockShapes)
        {
            var named = BlockInputs(operation, width, rows);
            var program = DeviceTimer.Build(operation, named);
            var expected = operation.Evaluate(Ordered(named));
            foreach (var blocks in new[] { 1, 2, FittingBlocks(operation, named, atOnce) }.Distinct())
            {
                var run = MathBlockCudaHarness.Run(
                    program, named, scratchGuardBytes: 64, window: MathBlockCudaWindowBlocks.Of(blocks));
                if (DescribeWindowDifference(expected, run.Outputs["result"]) is { } difference)
                    failures.Add($"rows={rows} w={width} blocks={blocks}: {difference}");
                if (run.NodesThatWrotePastTheirScratch.Count != 0)
                    failures.Add($"rows={rows} w={width} blocks={blocks}: wrote past the scratch.");
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Verifies that a width past the rows, which the plan did not see, gives an invalid result over two blocks.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCudaBlocks")]
    public void CUDAWindowOverTwoBlocksRefusesABadWidth()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        const int rows = 3_000;
        var operation = NewestOperation("window.vector.median");
        var planned = BlockInputs(operation, 12, rows);
        var inputs = new Dictionary<string, MathBlockValue>(planned, StringComparer.Ordinal)
        {
            ["input-1"] = MathBlockValue.Scalar(rows + 1)
        };

        var result = MathBlockCudaHarness.Run(
            DeviceTimer.Build(operation, planned), inputs, planInputs: planned, window: MathBlockCudaWindowBlocks.Of(2)).Outputs["result"];

        Assert.False(operation.Evaluate(Ordered(inputs)).IsValid);
        Assert.False(result.IsValid);
    }

    /// <summary>Verifies that scratch for one block refuses the result of two, and that reading it says what was missing.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCudaBlocks")]
    public void CUDAWindowOverTwoBlocksRefusesTooLittleScratch()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var operation = NewestOperation("window.vector.median");
        var named = BlockInputs(operation, 12, 3_000);

        _ = Assert.Throws<InvalidOperationException>(() => MathBlockCudaHarness.Run(
            DeviceTimer.Build(operation, named), named, window: new MathBlockCudaWindowBlocks(2, 2, 1)));
    }

    /// <summary>Verifies that a header for one block and rows over two, with scratch for one, give an invalid result.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCudaBlocks")]
    public void CUDAWindowWithMoreBlocksForTheRowsThanForTheHeaderIsInvalid()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var operation = NewestOperation("window.vector.median");
        var named = BlockInputs(operation, 12, 3_000);

        var result = MathBlockCudaHarness.Run(
            DeviceTimer.Build(operation, named), named, window: new MathBlockCudaWindowBlocks(2, 1, 1)).Outputs["result"];

        Assert.False(result.IsValid);
    }

    /// <summary>Verifies that a value that is not finite in the last block's rows makes the result invalid.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCudaBlocks")]
    public void CUDAWindowOverTwoBlocksRefusesANonFiniteValueOfTheLastBlock()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        const int rows = 3_000;
        // Each thread of this operation takes one stretch of consecutive rows, so the last row is the last block's.
        var operation = MathBlockCatalog.Standard.Operations
            .Single(candidate => string.Equals(candidate.Identity, "window.statistics.theil-sen-slope@2", StringComparison.Ordinal));
        var named = BlockInputs(operation, 12, rows);

        var result = MathBlockCudaHarness.Run(
            DeviceTimer.Build(operation, named),
            named,
            editArena: (host, layout) => Marshal.WriteInt32(
                host, layout.PayloadOffsets[0] + ((rows - 1) * sizeof(float)), BitConverter.SingleToInt32Bits(float.NaN)),
            window: MathBlockCudaWindowBlocks.Of(2)).Outputs["result"];

        Assert.False(result.IsValid);
    }

    /// <summary>Verifies two windows with two blocks each in one launch.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCudaBlocks")]
    public void CUDAOneLaunchHoldsTwoWindowsOfTwoBlocksEach()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var median = NewestOperation("window.vector.median");
        var maximum = NewestOperation("window.vector.maximum");
        var named = BlockInputs(median, 12, 3_000);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = Enumerable.Range(0, named.Count)
            .Select(index => builder.Input($"input-{index}", named[$"input-{index}"].Type))
            .ToArray();
        var program = builder
            .Output("median", builder.Apply(median.Identifier, median.Version, nodes))
            .Output("maximum", builder.Apply(maximum.Identifier, maximum.Version, nodes))
            .Build();

        var outputs = MathBlockCudaHarness.Run(program, named, window: MathBlockCudaWindowBlocks.Of(2)).Outputs;

        Assert.Null(DescribeWindowDifference(median.Evaluate(Ordered(named)), outputs["median"]));
        Assert.Null(DescribeWindowDifference(maximum.Evaluate(Ordered(named)), outputs["maximum"]));
    }

    /// <summary>
    /// Writes the time a row of every window operation on one block and on as many as the card runs at once to
    /// window-blocks-times.tsv beside the test library. Asserts no time.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void CUDAWindowTimesARowOnOneBlockAndOnTheWholeCard()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var atOnce = MathBlockCudaHarness.WindowBlocksAtOnce();
        var table = Path.Combine(AppContext.BaseDirectory, "window-blocks-times.tsv");
        File.WriteAllText(table, "operation\trows\twidth\tblocks\tone_block_ns_per_row\twhole_card_ns_per_row" + Environment.NewLine);
        foreach (var identifier in WindowIdentifiers())
        {
            var operation = NewestOperation(identifier);
            foreach (var (rows, width) in BlockShapes)
            {
                var named = BlockInputs(operation, width, rows);
                var program = DeviceTimer.Build(operation, named);
                var blocks = FittingBlocks(operation, named, atOnce);
                double Time(int count) => MathBlockCudaHarness.Run(
                    program, named, launches: 3, window: MathBlockCudaWindowBlocks.Of(count)).KernelTime.TotalNanoseconds / rows;
                File.AppendAllText(table, string.Create(
                    CultureInfo.InvariantCulture,
                    $"{identifier}\t{rows}\t{width}\t{blocks}\t{Time(1):F3}\t{Time(blocks):F3}") + Environment.NewLine);
            }
        }
    }

    private static IEnumerable<string> WindowIdentifiers() => MathBlockCatalog.Standard.Operations
        .Select(operation => operation.Identifier)
        .Where(identifier => identifier.StartsWith("window", StringComparison.Ordinal))
        .Distinct(StringComparer.Ordinal)
        .Order(StringComparer.Ordinal);

    private static MathBlockOperation NewestOperation(string identifier) => MathBlockCatalog.Standard.Operations
        .Where(operation => string.Equals(operation.Identifier, identifier, StringComparison.Ordinal))
        .MaxBy(operation => operation.Version)!;

    // The inputs of a series of exactly rows rows.
    private static Dictionary<string, MathBlockValue> BlockInputs(MathBlockOperation operation, int width, int rows) =>
        DeviceTimer.Named(operation, width, "noise", rows - width + 1);

    private static MathBlockValue[] Ordered(Dictionary<string, MathBlockValue> named) =>
        [.. Enumerable.Range(0, named.Count).Select(index => named[$"input-{index}"])];

    // As many of the wanted blocks as the arena of the harness, whose offsets are Int32, holds the scratch of.
    private static int FittingBlocks(MathBlockOperation operation, Dictionary<string, MathBlockValue> named, int wanted)
    {
        var scratch = MathBlockCudaDeviceModule.GetOperation(operation.Identity)
            .PlanCUDA(Ordered(named), MathBlockDomainOptions.Default, MathBlockCudaDeviceModule.DispatcherBlockSize).ScratchBytes;
        return scratch == 0 ? wanted : Math.Max(1, Math.Min(wanted, (int.MaxValue / 2) / scratch));
    }
}
