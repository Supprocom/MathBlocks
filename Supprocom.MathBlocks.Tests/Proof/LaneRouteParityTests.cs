using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Bit parity, in value bits and validity, between CoreCLR and the lane route, the route PatternResearcher runs (one 128-thread block calls the device dispatch on whole columns: the one-block
/// harness VectorBlockDevice and VectorBlockRun), for every block of ProductRouteBlocks.All at 0, 1, 31, 32, 33, 127, 128, 129, 4,095 and 262,144 rows. Each count runs the classes Typical,
/// Mixed, SignedZeros, Ties, Invalid (the vector operands are invalid values) and NonFinite (the blocks that can overflow or leave their domain), then the raw rows: a NaN and an infinity
/// written into a valid slot at the first, the middle and the last row of each float vector operand, which must give the invalid result CoreCLR gives for an invalid operand. Any, all and
/// true-count also run flags that mix true and false inside one warp (a single true or false at each lane position, alternating, first only, last only). A chained program cannot be built in
/// the harness (a step's operands are slots of their own), so the chained divide of the product-route proof has no counterpart here. With MATHBLOCKS_SANITIZER_SMALL=1 the counts stop at 129.
/// </summary>
public sealed class LaneRouteParityTests
{
    private const int MaximumFailures = 20;

    private static readonly int[] Counts = [0, 1, 31, 32, 33, 127, 128, 129, 4095, 262_144];

    // The reducers that combine the rows of a warp.
    private static readonly string[] WarpMixed = ["boolean-vector.any@1", "boolean-vector.all@1", "boolean-vector.true-count@1"];

    private static readonly string[] RefusedAtZeroRows = ["vector.concatenate@1", "vector.slice@1"];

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

    private static void Compare(string[] identities)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        cells = 0;
        using var device = new VectorBlockDevice();
        for (var identityIndex = 0; identityIndex < identities.Length; identityIndex++)
        {
            for (var countIndex = 0; countIndex < Counts.Length; countIndex++)
            {
                if (SmallRun && Counts[countIndex] > 129)
                    continue;
                CompareCount(device, identities[identityIndex], Counts[countIndex], failures);
            }
        }

        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Lane route parity: {cells} cells compared{(SmallRun ? " (MATHBLOCKS_SANITIZER_SMALL)" : string.Empty)}"));
        ProofBar.Fail("Lane route parity", failures);
    }

    /// <summary>
    /// Pins a limit of the device planner on the lane route, as the product route pins it: concatenate and slice on empty operands. CoreCLR accepts them and gives a valid empty vector; the
    /// harness's plan throws InvalidOperationException with the text "row authority" (RequireInputShapeRows, MathBlocksCUDAProgram.cs:1789-1790 at 7775f2d).
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void LaneRouteAZeroRowOperandIsRefusedByTheDevicePlannerWhileCoreCLRAcceptsIt()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        using var device = new VectorBlockDevice();
        for (var index = 0; index < RefusedAtZeroRows.Length; index++)
        {
            var identity = RefusedAtZeroRows[index];
            var inputs = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, 0);
            var expected = MathBlockCudaDeviceModule.GetOperation(identity).EvaluateCoreCLR(inputs);
            Assert.True(expected.IsValid, $"{identity}: CoreCLR is expected to accept empty operands");
            Assert.Equal(MathBlockValueKind.Vector, expected.Type.Kind);
            Assert.Empty(expected.AsVector().ToArray());
            var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
            var exception = Assert.Throws<InvalidOperationException>(() => new VectorBlockRun(device, call, [inputs], [inputs]));
            Assert.Contains("row authority", exception.Message, StringComparison.Ordinal);
        }
    }

    private static void CompareCount(VectorBlockDevice device, string identity, int rows, List<string> failures)
    {
        // The pinned limit above holds these two at zero rows; every other cell is strict.
        if (rows == 0 && Array.IndexOf(RefusedAtZeroRows, identity) >= 0)
            return;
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
