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
public sealed class MathBlockDeviceInvalidMaskTests(ITestOutputHelper output)
{
    // Not a multiple of 32 or of the launch block size.
    private const int MaskRows = (1 << 20) + 7;
    private const int TimingRows = 1 << 24;
    private const uint QuietNaN = 0x7fc0_0000u;

    /// <summary>
    /// One kernel with three Number outputs (exponential of x, natural logarithm of y, x + y; one invalid-mask bit each) over 1,048,583 raw rows, launched with the default block size and with 100, 20 and 1 threads per block
    /// (the smallest FusedBlockSize allowed is 1, MathBlockLimitSeam.cs:33). Row sets: every row invalid, every 16th row invalid, a lone invalid row at lane 31 of a warp, a lone invalid row as the last row, no invalid row, invalid
    /// rows on different output nodes (several distinct mask bits, and each bit alone), 1,000 rows on the maximum grid and on 64 blocks (most threads run no loop iteration), and rows invalid only through the validity of an input
    /// (mask 0, output validity 0). A second kernel of 34 operation nodes sets mask bits 32 and 33 (rows of 3e38) and 0 to 33 (a NaN row). The device mask must equal the OR of the CPU per-row results, and every output and validity
    /// bit must match the CPU bit for bit (a result that is not finite is the quiet NaN 0x7fc00000).
    /// </summary>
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

        VectorBlockDriver.Require(VectorBlockDriver.cuModuleLoadData(out var module, MathBlockCudaDeviceModule.CompilePtx(expression.CudaSource)), "cuModuleLoadData");
        var table = new StringBuilder("row_set\tblock_size\texpected_mask\tdevice_mask\toutput_mismatches\tvalidity_mismatches\n");
        var failures = new List<string>();
        try
        {
            VectorBlockDriver.Require(VectorBlockDriver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction");
            foreach (ref var rowSet in CollectionsMarshal.AsSpan(RowSets()))
                CheckRowSet(function, bits, xOrdinal, yOrdinal, rowSet, table, failures);
            CheckBitsAbove31(failures, table);
        }
        finally
        {
            _ = VectorBlockDriver.cuModuleUnload(module);
        }

        output.WriteLine(table.ToString());
        Assert.True(failures.Count == 0, string.Join(" | ", failures));
    }

    /// <summary>
    /// Times the kernel alone (CUDA events, 3 warm-up and 21 timed launches) of vector.exponential and vector.natural-logarithm over 2^24 rows on five classes: typical, 100% overflow (the real price level, 1e4 to 6e4, as the
    /// argument of the exponential, and its negation for the logarithm; a deterministic draw over the same range when the real frame file does not exist), all bit patterns, every 16th row NaN, +Infinity, -Infinity, 0 or negative
    /// in turn, and 100% NaN. The table (function, class, rows, median_us, min_us, ns_per_row) goes to device-atomic-fix-timing.tsv beside the test assembly. Timing is data; nothing is asserted.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void CUDATimesTheExponentialAndLogarithmKernelsOnInvalidHeavyInputs()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        VectorBlockDriver.Initialize();
        var real = MathBlockDeviceKernelTimingTests.RealColumns();
        var table = new StringBuilder("function\tclass\trows\tmedian_us\tmin_us\tns_per_row\n");
        foreach (var (identifier, name) in new[] { ("vector.exponential", "exponential"), ("vector.natural-logarithm", "natural logarithm") })
        {
            var isExponential = string.Equals(name, "exponential", StringComparison.Ordinal);
            var vector = MathBlockValue.Vector([0f]).Type;
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var expression = MathBlockFusedExpression.Create(builder.Output("y", builder.Apply(identifier, 1, builder.Input("x", vector))).Build());
            VectorBlockDriver.Require(VectorBlockDriver.cuModuleLoadData(out var module, MathBlockCudaDeviceModule.CompilePtx(expression.CudaSource)), "cuModuleLoadData");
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
                    (isExponential ? "100% overflow (1e4..6e4)" : "100% invalid (-6e4..-1e4)", () => PriceLevel(real, isExponential)),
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

    private static uint[] PriceLevel((float[] Ratios, float[] Prices)? real, bool positive)
    {
        var inputs = real is { } columns
            ? MathBlockDeviceKernelTimingTests.Tile(columns.Prices)
            : MathBlockDeviceKernelTimingTests.Fill(3, random => MathBlockDeviceKernelTimingTests.Bits(10_000.0 + (random.NextDouble() * 50_000.0)));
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
    // spoils the output named.
    private static List<(string Label, uint[] X, uint[] Y, uint[]? ValidityX, uint[]? ValidityY, int GridBlocks)> RowSets()
    {
        // exp(x) is finite for 0.5 to 2.25; log(y) is finite and valid for y in 1.5 to 4.5; x + y is finite.
        uint[] BaseX(int count = MaskRows) => Enumerable.Range(0, count).Select(row => MathBlockBits32.ToBits(0.5f + ((row % 8) * 0.25f))).ToArray();
        uint[] BaseY(int count = MaskRows) => Enumerable.Range(0, count).Select(row => MathBlockBits32.ToBits(1.5f + ((row % 13) * 0.25f))).ToArray();
        var sets = new List<(string, uint[], uint[], uint[]?, uint[]?, int)>();

        var allX = BaseX();
        var allY = BaseY();
        Array.Fill(allX, QuietNaN);
        Array.Fill(allY, MathBlockBits32.ToBits(-1f));
        sets.Add(("all rows invalid", allX, allY, null, null, 0));

        var sixteenthX = BaseX();
        var sixteenthY = BaseY();
        for (var row = 0; row < MaskRows; row += 16)
        {
            sixteenthX[row] = 0x7f80_0000u;
            sixteenthY[row] = 0u;
        }

        sets.Add(("every 16th row invalid", sixteenthX, sixteenthY, null, null, 0));

        var laneX = BaseX();
        laneX[(32 * 1000) + 31] = QuietNaN;
        sets.Add(("lone invalid row at lane 31", laneX, BaseY(), null, null, 0));

        var lastY = BaseY();
        lastY[MaskRows - 1] = MathBlockBits32.ToBits(-3f);
        sets.Add(("lone invalid row as the last row", BaseX(), lastY, null, null, 0));

        sets.Add(("no invalid rows", BaseX(), BaseY(), null, null, 0));

        // Row 100: x NaN (the exponential and the sum); row 2000: y 0 (the logarithm alone); row 70001: x and y of -3e38 (the logarithm and the sum, the exponential is 0).
        var mixedX = BaseX();
        var mixedY = BaseY();
        mixedX[100] = QuietNaN;
        mixedY[2000] = 0u;
        mixedX[70001] = MathBlockBits32.ToBits(-3e38f);
        mixedY[70001] = MathBlockBits32.ToBits(-3e38f);
        sets.Add(("invalid rows on different output nodes", mixedX, mixedY, null, null, 0));

        var onlyLogX = BaseX();
        var onlyLogY = BaseY();
        onlyLogY[MaskRows - 1] = 0xff80_0000u;
        sets.Add(("logarithm alone, last row", onlyLogX, onlyLogY, null, null, 0));

        // Fewer rows than threads: most threads (whole warps, whatever the block size) run no iteration of the loop. Row 100 spoils the exponential and the sum, the last row the logarithm.
        const int FewRows = 1000;
        var fewX = BaseX(FewRows);
        var fewY = BaseY(FewRows);
        fewX[100] = QuietNaN;
        fewY[FewRows - 1] = 0u;
        sets.Add(("1000 rows, maximum grid", fewX, fewY, null, null, MathBlocksCudaOptions.Default.FusedMaximumBlocks));
        sets.Add(("1000 rows, 64 blocks", fewX, fewY, null, null, 64));

        // Finite values everywhere; rows invalid only through the validity of x (every 7th row) and of y (the last row): the mask stays 0, the outputs hold the computed values and the validity of the outputs reached drops to 0.
        var validityX = Enumerable.Range(0, MaskRows).Select(row => row % 7 == 0 ? 0u : 1u).ToArray();
        var validityY = Enumerable.Range(0, MaskRows).Select(row => row == MaskRows - 1 ? 0u : 1u).ToArray();
        sets.Add(("invalid only through input validity", BaseX(), BaseY(), validityX, validityY, 0));
        return sets;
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

    // A chain of 34 operation nodes (bits 0 to 33 of the mask): t0 = x + z, t1 to t31 = t + z, t32 = t31 * x, t33 = t32 + z. With z = 0 every node holds x until t32 = x * x, so a row with x = 3e38 sets bits 32 and 33 only, a NaN row sets
    // bits 0 to 33, and the device mask must equal the CPU OR (bits at or above 32 are the upper half of the 64-bit value shuffled and ORed across the warp).
    private static void CheckBitsAbove31(List<string> failures, StringBuilder table)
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
        var expression = MathBlockFusedExpression.Create(builder.Output("t", node).Build());
        Assert.Equal(34, expression.MaskNodeIndexes.Count);
        var xOrdinal = expression.VectorInputNames.ToList().IndexOf("x");
        var zOrdinal = expression.VectorInputNames.ToList().IndexOf("z");
        VectorBlockDriver.Require(VectorBlockDriver.cuModuleLoadData(out var module, MathBlockCudaDeviceModule.CompilePtx(expression.CudaSource)), "cuModuleLoadData");
        try
        {
            VectorBlockDriver.Require(VectorBlockDriver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction");
            foreach (var (label, xs) in ChainRowSets())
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
        finally
        {
            _ = VectorBlockDriver.cuModuleUnload(module);
        }
    }

    private static List<(string Label, uint[] X)> ChainRowSets()
    {
        uint[] Base() => Enumerable.Range(0, MaskRows).Select(row => MathBlockBits32.ToBits(1.5f + ((row % 8) * 0.25f))).ToArray();
        var overflowLast = Base();
        overflowLast[MaskRows - 1] = MathBlockBits32.ToBits(3e38f);
        var overflowEverySixteenth = Base();
        for (var row = 5; row < MaskRows; row += 16)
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
