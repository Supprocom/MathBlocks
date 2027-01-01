using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Bit parity, in value bits and validity, between CoreCLR and the lane route (one 128-thread block calls the device dispatch on whole columns: the one-block
/// harness VectorBlockDevice and VectorBlockRun), for every block of ProductRouteBlocks.All at 0, 1, 31, 32, 33, 127, 128, 129, 4,095 and 262,144 rows (except vector.rank@1, which substitutes
/// 65,537 rows for 262,144 to match ProductRouteParityTests while the device rank compares every row with every other in O(n^2) time). vector.add@1, boolean-vector.any@1 and vector.slice@1 also run at 65,536 rows. Each count runs the classes Typical,
/// Mixed, SignedZeros, Ties, Invalid (the vector operands are invalid values) and NonFinite (the blocks that can overflow or leave their domain), then the raw rows: a NaN and an infinity
/// written into a valid slot at the first, the middle and the last row of each float vector operand, which must give the invalid result CoreCLR gives for an invalid operand. Any, all and
/// true-count also run flags that mix true and false inside one warp (a single true or false at each lane position, alternating, first only, last only). A chained program cannot be built in
/// the harness (a step's operands are slots of their own), so the chained divide of the product-route proof has no counterpart here. With MATHBLOCKS_SANITIZER_SMALL=1 the counts stop at 129.
/// vector.add@1, boolean-vector.any@1 and vector.slice@1 also run on a LaneGrid of several lanes, each with its own data (at 129 rows with MATHBLOCKS_SANITIZER_SMALL=1).
/// </summary>
[Collection("CudaCard")]
public sealed class LaneRouteParityTests
{
    private const int MaximumFailures = 20;

    // Matches ProductRouteParityTests: the device rank compares every row with every other (O(n^2)), so 262,144 rows is substituted with 65,537 to retain non-power-of-two multi-tile coverage above 65,536.
    private const int RankRowLimit = 65_537;

    private static readonly int[] Counts = [0, 1, 31, 32, 33, 127, 128, 129, 4095, 262_144];

    // Blocks that also run at this row count.
    private static readonly string[] ExtraCountBlocks = ["vector.add@1", "boolean-vector.any@1", "vector.slice@1"];

    private const int ExtraCount = 65_536;

    // The lanes of a grid case: the first, one in the middle and the last.
    private const int GridLanes = 3;

    // The reducers that combine the rows of a warp.
    private static readonly string[] WarpMixed = ["boolean-vector.any@1", "boolean-vector.all@1", "boolean-vector.true-count@1"];

    private static readonly float[] BadValues = [float.NaN, float.PositiveInfinity];

    private static readonly bool SmallRun = string.Equals(Environment.GetEnvironmentVariable("MATHBLOCKS_SANITIZER_SMALL"), "1", StringComparison.Ordinal);

    private static int cells;

    /// <summary>Verifies the vector arithmetic blocks, those with a domain among them, on the lane route.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void LaneRouteMatchesCoreCLRForTheVectorArithmeticBlocks() => Compare([.. ProductRouteBlocks.Arithmetic, .. ProductRouteBlocks.DomainArithmetic]);

    /// <summary>Verifies the vector and Boolean-vector logic blocks on the lane route, with the warp-mixed flags of any, all and true-count.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void LaneRouteMatchesCoreCLRForTheVectorLogicBlocks() => Compare(ProductRouteBlocks.Logic);

    /// <summary>Verifies the shape blocks, rank and the normalizations on the lane route.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void LaneRouteMatchesCoreCLRForTheVectorShapeBlocks() => Compare(ProductRouteBlocks.Shape);

    /// <summary>Verifies on a grid of lanes with different data that each lane of vector.add, boolean-vector.any and vector.slice gives CoreCLR's result for its own data.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void EachLaneOfAGridMatchesCoreCLROnItsOwnData()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var rows = SmallRun ? 129 : ExtraCount;
        using var device = new VectorBlockDevice();
        for (var identityIndex = 0; identityIndex < ExtraCountBlocks.Length; identityIndex++)
            CompareGrid(device, ExtraCountBlocks[identityIndex], rows, failures);
        ProofBar.Fail("Lane grid parity", failures);
    }

    private static void CompareGrid(VectorBlockDevice device, string identity, int rows, List<string> failures)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        var operands = new MathBlockValue[GridLanes][];
        var runs = new VectorBlockRun[GridLanes];
        try
        {
            for (var lane = 0; lane < GridLanes; lane++)
            {
                operands[lane] = LaneOperands(identity, lane, rows);
                runs[lane] = new VectorBlockRun(device, call, [operands[lane]]);
            }

            using var grid = new LaneGrid(device, runs, 1, 128);
            grid.Execute();
            for (var lane = 0; lane < GridLanes; lane++)
                Compare(contract.EvaluateCoreCLR(operands[lane]), runs[lane].Download()[0], string.Create(CultureInfo.InvariantCulture, $"{identity} lane {lane} rows={rows}"), failures);
        }
        finally
        {
            for (var lane = 0; lane < GridLanes; lane++)
                runs[lane]?.Dispose();
        }
    }

    // Operands that differ from lane to lane: any is false on the first lane only, slice takes another start and length on each lane.
    private static MathBlockValue[] LaneOperands(string identity, int lane, int rows)
    {
        if (string.Equals(identity, "boolean-vector.any@1", StringComparison.Ordinal))
        {
            var flags = new bool[rows];
            if (lane > 0)
                flags[rows - lane] = true;
            return [MathBlockValue.BooleanVector(flags)];
        }

        string[] classes = [ProductRouteBlocks.Typical, ProductRouteBlocks.Mixed, ProductRouteBlocks.Ties];
        var operands = ProductRouteBlocks.Required(identity, classes[lane], rows);
        if (string.Equals(identity, "vector.slice@1", StringComparison.Ordinal))
            return [operands[0], MathBlockValue.Scalar((rows / 3) + lane), MathBlockValue.Scalar((rows / 2) - lane)];
        return operands;
    }

    private static void Compare(string[] identities)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        cells = 0;
        using var device = new VectorBlockDevice();
        for (var identityIndex = 0; identityIndex < identities.Length; identityIndex++)
        {
            int[] counts = Array.IndexOf(ExtraCountBlocks, identities[identityIndex]) >= 0 ? [.. Counts, ExtraCount] : Counts;
            for (var countIndex = 0; countIndex < counts.Length; countIndex++)
            {
                var rows = counts[countIndex];
                if (SmallRun && rows > 129)
                    continue;
                if (string.Equals(identities[identityIndex], ProductRouteBlocks.Rank, StringComparison.Ordinal) && rows > RankRowLimit)
                    rows = RankRowLimit;
                CompareCount(device, identities[identityIndex], rows, failures);
            }
        }

        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Lane route parity: {cells} cells compared{(SmallRun ? " (MATHBLOCKS_SANITIZER_SMALL)" : string.Empty)}"));
        ProofBar.Fail("Lane route parity", failures);
    }

    private static void CompareCount(VectorBlockDevice device, string identity, int rows, List<string> failures)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        var prototype = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows);
        var count = rows.ToString(CultureInfo.InvariantCulture);
        try
        {
            for (var classIndex = 0; classIndex < ProductRouteBlocks.ParityClasses.Length; classIndex++)
            {
                var className = ProductRouteBlocks.ParityClasses[classIndex];
                var inputs = ProductRouteBlocks.Operands(identity, className, rows);
                if (inputs is not null)
                    Check(device, call, contract, inputs, prototype, $"{identity} {className} rows={count}", failures);
            }

            if (Array.IndexOf(WarpMixed, identity) >= 0)
                CheckWarpFlags(device, call, contract, identity, rows, prototype, failures);
            CheckRawRows(device, call, contract, identity, rows, prototype, failures);
        }
        catch (Exception exception) when (exception is InvalidOperationException or ArgumentException or NotSupportedException)
        {
            failures.Add($"{identity} rows={count}: the harness threw {exception.GetType().Name}: {exception.Message}");
        }
    }

    // A NaN and an infinity in a valid slot at the first, middle and last row of each float vector operand: CoreCLR sees an invalid operand.
    private static void CheckRawRows(VectorBlockDevice device, VectorBlockCall call, MathBlockCudaOperationContract contract, string identity, int rows, MathBlockValue[] prototype, List<string> failures)
    {
        if (rows == 0)
            return;
        var valid = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows);
        for (var operand = 0; operand < valid.Length; operand++)
        {
            if (valid[operand].Type.Kind != MathBlockValueKind.Vector || valid[operand].Type.Rows == 0)
                continue;
            // The first, middle and last row of this operand's own length (concatenate's second operand and gather's indices can differ from the first operand's).
            var own = valid[operand].Type.Rows;
            int[] badRows = [0, own / 2, own - 1];
            var withInvalid = (MathBlockValue[])valid.Clone();
            withInvalid[operand] = MathBlockValue.Invalid(valid[operand].Type, "A row is not finite.");
            var expected = contract.EvaluateCoreCLR(withInvalid);
            for (var valueIndex = 0; valueIndex < BadValues.Length; valueIndex++)
            {
                for (var rowIndex = 0; rowIndex < badRows.Length; rowIndex++)
                {
                    using var run = new VectorBlockRun(device, call, [valid], [prototype]);
                    run.SetInputRow(0, operand, badRows[rowIndex], BadValues[valueIndex]);
                    Compare(expected, run.Execute()[0], string.Create(CultureInfo.InvariantCulture, $"{identity} operand {operand} row {badRows[rowIndex]} value {BadValues[valueIndex]} rows={rows}"), failures);
                }
            }
        }
    }

    // Flags that put true and false rows inside one warp.
    private static void CheckWarpFlags(VectorBlockDevice device, VectorBlockCall call, MathBlockCudaOperationContract contract, string identity, int rows, MathBlockValue[] prototype, List<string> failures)
    {
        if (rows == 0)
            return;
        var patterns = new List<(string Name, bool[] Flags)>();
        for (var lane = 0; lane < Math.Min(rows, 32); lane++)
        {
            var single = new bool[rows];
            single[lane] = true;
            patterns.Add(($"only row {lane} true", single));
            var rest = new bool[rows];
            Array.Fill(rest, true);
            rest[lane] = false;
            patterns.Add(($"only row {lane} false", rest));
        }

        var alternating = new bool[rows];
        for (var row = 0; row < rows; row += 2)
            alternating[row] = true;
        patterns.Add(("alternating", alternating));
        var last = new bool[rows];
        last[rows - 1] = true;
        patterns.Add(("only the last row true", last));
        var allTrue = new bool[rows];
        Array.Fill(allTrue, true);
        patterns.Add(("all true", allTrue));
        patterns.Add(("all false", new bool[rows]));
        foreach (var (name, flags) in patterns)
            Check(device, call, contract, [MathBlockValue.BooleanVector(flags)], prototype, $"{identity} {name} rows={rows.ToString(CultureInfo.InvariantCulture)}", failures);
    }

    private static void Check(VectorBlockDevice device, VectorBlockCall call, MathBlockCudaOperationContract contract, MathBlockValue[] inputs, MathBlockValue[] prototype, string label, List<string> failures)
    {
        using var run = new VectorBlockRun(device, call, [inputs], [prototype]);
        Compare(contract.EvaluateCoreCLR(inputs), run.Execute()[0], label, failures);
    }

    private static void Compare(MathBlockValue expected, MathBlockValue actual, string label, List<string> failures)
    {
        cells++;
        var difference = LogicBlocks.Difference(expected, actual);
        if (difference is not null && failures.Count < MaximumFailures)
            failures.Add($"{label}: {difference}");
    }
}
