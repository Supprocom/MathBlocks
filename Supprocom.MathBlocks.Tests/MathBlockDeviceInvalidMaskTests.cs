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
    /// One kernel with three Number outputs (exponential of x, natural logarithm of y, x + y; one invalid-mask bit each) over 1,048,583 raw rows, launched with the default block size and with 100 threads per block (a last warp of
    /// 4 lanes). Row sets: every row invalid, every 16th row invalid, a lone invalid row at lane 31 of a warp, a lone invalid row as the last row, no invalid row, and invalid rows on different output nodes (several distinct mask
    /// bits, and each bit alone). The device mask must equal the OR of the CPU per-row results, and every output and validity bit must match the CPU bit for bit (a result that is not finite is the quiet NaN 0x7fc00000, validity 1).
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
        var table = new StringBuilder("row_set\tblock_size\texpected_mask\tdevice_mask\toutput_mismatches\tvalidity_not_one\n");
        var failures = new List<string>();
        try
        {
            VectorBlockDriver.Require(VectorBlockDriver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction");
            foreach (var (label, xs, ys) in RowSets())
            {
                var expected = new uint[3][];
                for (var column = 0; column < 3; column++)
                    expected[column] = new uint[MaskRows];
                ulong expectedMask = 0;
                for (var row = 0; row < MaskRows; row++)
                {
                    var left = MathBlockBits32.FromBits(xs[row]);
                    var right = MathBlockBits32.FromBits(ys[row]);
                    float[] results = [MathBlockScalar.Exponential(left), MathBlockScalar.NaturalLogarithm(right), left + right];
                    for (var column = 0; column < 3; column++)
                    {
                        var finite = MathBlockBits32.IsFinite(results[column]);
                        expected[column][row] = finite ? MathBlockBits32.ToBits(results[column]) : QuietNaN;
                        if (!finite)
                            expectedMask |= 1UL << bits[column];
                    }
                }

                foreach (var blockSize in new[] { MathBlocksCudaOptions.Default.FusedBlockSize, 100 })
                {
                    var inputs = new uint[2][];
                    inputs[xOrdinal] = xs;
                    inputs[yOrdinal] = ys;
                    var (device, validity, mask) = Launch(function, inputs, 3, blockSize);
                    long outputMismatches = 0;
                    long validityNotOne = 0;
                    for (var column = 0; column < 3; column++)
                    {
                        for (var row = 0; row < MaskRows; row++)
                        {
                            if (device[column][row] != expected[column][row])
                                outputMismatches++;
                            if (validity[column][row] != 1u)
                                validityNotOne++;
                        }
                    }

                    table.Append(CultureInfo.InvariantCulture, $"{label}\t{blockSize}\t0x{expectedMask:X}\t0x{mask:X}\t{outputMismatches}\t{validityNotOne}\n");
                    if (mask != expectedMask || outputMismatches != 0 || validityNotOne != 0)
                        failures.Add($"{label} (block {blockSize}): mask expected 0x{expectedMask:X} got 0x{mask:X}, {outputMismatches} output mismatches, {validityNotOne} validity rows not 1");
                }
            }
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

    // The row sets as the bits of x and y. The finite base keeps all three outputs finite; an invalid row spoils the output named.
    private static List<(string Label, uint[] X, uint[] Y)> RowSets()
    {
        // exp(x) is finite for 0.5 to 2.25; log(y) is finite and valid for y in 1.5 to 4.5; x + y is finite.
        uint[] BaseX() => Enumerable.Range(0, MaskRows).Select(row => MathBlockBits32.ToBits(0.5f + ((row % 8) * 0.25f))).ToArray();
        uint[] BaseY() => Enumerable.Range(0, MaskRows).Select(row => MathBlockBits32.ToBits(1.5f + ((row % 13) * 0.25f))).ToArray();
        var sets = new List<(string, uint[], uint[])>();

        var allX = BaseX();
        var allY = BaseY();
        Array.Fill(allX, QuietNaN);
        Array.Fill(allY, MathBlockBits32.ToBits(-1f));
        sets.Add(("all rows invalid", allX, allY));

        var sixteenthX = BaseX();
        var sixteenthY = BaseY();
        for (var row = 0; row < MaskRows; row += 16)
        {
            sixteenthX[row] = 0x7f80_0000u;
            sixteenthY[row] = 0u;
        }

        sets.Add(("every 16th row invalid", sixteenthX, sixteenthY));

        var laneX = BaseX();
        laneX[(32 * 1000) + 31] = QuietNaN;
        sets.Add(("lone invalid row at lane 31", laneX, BaseY()));

        var lastY = BaseY();
        lastY[MaskRows - 1] = MathBlockBits32.ToBits(-3f);
        sets.Add(("lone invalid row as the last row", BaseX(), lastY));

        sets.Add(("no invalid rows", BaseX(), BaseY()));

        // Row 100: x NaN (the exponential and the sum); row 2000: y 0 (the logarithm alone); row 70001: x and y of -3e38 (the logarithm and the sum, the exponential is 0).
        var mixedX = BaseX();
        var mixedY = BaseY();
        mixedX[100] = QuietNaN;
        mixedY[2000] = 0u;
        mixedX[70001] = MathBlockBits32.ToBits(-3e38f);
        mixedY[70001] = MathBlockBits32.ToBits(-3e38f);
        sets.Add(("invalid rows on different output nodes", mixedX, mixedY));

        var onlyLogX = BaseX();
        var onlyLogY = BaseY();
        onlyLogY[MaskRows - 1] = 0xff80_0000u;
        sets.Add(("logarithm alone, last row", onlyLogX, onlyLogY));
        return sets;
    }

    private static unsafe (uint[][] Outputs, uint[][] Validity, ulong Mask) Launch(IntPtr function, uint[][] inputs, int outputCount, int blockSize)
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
            ulong noValidity = 0;
            long rowCount = rows;
            var parameters = stackalloc IntPtr[7];
            parameters[0] = (IntPtr)(&inputTable);
            parameters[1] = (IntPtr)(&scalars);
            parameters[2] = (IntPtr)(&noValidity);
            parameters[3] = (IntPtr)(&rowCount);
            parameters[4] = (IntPtr)(&outputTable);
            parameters[5] = (IntPtr)(&validityTable);
            parameters[6] = (IntPtr)(&maskBuffer);
            var options = MathBlocksCudaOptions.Default;
            var blocks = (uint)Math.Min((long)options.FusedMaximumBlocks, (rows + blockSize - 1L) / blockSize);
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
