using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Bit parity, in value bits and in validity, of every vector arithmetic, logic and shape block between CoreCLR and the device through the public MathBlocksCUDAProgram, at row counts that
/// span several device blocks (0, 1, 127, 128, 129, 4,095, 65,537 and 262,144), at one count above 65,535 times 128 rows, and for any, all and true-count above 2^24 rows. Each count is run
/// on the classes of the cost matrix (the Invalid class holds every vector operand as an invalid value, which is the only way a non-finite row reaches this route from outside) and on the
/// NonFinite class (finite operands whose exact result is not finite at the first, middle and last row), on the seeded classes Counts, Extreme, NearOverflow, Subnormal and DomainEdge, and once more in a chained program where a divide produces the operand: its zero
/// divisors make a row that is not finite, for a dividend of ordinary values and for zeros (zero over zero is NaN). The expected result is the program on CoreCLR. At zero rows a block whose
/// CoreCLR result for an empty vector is invalid is not accepted by the block and is listed on the console, not failed. The Facts of large counts have LargeCount in their names; a
/// filter that leaves them out is <c>FullyQualifiedName~ProductRouteParityTests&amp;FullyQualifiedName!~LargeCount</c>.
/// </summary>
[Collection("CudaCard")]
public sealed class ProductRouteParityTests
{
    private const int MaximumFailures = 20;

    // One count above 65,535 times 128 rows (8,388,480): 129 rows more.
    private const int BigRows = (65_535 * 128) + 129;

    // One count above 2^24 + 1 trues: the float of the count of true rows cannot be exact there.
    private const int HugeRows = (1 << 24) + 1;

    // The device rank of a row compares it with every other row, so its cost is O(n^2) in the rows on the device (my reading of the kernel's cost; it is not measured). On CoreCLR the block
    // sorts the indices once, then walks the sorted run (Supprocom.MathBlocks/Blocks/Vector/Rank/V1/VectorRankV1Block.Cpu.cs:9-23): O(n log n) (SortedIndices, Primitives/MathBlockCollectionPrimitives.cs:121).
    private const int RankRowLimit = 65_537;

    // The compute-sanitizer switch, read as the other tests of the repo read it (batch/round4 MathBlockDeviceInvalidMaskTests.cs:57): a few counts, the classes Typical, Mixed and NonFinite,
    // and the chained divide at 129 rows only; every block is still compared.
    private static readonly int[] SmallCounts = [0, 1, 127, 128, 129, 4095];

    private static readonly int[] RowCounts = [0, 1, 127, 128, 129, 4095, 65_537, 262_144];

    private static readonly bool SmallRun = string.Equals(Environment.GetEnvironmentVariable("MATHBLOCKS_SANITIZER_SMALL"), "1", StringComparison.Ordinal);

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

    /// <summary>Verifies every block but rank (which compares every row with every other) at 8,388,609 rows, which is more than 65,535 times 128.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceMatchesCoreCLRAtTheLargeCountAboveSixtyFiveThousandBlocksThroughTheProgram() =>
        Compare([.. ProductRouteBlocks.All.Where(identity => !string.Equals(identity, ProductRouteBlocks.Rank, StringComparison.Ordinal))], [BigRows]);

    /// <summary>Verifies any, all and true-count at 16,777,217 rows: all true (the count is 2^24 + 1, not exact as a float), all false, alternating and the typical flags.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceMatchesCoreCLRForTheBooleanReducersAtTheLargeCountAboveTwoToTheTwentyFourthThroughTheProgram()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        string[] identities = [.. LogicBlocks.WholeVectorReducers, "boolean-vector.true-count@1"];
        for (var identityIndex = 0; identityIndex < identities.Length; identityIndex++)
        {
            var identity = identities[identityIndex];
            using var run = new ProductRouteRun(identity, ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, HugeRows), chained: false);
            var allTrue = new bool[HugeRows];
            Array.Fill(allTrue, true);
            var alternating = new bool[HugeRows];
            for (var row = 0; row < alternating.Length; row += 2)
                alternating[row] = true;
            MathBlockValue[][] cases =
            [
                ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, HugeRows),
                [MathBlockValue.BooleanVector(allTrue)],
                [MathBlockValue.BooleanVector(new bool[HugeRows])],
                [MathBlockValue.BooleanVector(alternating)]
            ];
            for (var caseIndex = 0; caseIndex < cases.Length; caseIndex++)
                Check(failures, $"{identity} case {caseIndex.ToString(CultureInfo.InvariantCulture)} rows={HugeRows.ToString(CultureInfo.InvariantCulture)}", run.EvaluateCoreCLR(cases[caseIndex], null), run.Execute(cases[caseIndex], null));
        }

        ProofBar.Fail("Product route parity above 2^24 rows", failures);
    }

    private static void Compare(string[] identities, int[] counts)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var supported = MathBlocksCUDAWorker.SupportedBlockIdentities.ToHashSet(StringComparer.Ordinal);
        var failures = new List<string>();
        cells = 0;
        var divisorCache = new Dictionary<(int Rows, int ZeroRow), MathBlockValue>();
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
                if (SmallRun && Array.IndexOf(SmallCounts, rows) < 0)
                    continue;
                // vector.rank is O(n^2) on the device (every row counts the rows below it); a cell that takes minutes breaks the one-hour budget, so it stops at 65,537 rows.
                if (string.Equals(identity, ProductRouteBlocks.Rank, StringComparison.Ordinal) && rows > RankRowLimit)
                    continue;
                CompareCount(identity, rows, divisorCache, failures);
            }
        }

        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Product route parity: {cells} cells compared{(SmallRun ? " (MATHBLOCKS_SANITIZER_SMALL)" : string.Empty)}"));
        ProofBar.Fail("Product route parity", failures);
    }

    private static void CompareCount(string identity, int rows, Dictionary<(int Rows, int ZeroRow), MathBlockValue> divisorCache, List<string> failures)
    {
        if (rows > 0)
        {
            CompareClasses(identity, rows, divisorCache, failures);
            return;
        }

        try
        {
            CompareClasses(identity, 0, divisorCache, failures);
        }
        catch (Exception exception) when (exception is InvalidOperationException or ArgumentException or NotSupportedException)
        {
            failures.Add($"{identity} rows=0: the program threw {exception.GetType().Name}: {exception.Message}");
        }
    }

    private static void CompareClasses(string identity, int rows, Dictionary<(int Rows, int ZeroRow), MathBlockValue> divisorCache, List<string> failures)
    {
        var count = rows.ToString(CultureInfo.InvariantCulture);
        using var run = new ProductRouteRun(identity, ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows), chained: false);
        for (var classIndex = 0; classIndex < ProductRouteBlocks.ParityClasses.Length; classIndex++)
        {
            var className = ProductRouteBlocks.ParityClasses[classIndex];
            var inputs = ProductRouteBlocks.Operands(identity, className, rows);
            if (inputs is null || (SmallRun && string.Equals(className, ProductRouteBlocks.Invalid, StringComparison.Ordinal))
                || (SmallRun && (string.Equals(className, ProductRouteBlocks.SignedZeros, StringComparison.Ordinal) || string.Equals(className, ProductRouteBlocks.Ties, StringComparison.Ordinal))))
                continue;
            CheckParallel(failures, $"{identity} {className} rows={count}", run, inputs, null);
        }

        if (!ProductRouteBlocks.HasFloatVectorOperand(identity) || (SmallRun && rows != 129))
            return;
        using var chained = new ProductRouteRun(identity, ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, rows), chained: true);
        string[] dividends = [ProductRouteBlocks.Typical, ProductRouteBlocks.SignedZeros];
        for (var dividendIndex = 0; dividendIndex < dividends.Length; dividendIndex++)
        {
            var inputs = ProductRouteBlocks.Required(identity, dividends[dividendIndex], rows);
            var control = CachedOnes(divisorCache, rows, -1);
            CheckParallel(failures, $"{identity} chained control {dividends[dividendIndex]} rows={count}", chained, inputs, control);
            if (rows == 0)
                continue;
            int[] badRows = [0, rows / 2, rows - 1];
            for (var badIndex = 0; badIndex < badRows.Length; badIndex++)
            {
                var divisor = CachedOnes(divisorCache, rows, badRows[badIndex]);
                var label = string.Create(CultureInfo.InvariantCulture, $"{identity} chained {dividends[dividendIndex]} zero divisor at row {badRows[badIndex]} rows={rows}");
                CheckParallel(failures, label, chained, inputs, divisor);
            }
        }
    }

    private static void CheckParallel(List<string> failures, string label, ProductRouteRun run, MathBlockValue[] inputs, MathBlockValue? divisor)
    {
        MathBlockValue expected = default;
        MathBlockValue actual = default;
        Parallel.Invoke(
            () => expected = run.EvaluateCoreCLR(inputs, divisor),
            () => actual = run.Execute(inputs, divisor));
        Check(failures, label, expected, actual);
    }

    // Reuses all-ones and single-zero divisor vectors across blocks within one Compare run.
    private static MathBlockValue CachedOnes(Dictionary<(int Rows, int ZeroRow), MathBlockValue> cache, int rows, int zeroRow)
    {
        var key = (rows, zeroRow);
        if (!cache.TryGetValue(key, out var value))
        {
            value = Ones(rows, zeroRow);
            cache[key] = value;
        }

        return value;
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
