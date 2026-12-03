using System.Globalization;
using System.Runtime.InteropServices;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Supprocom.MathBlocks.Tests.Proof;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Times the kernel alone of the device exponential and natural logarithm on the route of a consumer's own kernel (MathBlockFusedExpression.CudaSource over raw float buffers). CUDA events are recorded on the launch stream
/// immediately before and after the kernel launch, with no copy in between. They need a CUDA device and are excluded from the device-free runs.
/// </summary>
public sealed class MathBlockDeviceKernelTimingTests(ITestOutputHelper output)
{
    private const int Rows = 1 << 24;
    private const int Warmups = 3;
    private const int Launches = 21;
    private const string RealFrames = "/home/claude/data/patternresearcher/cushion60-frames-2021-2024/close-mark-low.csv";

    // Representative, not PatternResearcher's exact list: 1..12, then 16, 24, 32, 48, 64, 96, 128, 192, 288, 384, 480, 576 and 690, where the values between 16 and 690 were not given.
    private static readonly int[] Lags = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 16, 24, 32, 48, 64, 96, 128, 192, 288, 384, 480, 576, 690];

    /// <summary>
    /// Times the kernel of vector.exponential and of vector.natural-logarithm over 2^24 rows per input class (the four classes of the CPU timing test, the four classes that reach the branches of the new code, an invalid-mixed class with a NaN
    /// or infinity in every 16th row, so two per warp, and, when the real frame file exists, real-logratio, real-exp-logratio and real-price-level): 3 warm-up launches, then 21 timed launches, median and minimum, with the inputs uploaded once per class.
    /// The output of the last launch is compared bit for bit with the CPU routine over the whole buffer, both as it is (parity_raw_mismatches) and with every non-finite CPU result taken as the quiet NaN 0x7fc00000
    /// (parity_canonical_mismatches); the Fact fails when a class matches neither way. The table (function, class, rows, median_us, min_us, ns_per_row, gbytes_per_s of 12 bytes per row: the input read, the output write and the validity write, and the
    /// two mismatch counts) goes to device-kernel-timing.tsv beside the test assembly. The real file is read only, never written, and its values are not copied anywhere.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void CUDATimesTheExponentialAndLogarithmKernelsWithEvents()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        VectorBlockDriver.Initialize();
        var real = RealColumns();
        if (real is null)
            output.WriteLine("The real frame file " + RealFrames + " does not exist; the real classes are skipped.");
        var table = new StringBuilder("function\tclass\trows\tmedian_us\tmin_us\tns_per_row\tgbytes_per_s\tparity_raw_mismatches\tparity_canonical_mismatches\n");
        var failures = new List<string>();
        foreach (var (identifier, name, cpu) in new (string, string, Func<float, float>)[]
        {
            ("vector.exponential", "exponential", MathBlockScalar.Exponential),
            ("vector.natural-logarithm", "natural logarithm", MathBlockScalar.NaturalLogarithm),
        })
        {
            var vector = MathBlockValue.Vector([0f]).Type;
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var expression = MathBlockFusedExpression.Create(builder.Output("y", builder.Apply(identifier, 1, builder.Input("x", vector))).Build());
            VectorBlockDriver.Require(VectorBlockDriver.cuModuleLoadData(out var module, MathBlockCudaDeviceModule.CompilePtx(expression.CudaSource)), "cuModuleLoadData");
            VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out var started, 0), "cuEventCreate");
            VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out var finished, 0), "cuEventCreate");
            try
            {
                VectorBlockDriver.Require(VectorBlockDriver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction");
                foreach (var (label, make) in Classes(string.Equals(name, "exponential", StringComparison.Ordinal), real))
                {
                    var inputs = make();
                    var (median, minimum, deviceBits) = TimeKernel(function, started, finished, inputs);
                    var (raw, canonical) = Parity(inputs, deviceBits, cpu);
                    var rows = inputs.Length;
                    table.Append(CultureInfo.InvariantCulture, $"{name}\t{label}\t{rows}\t{median * 1e3:F2}\t{minimum * 1e3:F2}\t{median * 1e6 / rows:F4}\t{12.0 * rows / (median * 1e6):F2}\t{raw}\t{canonical}\n");
                    if (raw != 0 && canonical != 0)
                        failures.Add($"{name} / {label}: {raw} raw and {canonical} canonical mismatches");
                }
            }
            finally
            {
                _ = VectorBlockDriver.cuEventDestroy(started);
                _ = VectorBlockDriver.cuEventDestroy(finished);
                _ = VectorBlockDriver.cuModuleUnload(module);
            }
        }

        File.WriteAllText(Path.Combine(AppContext.BaseDirectory, "device-kernel-timing.tsv"), table.ToString());
        output.WriteLine(table.ToString());
        Assert.True(failures.Count == 0, string.Join(" | ", failures));
    }

    private static List<(string Label, Func<uint[]> Make)> Classes(bool exponential, (float[] Ratios, float[] Prices)? real)
    {
        var classes = new List<(string, Func<uint[]>)>
        {
            (exponential ? "typical [-105, 89]" : "typical (0, 1e4]", () => Fill(1, random => exponential ? Bits((random.NextDouble() * 194.0) - 105.0) : Bits(random.NextDouble() * 10_000.0))),
            (exponential ? "all bit patterns" : "all positive bit patterns", () => Fill(2, random => (uint)random.NextInt64(0, 1L << 32) & (exponential ? uint.MaxValue : 0x7fff_ffffu))),
            (exponential ? "results subnormal [-103.97, -87.34]" : "subnormal arguments", () => Fill(3, random => exponential ? Bits(-103.97 + (random.NextDouble() * 16.63)) : (uint)random.Next(1, 0x0080_0000))),
            (exponential ? "results near overflow [88, 88.72]" : "near 1 (1 +- 0.05)", () => Fill(4, random => exponential ? Bits(88.0 + (random.NextDouble() * 0.72)) : Bits(1.0 + ((random.NextDouble() - 0.5) * 0.1)))),
            ("invalid mixed (every 16th row NaN or infinity)", () => InvalidMixed(exponential)),
        };
        if (real is { } columns)
        {
            classes.Add(exponential
                ? ("real-exp-logratio", () => Tile(columns.Ratios.Select(MathBlockScalar.NaturalLogarithm).ToArray()))
                : ("real-logratio", () => Tile(columns.Ratios)));
            classes.Add(("real-price-level", () => Tile(columns.Prices)));
        }

        return classes;
    }

    // The real columns, all Single: the ratios ClosePrice[t] / ClosePrice[t - L] and MarkBtcLow[t] / MarkBtcLow[t - L] for each lag (divided in float on the CPU), and the raw prices of both columns; null when the file does not exist.
    internal static (float[] Ratios, float[] Prices)? RealColumns()
    {
        if (!File.Exists(RealFrames))
            return null;
        var close = new List<float>();
        var mark = new List<float>();
        foreach (var line in File.ReadLines(RealFrames).Skip(1))
        {
            var fields = line.Split(',');
            if (fields.Length < 3)
                continue;
            close.Add(float.Parse(fields[1], CultureInfo.InvariantCulture));
            mark.Add(float.Parse(fields[2], CultureInfo.InvariantCulture));
        }

        var ratios = new List<float>();
        foreach (var series in new[] { close, mark })
            foreach (var lag in Lags)
                for (var row = lag; row < series.Count; row++)
                    ratios.Add(series[row] / series[row - lag]);
        return ([.. ratios], [.. close, .. mark]);
    }

    // The values repeated to 2^24 rows, as bits.
    internal static uint[] Tile(float[] values)
    {
        var inputs = new uint[Rows];
        for (var index = 0; index < inputs.Length; index++)
            inputs[index] = MathBlockBits32.ToBits(values[index % values.Length]);
        return inputs;
    }

    internal static uint Bits(double value) => MathBlockBits32.ToBits((float)value);

    internal static uint[] Fill(int seed, Func<Random, uint> draw)
    {
        var random = new Random(20_261_200 + seed);
        var inputs = new uint[Rows];
        for (var index = 0; index < inputs.Length; index++)
            inputs[index] = draw(random);
        return inputs;
    }

    private static uint[] InvalidMixed(bool exponential)
    {
        var inputs = Fill(5, random => exponential ? Bits((random.NextDouble() * 194.0) - 105.0) : Bits(random.NextDouble() * 10_000.0));
        uint[] invalid = [0x7fc1_2345u, 0x7f80_0000u, 0xff80_0000u];
        for (var index = 0; index < inputs.Length; index += 16)
            inputs[index] = invalid[(index / 16) % invalid.Length];
        return inputs;
    }

    // The rows where the device output differs from the CPU routine: as it is, and with a non-finite CPU result taken as the quiet NaN 0x7fc00000.
    private static (long Raw, long Canonical) Parity(uint[] inputs, uint[] device, Func<float, float> cpu)
    {
        long raw = 0;
        long canonical = 0;
        for (var row = 0; row < inputs.Length; row++)
        {
            var expected = cpu(MathBlockBits32.FromBits(inputs[row]));
            var bits = MathBlockBits32.ToBits(expected);
            if (bits != device[row])
                raw++;
            if ((MathBlockBits32.IsFinite(expected) ? bits : MathBlockBits32.CanonicalNaNBits) != device[row])
                canonical++;
        }

        return (raw, canonical);
    }

    private static ulong AllocateDevice(List<ulong> allocations, int bytes)
    {
        VectorBlockDriver.Require(VectorBlockDriver.cuMemAlloc(out var pointer, new UIntPtr((uint)Math.Max(bytes, 8))), "cuMemAlloc");
        allocations.Add(pointer);
        return pointer;
    }

    private static unsafe ulong UploadDevice<T>(List<ulong> allocations, T[] values)
        where T : unmanaged
    {
        var bytes = values.Length * sizeof(T);
        var pointer = AllocateDevice(allocations, bytes);
        fixed (T* source = values)
            VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyHtoD(pointer, (IntPtr)source, new UIntPtr((uint)bytes)), "cuMemcpyHtoD");
        return pointer;
    }

    // The median and minimum, in milliseconds, of the event-timed launches of the consumer kernel over one input buffer, and the output of the last launch.
    internal static unsafe (double Median, double Minimum, uint[] Output) TimeKernel(IntPtr function, IntPtr started, IntPtr finished, uint[] inputs)
    {
        var rows = inputs.Length;
        var allocations = new List<ulong>();
        try
        {
            var inputTable = UploadDevice(allocations, new[] { UploadDevice(allocations, inputs) });
            var scalars = UploadDevice(allocations, new float[1]);
            var outputBuffer = AllocateDevice(allocations, rows * sizeof(uint));
            var outputTable = UploadDevice(allocations, new[] { outputBuffer });
            var validityTable = UploadDevice(allocations, new[] { AllocateDevice(allocations, rows * sizeof(uint)) });
            var maskBuffer = UploadDevice(allocations, new ulong[1]);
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
            var blocks = (uint)Math.Min((long)options.FusedMaximumBlocks, (rows + options.FusedBlockSize - 1L) / options.FusedBlockSize);
            var times = new double[Launches];
            for (var launch = -Warmups; launch < Launches; launch++)
            {
                VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(started, IntPtr.Zero), "cuEventRecord");
                VectorBlockDriver.Require(
                    VectorBlockDriver.cuLaunchKernel(function, blocks, 1, 1, (uint)options.FusedBlockSize, 1, 1, 0, IntPtr.Zero, (IntPtr)parameters, IntPtr.Zero),
                    "cuLaunchKernel");
                VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(finished, IntPtr.Zero), "cuEventRecord");
                VectorBlockDriver.Require(VectorBlockDriver.cuEventSynchronize(finished), "cuEventSynchronize");
                VectorBlockDriver.Require(VectorBlockDriver.cuEventElapsedTime(out var milliseconds, started, finished), "cuEventElapsedTime");
                if (launch >= 0)
                    times[launch] = milliseconds;
            }

            var result = new uint[rows];
            fixed (uint* destination = result)
                VectorBlockDriver.Require(VectorBlockDriver.cuMemcpyDtoH((IntPtr)destination, outputBuffer, new UIntPtr((uint)(rows * sizeof(uint)))), "cuMemcpyDtoH");
            Array.Sort(times);
            return (times[Launches / 2], times[0], result);
        }
        finally
        {
            foreach (ref var pointer in CollectionsMarshal.AsSpan(allocations))
                _ = VectorBlockDriver.cuMemFree(pointer);
        }
    }
}
