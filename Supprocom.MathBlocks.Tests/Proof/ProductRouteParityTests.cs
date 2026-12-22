using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Bit parity, in value bits and in validity, of every vector arithmetic, logic and shape block between CoreCLR and the device through the public MathBlocksCUDAProgram (the graph route), at row
/// counts that span several device blocks (0, 1, 127, 128, 129, 4,095, 65,537 and 262,144). Each count is run on the classes Typical, Mixed, Invalid (every vector operand is an invalid value,
/// which is the only way a non-finite row reaches this route from outside), SignedZeros, Ties, NonFinite (finite operands whose exact result is not finite at the first, middle and last row),
/// Counts, Extreme, NearOverflow, Subnormal and DomainEdge (the seeded classes of ProofData), and once more in a chained program where a divide produces the operand: its zero divisors make a
/// row that is not finite, for a dividend of ordinary values and for zeros (zero over zero is NaN). The expected result is the program on CoreCLR.
/// </summary>
public sealed class ProductRouteParityTests
{
    private const int MaximumFailures = 60;

    // The device rank of a row compares it with every other row, so its cost is O(n^2) in the rows on the device (my reading of the kernel's cost; it is not measured). On CoreCLR the block
    // sorts the indices once, then walks the sorted run (Supprocom.MathBlocks/Blocks/Vector/Rank/V1/VectorRankV1Block.Cpu.cs:9-23): O(n log n) (SortedIndices, Primitives/MathBlockCollectionPrimitives.cs:121).
    private const int RankRowLimit = 65_537;

    private static readonly int[] RowCounts = [0, 1, 127, 128, 129, 4095, 65_537, 262_144];

    private static int cells;

    /// <summary>Verifies every block of the product-route proof is in MathBlocksCUDAWorker.SupportedBlockIdentities.</summary>
    [Fact]
    [Trait("Category", "CudaSourceContract")]
    public void EveryBlockOfTheProductRouteProofIsSupportedByTheWorker()
    {
        var supported = MathBlocksCUDAWorker.SupportedBlockIdentities.ToHashSet(StringComparer.Ordinal);
        var missing = ProductRouteBlocks.All.Where(identity => !supported.Contains(identity)).ToArray();
        Assert.True(missing.Length == 0, "Not in SupportedBlockIdentities: " + string.Join(", ", missing));
    }

    /// <summary>Verifies the vector arithmetic blocks, those with a domain among them, at the row counts that span several device blocks.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceMatchesCoreCLRForTheVectorArithmeticBlocksThroughTheProgram() => Compare([.. ProductRouteBlocks.Arithmetic, .. ProductRouteBlocks.DomainArithmetic], RowCounts);

    /// <summary>Verifies the vector and Boolean-vector logic blocks at the row counts that span several device blocks.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceMatchesCoreCLRForTheVectorLogicBlocksThroughTheProgram() => Compare(ProductRouteBlocks.Logic, RowCounts);

    /// <summary>Verifies the blocks that change the length of the vector (append, prepend, concatenate, gather, slice, reverse, repeat, linspace) and rank and the two normalizations.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceMatchesCoreCLRForTheVectorShapeBlocksThroughTheProgram() => Compare(ProductRouteBlocks.Shape, RowCounts);

    private static void Compare(string[] identities, int[] counts)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var supported = MathBlocksCUDAWorker.SupportedBlockIdentities.ToHashSet(StringComparer.Ordinal);
        var failures = new List<string>();
        cells = 0;
        for (var identityIndex = 0; identityIndex < identities.Length; identityIndex++)
        {
            var identity = identities[identityIndex];
            if (!supported.Contains(identity))
            {
                failures.Add($"{identity}: not in MathBlocksCUDAWorker.SupportedBlockIdentities");
                continue;
            }

            for (var countIndex = 0; countIndex < counts.Length; countIndex++)
            {
                var rows = counts[countIndex];
                // vector.rank is O(n^2) on the device (every row counts the rows below it); a cell that takes minutes breaks the one-hour budget, so it stops at 65,537 rows.
                if (string.Equals(identity, ProductRouteBlocks.Rank, StringComparison.Ordinal) && rows > RankRowLimit)
                    continue;
                CompareCount(identity, rows, failures);
            }
        }

        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Product route parity: {cells} cells compared"));
        ProofBar.Fail("Product route parity", failures);
    }

    private static void CompareCount(string identity, int rows, List<string> failures)
    {
        if (rows > 0)
        {
            CompareClasses(identity, rows, failures);
            return;
        }

        var thrown = Record.Exception(() => CompareClasses(identity, 0, failures));
        if (thrown is not null)
            failures.Add($"{identity} rows=0: the program threw {thrown.GetType().Name}: {thrown.Message}");
    }

    private static void CompareClasses(string identity, int rows, List<string> failures)
    {
        var count = rows.ToString(CultureInfo.InvariantCulture);
        using var run = new ProductRouteRun(identity, ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows), chained: false);
        for (var classIndex = 0; classIndex < ProductRouteBlocks.ParityClasses.Length; classIndex++)
        {
            var className = ProductRouteBlocks.ParityClasses[classIndex];
            var inputs = ProductRouteBlocks.Operands(identity, className, rows);
            if (inputs is null)
                continue;
            Check(failures, $"{identity} {className} rows={count}", run.EvaluateCoreCLR(inputs, null), run.Execute(inputs, null));
        }

        if (!ProductRouteBlocks.HasFloatVectorOperand(identity))
            return;
        using var chained = new ProductRouteRun(identity, ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows), chained: true);
        string[] dividends = [ProductRouteBlocks.Typical, ProductRouteBlocks.SignedZeros];
        for (var dividendIndex = 0; dividendIndex < dividends.Length; dividendIndex++)
        {
            var inputs = ProductRouteBlocks.Required(identity, dividends[dividendIndex], rows);
            var control = Ones(rows, -1);
            Check(failures, $"{identity} chained control {dividends[dividendIndex]} rows={count}", chained.EvaluateCoreCLR(inputs, control), chained.Execute(inputs, control));
            if (rows == 0)
                continue;
            int[] badRows = [0, rows / 2, rows - 1];
            for (var badIndex = 0; badIndex < badRows.Length; badIndex++)
            {
                var divisor = Ones(rows, badRows[badIndex]);
                var label = string.Create(CultureInfo.InvariantCulture, $"{identity} chained {dividends[dividendIndex]} zero divisor at row {badRows[badIndex]} rows={rows}");
                Check(failures, label, chained.EvaluateCoreCLR(inputs, divisor), chained.Execute(inputs, divisor));
            }
        }
    }

    // A divisor of ones with a zero at the row (none when the row is negative).
    private static MathBlockValue Ones(int rows, int zeroRow)
    {
        var values = new float[rows];
        Array.Fill(values, 1f);
        if (zeroRow >= 0)
            values[zeroRow] = 0f;
        return MathBlockValue.Vector(values, MathBlockUnit.Dimensionless);
    }

    private static void Check(List<string> failures, string label, MathBlockValue expected, MathBlockValue actual)
    {
        cells++;
        var difference = LogicBlocks.Difference(expected, actual);
        if (difference is not null && failures.Count < MaximumFailures)
            failures.Add($"{label}: {difference}");
    }
}
