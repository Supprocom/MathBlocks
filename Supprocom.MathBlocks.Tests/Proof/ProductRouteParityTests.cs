using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Bit parity, in value bits and in validity, of every vector arithmetic and logic block between CoreCLR and the device through the public MathBlocksCUDAProgram, at row counts that span
/// several device blocks (1, 127, 128, 129, 4,095, 65,537 and 262,144) and at one count above 65,535 times 128 rows. Each count is run on the five input classes of the cost matrix (the
/// Invalid class holds every vector operand as an invalid value, which is the only way a non-finite row reaches this route from outside), and once more in a chained program where a
/// divide produces the operand: its zero divisors make a row that is not finite, at the first, the middle and the last row, for a dividend of ordinary values and for zeros (zero over zero is
/// NaN). The program, not the block, holds the validity rule of the device (a non-finite row makes the vector comparisons and the select invalid), so the expected result is the program on CoreCLR.
/// </summary>
public sealed class ProductRouteParityTests
{
    private const int MaximumFailures = 20;

    // One count above 65,535 times 128 rows (8,388,480): 129 rows more.
    private const int BigRows = (65_535 * 128) + 129;

    private static readonly int[] RowCounts = [1, 127, 128, 129, 4095, 65_537, 262_144];

    /// <summary>Verifies the vector arithmetic blocks at the row counts that span several device blocks.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceMatchesCoreCLRForTheVectorArithmeticBlocksThroughTheProgram() => Compare(ProductRouteBlocks.Arithmetic, RowCounts);

    /// <summary>Verifies the vector and Boolean-vector logic blocks at the row counts that span several device blocks.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceMatchesCoreCLRForTheVectorLogicBlocksThroughTheProgram() => Compare(ProductRouteBlocks.Logic, RowCounts);

    /// <summary>Verifies every arithmetic and logic block at 8,388,609 rows, which is more than 65,535 times 128.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceMatchesCoreCLRAboveSixtyFiveThousandBlocksOfOneHundredTwentyEightRowsThroughTheProgram() => Compare(ProductRouteBlocks.All, [BigRows]);

    private static void Compare(string[] identities, int[] counts)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var supported = MathBlocksCUDAWorker.SupportedBlockIdentities.ToHashSet(StringComparer.Ordinal);
        var failures = new List<string>();
        for (var identityIndex = 0; identityIndex < identities.Length; identityIndex++)
        {
            var identity = identities[identityIndex];
            if (!supported.Contains(identity))
            {
                failures.Add($"{identity}: not in MathBlocksCUDAWorker.SupportedBlockIdentities");
                continue;
            }

            for (var countIndex = 0; countIndex < counts.Length; countIndex++)
                CompareCount(identity, counts[countIndex], failures);
        }

        ProofBar.Fail("Product route parity", failures);
    }

    private static void CompareCount(string identity, int rows, List<string> failures)
    {
        using var run = new ProductRouteRun(identity, ProductRouteBlocks.Operands(identity, ProductRouteBlocks.Typical, rows), chained: false);
        for (var classIndex = 0; classIndex < ProductRouteBlocks.Classes.Length; classIndex++)
        {
            var className = ProductRouteBlocks.Classes[classIndex];
            var inputs = ProductRouteBlocks.Operands(identity, className, rows);
            Check(failures, $"{identity} {className} rows={rows.ToString(CultureInfo.InvariantCulture)}", run.EvaluateCoreCLR(inputs, null), run.Execute(inputs, null));
        }

        if (!ProductRouteBlocks.HasFloatVectorOperand(identity))
            return;
        using var chained = new ProductRouteRun(identity, ProductRouteBlocks.Operands(identity, ProductRouteBlocks.Typical, rows), chained: true);
        string[] dividends = [ProductRouteBlocks.Typical, ProductRouteBlocks.SignedZeros];
        for (var dividendIndex = 0; dividendIndex < dividends.Length; dividendIndex++)
        {
            var inputs = ProductRouteBlocks.Operands(identity, dividends[dividendIndex], rows);
            var control = Ones(rows, -1);
            Check(failures, $"{identity} chained control {dividends[dividendIndex]} rows={rows.ToString(CultureInfo.InvariantCulture)}", chained.EvaluateCoreCLR(inputs, control), chained.Execute(inputs, control));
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
        var difference = LogicBlocks.Difference(expected, actual);
        if (difference is not null && failures.Count < MaximumFailures)
            failures.Add($"{label}: {difference}");
    }
}
