using System.Globalization;
using System.Runtime.InteropServices;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Supprocom.MathBlocks.Tests.Proof;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Proves that the consumer kernel (MathBlockFusedExpression.CudaSource) reports the same invalid mask, outputs and validity as the CPU routines when the invalid bits are gathered per thread, OR-reduced across the warp and
/// issued as one atomic per warp, and times the kernel on invalid-heavy inputs. They need a CUDA device and are excluded from the device-free runs.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockDeviceInvalidMaskTests(ITestOutputHelper output)
{
    // Not a multiple of 32 or of the launch block size.
    private const int MaskRows = (1 << 20) + 7;
    private const int SanitizerRows = 3_001;
    private const int TimingRows = 1 << 24;
    private const uint QuietNaN = 0x7fc0_0000u;

    /// <summary>
    /// One kernel with three Number outputs (exponential of x, natural logarithm of y, x + y; one invalid-mask bit each) over 1,048,583 raw rows, launched with the default block size and with 100, 20 and 1 threads per block
    /// (the smallest FusedBlockSize allowed is 1, MathBlockLimitSeam.cs:33). Row sets: every row invalid, every 16th row invalid, a lone invalid row at lane 31 of a warp, a lone invalid row as the last row, no invalid row, invalid
    /// rows on different output nodes (several distinct mask bits, and each bit alone), 1,000 rows on the maximum grid and on 64 blocks (most threads run no loop iteration), and rows invalid only through the validity of an input
    /// (mask 0, output validity 0); 1, 7 and 31 rows (none, all and the last row invalid); a lone lane-31 row in the last block of a 256-thread grid (the block partly filled, and full). A second kernel of 34 operation nodes sets mask bits 32 and 33 (rows of 3e38) and 0 to 33 (a NaN row). The device mask must equal the OR of the CPU per-row results, and every output and validity
    /// bit must match the CPU bit for bit (a result that is not finite is the quiet NaN 0x7fc00000).
    /// With MATHBLOCKS_SANITIZER_SMALL=1 (for compute-sanitizer runs) every set is capped at a few thousand rows (3,001; the lane-31 last-block sets 2,148 and 2,048; the idle-thread sets 300) and every value is still checked.
    /// </summary>
    internal static IEnumerable<MathBlockFusedExpression> SharedExpressions()
    {
        var vector = MathBlockValue.Vector([0f]).Type;
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", vector);
        var y = builder.Input("y", vector);
        var exponential = builder.Apply("vector.exponential", 1, x);
        var logarithm = builder.Apply("vector.natural-logarithm", 1, y);
        var sum = builder.Apply("vector.add", 1, x, y);
        yield return MathBlockFusedExpression.Create(builder.Output("a", exponential).Output("b", logarithm).Output("c", sum).Build());
        yield return CreateBitsAbove31Expression();
    }

    private static MathBlockFusedExpression CreateBitsAbove31Expression()
    {
        var vector = MathBlockValue.Vector([0f]).Type;
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", vector);
        var z = builder.Input("z", vector);
        var node = builder.Apply("vector.add", 1, x, z);
        for (var step = 1; step < 32; step++)
            node = builder.Apply("vector.add", 1, node, z);
        node = builder.Apply("vector.multiply", 1, node, x);
        node = builder.Apply("vector.add", 1, node, z);
        return MathBlockFusedExpression.Create(builder.Output("t", node).Build());
    }

    /// <summary>Verifies the device invalid mask and outputs match CoreCLR on every invalid row set.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAInvalidMaskAndOutputsMatchTheCpuOnEveryInvalidRowSet()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        VectorBlockDriver.Initialize();
        var vector = MathBlockValue.Vector([0f]).Type;
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", vector);
        var y = builder.Input("y", vector);
        var exponential = builder.Apply("vector.exponential", 1, x);
        var logarithm = builder.Apply("vector.natural-logarithm", 1, y);
        var sum = builder.Apply("vector.add", 1, x, y);
        var expression = MathBlockFusedExpression.Create(
            builder.Output("a", exponential).Output("b", logarithm).Output("c", sum).Build());
        var bits = new[] { exponential, logarithm, sum }.Select(node => expression.MaskNodeIndexes.ToList().IndexOf(node)).ToArray();
        Assert.DoesNotContain(-1, bits);
        var xOrdinal = expression.VectorInputNames.ToList().IndexOf("x");
        var yOrdinal = expression.VectorInputNames.ToList().IndexOf("y");
        Assert.True(xOrdinal >= 0 && yOrdinal >= 0 && xOrdinal != yOrdinal);

        var module = MathBlockCudaSharedTestModule.GetModuleForFunction(expression.CudaKernelName);
        var table = new StringBuilder("row_set\tblock_size\texpected_mask\tdevice_mask\toutput_mismatches\tvalidity_mismatches\n");
        var failures = new List<string>();
        VectorBlockDriver.Require(VectorBlockDriver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction");
        var small = string.Equals(Environment.GetEnvironmentVariable("MATHBLOCKS_SANITIZER_SMALL"), "1", StringComparison.Ordinal);
        var rowSets = RowSets(small);
        rowSets.AddRange(EdgeRowSets(small));
        rowSets.AddRange(SmallRowSets(small));
        foreach (ref var rowSet in CollectionsMarshal.AsSpan(rowSets))
            CheckRowSet(function, bits, xOrdinal, yOrdinal, rowSet, table, failures);
        CheckBitsAbove31(failures, table, small ? SanitizerRows : MaskRows);

        output.WriteLine(table.ToString());
        Assert.True(failures.Count == 0, string.Join(" | ", failures));
    }

    /// <summary>
    /// Times the kernel alone (CUDA events, 3 warm-up and 21 timed launches) of vector.exponential and vector.natural-logarithm over 2^24 rows on five classes: typical, 100% overflow (the spoof price level, 1e4 to 6e4, as the
    /// argument of the exponential, and its negation for the logarithm), all bit patterns, every 16th row NaN, +Infinity, -Infinity, 0 or negative
    /// in turn, and 100% NaN. The table (function, class, rows, median_us, min_us, ns_per_row) goes to device-atomic-fix-timing.tsv beside the test assembly. Timing is data; nothing is asserted.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void CUDATimesTheExponentialAndLogarithmKernelsOnInvalidHeavyInputs()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        VectorBlockDriver.Initialize();
        var spoof = MathBlockSpoofFrameColumns.Get();
        var table = new StringBuilder("function\tclass\trows\tmedian_us\tmin_us\tns_per_row\n");
        foreach (var (identifier, name) in new[] { ("vector.exponential", "exponential"), ("vector.natural-logarithm", "natural logarithm") })
        {
            var isExponential = string.Equals(name, "exponential", StringComparison.Ordinal);
            var vector = MathBlockValue.Vector([0f]).Type;
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var expression = MathBlockFusedExpression.Create(builder.Output("y", builder.Apply(identifier, 1, builder.Input("x", vector))).Build());
            VectorBlockDriver.Require(VectorBlockDriver.cuModuleLoadData(out var module, MathBlockCudaTestPtx.Compile(expression.CudaSource, isExponential ? "device-invalid-mask-timing-exp.cu" : "device-invalid-mask-timing-log.cu")), "cuModuleLoadData");
            VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out var started, 0), "cuEventCreate");
            VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out var finished, 0), "cuEventCreate");
            try
            {
                VectorBlockDriver.Require(VectorBlockDriver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction");
                var classes = new (string Label, Func<uint[]> Make)[]
                {
                    ("typical", () => MathBlockDeviceKernelTimingTests.Fill(1, random => isExponential
                        ? MathBlockDeviceKernelTimingTests.Bits((random.NextDouble() * 194.0) - 105.0)
                        : MathBlockDeviceKernelTimingTests.Bits(random.NextDouble() * 10_000.0))),
                    (isExponential ? "100% overflow (1e4..6e4)" : "100% invalid (-6e4..-1e4)", () => PriceLevel(spoof, isExponential)),
                    ("all bit patterns", () => MathBlockDeviceKernelTimingTests.Fill(2, random => (uint)random.NextInt64(0, 1L << 32))),
                    ("every 16th row NaN, +Inf, -Inf, 0 or negative", EveryTimingSixteenth),
                    ("100% NaN", () => Enumerable.Repeat(QuietNaN, TimingRows).ToArray()),
                };
                foreach (var (label, make) in classes)
                {
                    var (median, minimum, _) = MathBlockDeviceKernelTimingTests.TimeKernel(function, started, finished, make());
                    table.Append(CultureInfo.InvariantCulture, $"{name}\t{label}\t{TimingRows}\t{median * 1e3:F2}\t{minimum * 1e3:F2}\t{median * 1e6 / TimingRows:F4}\n");
                }
            }
            finally
            {
                _ = VectorBlockDriver.cuEventDestroy(started);
                _ = VectorBlockDriver.cuEventDestroy(finished);
                _ = VectorBlockDriver.cuModuleUnload(module);
            }
        }

        File.WriteAllText(Path.Combine(AppContext.BaseDirectory, "device-atomic-fix-timing.tsv"), table.ToString());
        output.WriteLine(table.ToString());
    }

    private static uint[] PriceLevel((float[] Ratios, float[] Prices) spoof, bool positive)
    {
        var inputs = MathBlockDeviceKernelTimingTests.Tile(spoof.Prices);
        if (!positive)
        {
            for (var row = 0; row < inputs.Length; row++)
                inputs[row] |= MathBlockBits32.SignMask;
        }

        return inputs;
    }

    private static uint[] EveryTimingSixteenth()
    {
        var inputs = MathBlockDeviceKernelTimingTests.Fill(5, random => MathBlockDeviceKernelTimingTests.Bits((random.NextDouble() * 194.0) - 105.0));
        uint[] invalid = [QuietNaN, 0x7f80_0000u, 0xff80_0000u, 0u, MathBlockBits32.ToBits(-2.5f)];
        for (var row = 0; row < inputs.Length; row += 16)
            inputs[row] = invalid[(row / 16) % invalid.Length];
        return inputs;
    }

    // The row sets as the bits of x and y, with the optional row validity of x and of y (0 or 1 per row) and the grid in blocks (0: as many as the rows need). The finite base keeps all three outputs finite; an invalid row
    // spoils the output named. With small set (MATHBLOCKS_SANITIZER_SMALL) every set has 3,001 rows instead of 1,048,583, with the rows named moved inside.
    private static List<(string Label, uint[] X, uint[] Y, uint[]? ValidityX, uint[]? ValidityY, int GridBlocks)> RowSets(bool small)
    {
        // exp(x) is finite for 0.5 to 2.25; log(y) is finite and valid for y in 1.5 to 4.5; x + y is finite.
        var rows = small ? SanitizerRows : MaskRows;
        var laneRow = small ? (32 * 50) + 31 : (32 * 1000) + 31;
        var middleRow = small ? 1500 : 2000;
        var farRow = small ? 2501 : 70001;
        var sets = new List<(string, uint[], uint[], uint[]?, uint[]?, int)>();

        var allX = FiniteColumn(rows, 0.5f, 8);
        var allY = FiniteColumn(rows, 1.5f, 13);
        Array.Fill(allX, QuietNaN);
        Array.Fill(allY, MathBlockBits32.ToBits(-1f));
        sets.Add(("all rows invalid", allX, allY, null, null, 0));

        var sixteenthX = FiniteColumn(rows, 0.5f, 8);
        var sixteenthY = FiniteColumn(rows, 1.5f, 13);
        for (var row = 0; row < rows; row += 16)
        {
            sixteenthX[row] = 0x7f80_0000u;
            sixteenthY[row] = 0u;
        }

        sets.Add(("every 16th row invalid", sixteenthX, sixteenthY, null, null, 0));

        var laneX = FiniteColumn(rows, 0.5f, 8);
        laneX[laneRow] = QuietNaN;
        sets.Add(("lone invalid row at lane 31", laneX, FiniteColumn(rows, 1.5f, 13), null, null, 0));

        var lastY = FiniteColumn(rows, 1.5f, 13);
        lastY[rows - 1] = MathBlockBits32.ToBits(-3f);
        sets.Add(("lone invalid row as the last row", FiniteColumn(rows, 0.5f, 8), lastY, null, null, 0));

        sets.Add(("no invalid rows", FiniteColumn(rows, 0.5f, 8), FiniteColumn(rows, 1.5f, 13), null, null, 0));

        // Row 100: x NaN (the exponential and the sum); the middle row: y 0 (the logarithm alone); the far row: x and y of -3e38 (the logarithm and the sum, the exponential is 0).
        var mixedX = FiniteColumn(rows, 0.5f, 8);
        var mixedY = FiniteColumn(rows, 1.5f, 13);
        mixedX[100] = QuietNaN;
        mixedY[middleRow] = 0u;
        mixedX[farRow] = MathBlockBits32.ToBits(-3e38f);
        mixedY[farRow] = MathBlockBits32.ToBits(-3e38f);
        sets.Add(("invalid rows on different output nodes", mixedX, mixedY, null, null, 0));

        var onlyLogY = FiniteColumn(rows, 1.5f, 13);
        onlyLogY[rows - 1] = 0xff80_0000u;
        sets.Add(("logarithm alone, last row", FiniteColumn(rows, 0.5f, 8), onlyLogY, null, null, 0));
        return sets;
    }

    // Fewer rows than threads, and rows invalid only through input validity. Idle threads: most threads (whole warps, whatever the block size) run no iteration of the loop; row 100 spoils the exponential and the sum, the last row
    // the logarithm. Validity: finite values everywhere; rows invalid only through the validity of x (every 7th row) and of y (the last row): the mask stays 0, the outputs hold the computed values and the validity of the outputs
    // reached drops to 0.
    private static List<(string Label, uint[] X, uint[] Y, uint[]? ValidityX, uint[]? ValidityY, int GridBlocks)> EdgeRowSets(bool small)
    {
        var fewRows = small ? 300 : 1000;
        var rows = small ? SanitizerRows : MaskRows;
        var fewX = FiniteColumn(fewRows, 0.5f, 8);
        var fewY = FiniteColumn(fewRows, 1.5f, 13);
        fewX[100] = QuietNaN;
        fewY[fewRows - 1] = 0u;
        var validityX = Enumerable.Range(0, rows).Select(row => row % 7 == 0 ? 0u : 1u).ToArray();
        var validityY = Enumerable.Range(0, rows).Select(row => row == rows - 1 ? 0u : 1u).ToArray();
        return
        [
            ($"{fewRows} rows, maximum grid", fewX, fewY, null, null, MathBlocksCudaOptions.Default.FusedMaximumBlocks),
            ($"{fewRows} rows, 64 blocks", fewX, fewY, null, null, 64),
            ("invalid only through input validity", FiniteColumn(rows, 0.5f, 8), FiniteColumn(rows, 1.5f, 13), validityX, validityY, 0),
        ];
    }

    // The outputs, output validity and invalid mask the CPU routines give for one row set (a result that is not finite is the quiet NaN).
    private static (uint[][] Outputs, uint[][] Validity, ulong Mask) CpuExpected(int[] bits, uint[] xs, uint[] ys, uint[]? validityX, uint[]? validityY)
    {
        var rowCount = xs.Length;
        var expected = new uint[3][];
        var expectedValidity = new uint[3][];
        for (var column = 0; column < 3; column++)
        {
            expected[column] = new uint[rowCount];
            expectedValidity[column] = new uint[rowCount];
        }

        ulong expectedMask = 0;
        for (var row = 0; row < rowCount; row++)
        {
            var left = MathBlockBits32.FromBits(xs[row]);
            var right = MathBlockBits32.FromBits(ys[row]);
            var leftValid = validityX is null || validityX[row] != 0u ? 1u : 0u;
            var rightValid = validityY is null || validityY[row] != 0u ? 1u : 0u;
            float[] results = [MathBlockScalar.Exponential(left), MathBlockScalar.NaturalLogarithm(right), left + right];
            uint[] rowValidity = [leftValid, rightValid, leftValid & rightValid];
            for (var column = 0; column < 3; column++)
            {
                var finite = MathBlockBits32.IsFinite(results[column]);
                expected[column][row] = finite ? MathBlockBits32.ToBits(results[column]) : QuietNaN;
                expectedValidity[column][row] = rowValidity[column];
                if (!finite)
                    expectedMask |= 1UL << bits[column];
            }
        }

        return (expected, expectedValidity, expectedMask);
    }

    // One row set at each block size: the device against the CPU expectation.
    private static void CheckRowSet(
        IntPtr function,
        int[] bits,
        int xOrdinal,
        int yOrdinal,
        (string Label, uint[] X, uint[] Y, uint[]? ValidityX, uint[]? ValidityY, int GridBlocks) rowSet,
        StringBuilder table,
        List<string> failures)
    {
        var (label, xs, ys, validityX, validityY, gridBlocks) = rowSet;
        var rowCount = xs.Length;
        var (expected, expectedValidity, expectedMask) = CpuExpected(bits, xs, ys, validityX, validityY);
        foreach (var blockSize in new[] { MathBlocksCudaOptions.Default.FusedBlockSize, 100, 20, 1 })
        {
            var inputs = new uint[2][];
            inputs[xOrdinal] = xs;
            inputs[yOrdinal] = ys;
            var inputValidity = new uint[]?[2];
            inputValidity[xOrdinal] = validityX;
            inputValidity[yOrdinal] = validityY;
            var (device, validity, mask) = Launch(function, inputs, inputValidity, 3, blockSize, gridBlocks);
            long outputMismatches = 0;
            long validityMismatches = 0;
            for (var column = 0; column < 3; column++)
            {
                for (var row = 0; row < rowCount; row++)
                {
                    if (device[column][row] != expected[column][row])
                        outputMismatches++;
                    if (validity[column][row] != expectedValidity[column][row])
                        validityMismatches++;
                }
            }

            table.Append(CultureInfo.InvariantCulture, $"{label}\t{blockSize}\t0x{expectedMask:X}\t0x{mask:X}\t{outputMismatches}\t{validityMismatches}\n");
            if (mask != expectedMask || outputMismatches != 0 || validityMismatches != 0)
                failures.Add($"{label} (block {blockSize}): mask expected 0x{expectedMask:X} got 0x{mask:X}, {outputMismatches} output mismatches, {validityMismatches} validity mismatches");
        }
    }

    // Row sets of other sizes. (a) Fewer than 32 rows in all (1, 7 and 31): lanes with no row still join the shuffle; none invalid, all invalid, and the last row invalid. (c) A lone invalid row at lane 31 of a warp in the last block
    // of the grid and nowhere else, at the default block size of 256 (rows 25,700: the last block holds 100 rows, so the row is row 25,631, lane 31 of its first warp; rows 25,600: the last block is full, row 25,599 is lane 31 of its
    // last warp). The finite base keeps the three outputs finite; x NaN spoils the exponential and the sum, y 0 the logarithm.
    private static List<(string Label, uint[] X, uint[] Y, uint[]? ValidityX, uint[]? ValidityY, int GridBlocks)> SmallRowSets(bool small)
    {
        var sets = new List<(string, uint[], uint[], uint[]?, uint[]?, int)>();
        foreach (var count in new[] { 1, 7, 31 })
        {
            sets.Add(($"{count} rows, none invalid", FiniteColumn(count, 0.5f, 8), FiniteColumn(count, 1.5f, 13), null, null, 0));
            var allX = FiniteColumn(count, 0.5f, 8);
            var allY = FiniteColumn(count, 1.5f, 13);
            Array.Fill(allX, QuietNaN);
            Array.Fill(allY, 0u);
            sets.Add(($"{count} rows, all invalid", allX, allY, null, null, 0));
            var lastX = FiniteColumn(count, 0.5f, 8);
            lastX[count - 1] = QuietNaN;
            sets.Add(($"{count} rows, last row invalid", lastX, FiniteColumn(count, 1.5f, 13), null, null, 0));
        }

        foreach (var (label, count, row) in new[] { ("last block partly filled", small ? 2_148 : 25_700, small ? 2_079 : 25_631), ("last block full", small ? 2_048 : 25_600, small ? 2_047 : 25_599) })
        {
            var x = FiniteColumn(count, 0.5f, 8);
            x[row] = QuietNaN;
            sets.Add(($"lone invalid row at lane 31 of the last block, {label}", x, FiniteColumn(count, 1.5f, 13), null, null, 0));
        }

        return sets;
    }

    // A finite column of count rows: first + (row % period) * 0.25.
    private static uint[] FiniteColumn(int count, float first, int period) =>
        Enumerable.Range(0, count).Select(row => MathBlockBits32.ToBits(first + ((row % period) * 0.25f))).ToArray();

    // A chain of 34 operation nodes (bits 0 to 33 of the mask): t0 = x + z, t1 to t31 = t + z, t32 = t31 * x, t33 = t32 + z. With z = 0 every node holds x until t32 = x * x, so a row with x = 3e38 sets bits 32 and 33 only, a NaN row sets
    // bits 0 to 33, and the device mask must equal the CPU OR (bits at or above 32 are the upper half of the 64-bit value shuffled and ORed across the warp).
    private static void CheckBitsAbove31(List<string> failures, StringBuilder table, int rowCount)
    {
        var expression = CreateBitsAbove31Expression();
        Assert.Equal(34, expression.MaskNodeIndexes.Count);
        var xOrdinal = expression.VectorInputNames.ToList().IndexOf("x");
        var zOrdinal = expression.VectorInputNames.ToList().IndexOf("z");
        var module = MathBlockCudaSharedTestModule.GetModuleForFunction(expression.CudaKernelName);
        VectorBlockDriver.Require(VectorBlockDriver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction");
        foreach (var (label, xs) in ChainRowSets(rowCount))
        {
            var rows = xs.Length;
            var expected = new uint[rows];
            ulong expectedMask = 0;
            for (var row = 0; row < rows; row++)
            {
                var value = MathBlockBits32.FromBits(xs[row]);
                var current = value + 0f;
                var bitsSet = 0UL;
                for (var step = 0; step < 34; step++)
                {
                    if (step == 32)
                        current *= value;
                    else if (step > 0)
                        current += 0f;
                    if (!MathBlockBits32.IsFinite(current))
                        bitsSet |= 1UL << step;
                }

                expectedMask |= bitsSet;
                expected[row] = MathBlockBits32.IsFinite(current) ? MathBlockBits32.ToBits(current) : QuietNaN;
            }

            foreach (var blockSize in new[] { MathBlocksCudaOptions.Default.FusedBlockSize, 100, 20 })
            {
                var inputs = new uint[2][];
                inputs[xOrdinal] = xs;
                inputs[zOrdinal] = new uint[rows];
                var (device, validity, mask) = Launch(function, inputs, new uint[]?[2], 1, blockSize, 0);
                var outputMismatches = device[0].Where((value, row) => value != expected[row]).LongCount();
                var validityMismatches = validity[0].LongCount(value => value != 1u);
                table.Append(CultureInfo.InvariantCulture, $"{label}\t{blockSize}\t0x{expectedMask:X}\t0x{mask:X}\t{outputMismatches}\t{validityMismatches}\n");
                if (mask != expectedMask || outputMismatches != 0 || validityMismatches != 0)
                    failures.Add($"{label} (block {blockSize}): mask expected 0x{expectedMask:X} got 0x{mask:X}, {outputMismatches} output mismatches, {validityMismatches} validity mismatches");
            }
        }
    }

    private static List<(string Label, uint[] X)> ChainRowSets(int rows)
    {
        uint[] Base() => Enumerable.Range(0, rows).Select(row => MathBlockBits32.ToBits(1.5f + ((row % 8) * 0.25f))).ToArray();
        var overflowLast = Base();
        overflowLast[rows - 1] = MathBlockBits32.ToBits(3e38f);
        var overflowEverySixteenth = Base();
        for (var row = 5; row < rows; row += 16)
            overflowEverySixteenth[row] = MathBlockBits32.ToBits(3e38f);
        var nan = Base();
        nan[31] = QuietNaN;
        return
        [
            ("chain, bit 32 and 33 only, last row", overflowLast),
            ("chain, bit 32 and 33 only, every 16th row", overflowEverySixteenth),
            ("chain, bits 0 to 33, lone NaN row", nan),
            ("chain, no invalid rows", Base()),
        ];
    }

    private static unsafe (uint[][] Outputs, uint[][] Validity, ulong Mask) Launch(IntPtr function, uint[][] inputs, uint[]?[] inputValidity, int outputCount, int blockSize, int gridBlocks)
    {
        var rows = inputs[0].Length;
        var allocations = new List<ulong>();
        try
        {
            var inputBuffers = inputs.Select(values => Upload(allocations, values)).ToArray();
            var inputTable = Upload(allocations, inputBuffers);
            var scalars = Upload(allocations, new float[1]);
            var outputBuffers = Enumerable.Range(0, outputCount).Select(_ => Allocate(allocations, rows * sizeof(uint))).ToArray();
            var validityBuffers = Enumerable.Range(0, outputCount).Select(_ => Allocate(allocations, rows * sizeof(uint))).ToArray();
            var outputTable = Upload(allocations, outputBuffers);
            var validityTable = Upload(allocations, validityBuffers);
            var maskBuffer = Upload(allocations, new ulong[1]);
            // The row validity of each vector input, or a null pointer for an input that is valid in every row; the table is null when no input has any.
            ulong inputValidityTable = inputValidity.Any(values => values is not null)
                ? Upload(allocations, inputValidity.Select(values => values is null ? 0UL : Upload(allocations, values)).ToArray())
                : 0;
            long rowCount = rows;
            var parameters = stackalloc IntPtr[7];
            parameters[0] = (IntPtr)(&inputTable);
            parameters[1] = (IntPtr)(&scalars);
            parameters[2] = (IntPtr)(&inputValidityTable);
            parameters[3] = (IntPtr)(&rowCount);
            parameters[4] = (IntPtr)(&outputTable);
            parameters[5] = (IntPtr)(&validityTable);
            parameters[6] = (IntPtr)(&maskBuffer);
            var options = MathBlocksCudaOptions.Default;
            var blocks = gridBlocks > 0
                ? (uint)gridBlocks
                : (uint)Math.Min((long)options.FusedMaximumBlocks, (rows + blockSize - 1L) / blockSize);
            VectorBlockDriver.Require(
                VectorBlockDriver.cuLaunchKernel(function, blocks, 1, 1, (uint)blockSize, 1, 1, 0, IntPtr.Zero, (IntPtr)parameters, IntPtr.Zero),
                "cuLaunchKernel");
            VectorBlockDriver.Require(VectorBlockDriver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
            var outputs = outputBuffers.Select(buffer => Download(buffer, rows)).ToArray();
            var validity = validityBuffers.Select(buffer => Download(buffer, rows)).ToArray();
            ulong mask = 0;
            VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyDtoH((IntPtr)(&mask), maskBuffer, new UIntPtr(8)), "cuMemcpyDtoH");
            return (outputs, validity, mask);
        }
        finally
        {
            foreach (ref var pointer in CollectionsMarshal.AsSpan(allocations))
                _ = VectorBlockDriver.cuMemFree(pointer);
        }
    }

    private static ulong Allocate(List<ulong> allocations, int bytes)
    {
        VectorBlockDriver.Require(VectorBlockDriver.cuMemAlloc(out var pointer, new UIntPtr((uint)Math.Max(bytes, 8))), "cuMemAlloc");
        allocations.Add(pointer);
        return pointer;
    }

    private static unsafe ulong Upload<T>(List<ulong> allocations, T[] values)
        where T : unmanaged
    {
        var bytes = values.Length * sizeof(T);
        var pointer = Allocate(allocations, bytes);
        fixed (T* source = values)
            VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(pointer, (IntPtr)source, new UIntPtr((uint)bytes)), "cuMemcpyHtoD");
        return pointer;
    }

    private static unsafe uint[] Download(ulong buffer, int rows)
    {
        var result = new uint[rows];
        fixed (uint* destination = result)
            VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyDtoH((IntPtr)destination, buffer, new UIntPtr((uint)(rows * sizeof(uint)))), "cuMemcpyDtoH");
        return result;
    }
}
