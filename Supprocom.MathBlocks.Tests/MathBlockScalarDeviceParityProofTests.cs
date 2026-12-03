using System.Diagnostics;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Proves the Single exponential and natural logarithm of the CUDA device bit-for-bit against the CPU routines (MathBlockScalar.Exponential and NaturalLogarithm), and times them per input class.
/// The rows go through the elementwise forms (elementwise.scalar.exponential@1 and elementwise.scalar.natural-logarithm@1) in chunks of 2^24 rows. A row whose CPU result is not finite is invalid in the form and holds the fill; the bits
/// of that case are read from the CoreCLR worker on a few probe rows, so the comparison needs no assumption about them. An input that is not finite cannot enter a vector and is replaced by 0 (counted and reported).
/// They need a CUDA device and are excluded from the device-free runs.
/// </summary>
public sealed class MathBlockScalarDeviceParityProofTests(ITestOutputHelper output)
{
    private const int ChunkRows = 1 << 24;
    private const int ChunksPerFunction = 256;
    private const int TimedRows = 1_000_000;
    private const int TimedLaunches = 15;
    private const float Fill = -1f;
    private const string ExponentialIdentity = "elementwise.scalar.exponential@1";
    private const string LogarithmIdentity = "elementwise.scalar.natural-logarithm@1";

    /// <summary>
    /// Compares the device with the CPU over all 2^32 bit patterns of the exponential and of the natural logarithm (every finite input, the exponential over its whole domain, subnormals and both signs included), in 2 x 256 chunks
    /// of 2^24 rows; MB_EXHAUSTIVE_SLICE (k/n) selects a contiguous share of the 512 chunks and reports the first mismatch with the input, CPU and device bits.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAExponentialAndLogarithmMatchTheCpuOverEveryBitPattern()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var slice = ExhaustiveSlice.FromEnvironment();
        var (firstChunk, endChunk) = slice.Chunks(2 * ChunksPerFunction);
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{slice}: chunks {firstChunk}..{endChunk - 1} of {2 * ChunksPerFunction} (0..255 exponential, 256..511 natural logarithm), {ChunkRows} rows each"));
        var failures = new List<string>();
        foreach (var (identity, name, cpu, offset) in new (string, string, Func<float, float>, int)[]
        {
            (ExponentialIdentity, "exponential", MathBlockScalar.Exponential, 0),
            (LogarithmIdentity, "natural logarithm", MathBlockScalar.NaturalLogarithm, ChunksPerFunction),
        })
        {
            var first = Math.Max(firstChunk, offset) - offset;
            var end = Math.Min(endChunk, offset + ChunksPerFunction) - offset;
            if (first >= end)
                continue;
            var calibration = Calibrate(identity);
            var inputs = new float[ChunkRows];
            using var compiled = Compile(identity, inputs);
            long rows = 0;
            long mismatches = 0;
            long skipped = 0;
            string firstMismatch = string.Empty;
            var watch = Stopwatch.StartNew();
            for (var chunk = first; chunk < end; chunk++)
            {
                var baseBits = (uint)chunk << 24;
                var chunkSkipped = 0L;
                Parallel.For(0, 64, part =>
                {
                    var local = 0L;
                    var from = part * (ChunkRows / 64);
                    for (var index = from; index < from + (ChunkRows / 64); index++)
                    {
                        var value = MathBlockBits32.FromBits(baseBits + (uint)index);
                        if (!MathBlockBits32.IsFinite(value))
                        {
                            value = 0f;
                            local++;
                        }

                        inputs[index] = value;
                    }

                    Interlocked.Add(ref chunkSkipped, local);
                });
                skipped += chunkSkipped;
                var (count, _, description) = RunAndCompare(compiled, inputs, cpu, calibration);
                rows += ChunkRows;
                if (count != 0)
                {
                    if (mismatches == 0)
                        firstMismatch = description;
                    mismatches += count;
                }
            }

            output.WriteLine(string.Create(
                CultureInfo.InvariantCulture,
                $"{name}: chunks {first}..{end - 1}, {rows} rows, {skipped} non-finite inputs replaced by 0, {mismatches} mismatches, {watch.Elapsed.TotalSeconds:F0} s"));
            if (mismatches != 0)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{name}: {mismatches} mismatches; first {firstMismatch}"));
        }

        Assert.True(failures.Count == 0, string.Join(" | ", failures));
    }

    /// <summary>
    /// Compares the device with the CPU over the input classes of the CPU timing test (TimesTheBitLevelReductionsAgainstTheFrozenImplementation: exponential on [-105, 89] and on all bit patterns, natural logarithm on (0, 1e4] and on all positive
    /// bit patterns, the same seed and draw order, 1,000,000 rows each) plus four classes that reach the branches of the new code (results that are subnormal, results near overflow, subnormal arguments of the logarithm, arguments near 1), and times the
    /// launch of each: the median and minimum of 15 launches, after two warm-up launches, of the resident graph and its synchronization (no transfer), as ns per row. The table goes to device-scalar-timing.tsv beside the test assembly.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDATimesExponentialAndLogarithmPerClassAndMatchesTheCpu()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var random = new Random(20_261_202);
        var typicalExponent = new float[TimedRows];
        var anyBits = new float[TimedRows];
        var positiveTypical = new float[TimedRows];
        var positiveBits = new float[TimedRows];
        for (var index = 0; index < TimedRows; index++)
        {
            typicalExponent[index] = (float)((random.NextDouble() * 194.0) - 105.0);
            anyBits[index] = MathBlockBits32.FromBits((uint)random.NextInt64(0, 1L << 32));
            positiveTypical[index] = (float)(random.NextDouble() * 10_000.0);
            positiveBits[index] = MathBlockBits32.FromBits((uint)random.NextInt64(0, 1L << 32) & MathBlockBits32.MagnitudeMask);
            _ = random.NextDouble();
        }

        var extra = new Random(20_261_205);
        var subnormalResults = new float[TimedRows];
        var nearOverflow = new float[TimedRows];
        var subnormalArguments = new float[TimedRows];
        var nearOne = new float[TimedRows];
        for (var index = 0; index < TimedRows; index++)
        {
            subnormalResults[index] = (float)(-103.97 + (extra.NextDouble() * (103.97 - 87.34)));
            nearOverflow[index] = (float)(88.0 + (extra.NextDouble() * 0.72));
            subnormalArguments[index] = MathBlockBits32.FromBits((uint)extra.Next(1, 0x0080_0000));
            nearOne[index] = (float)(1.0 + ((extra.NextDouble() - 0.5) * 0.1));
        }

        var table = new StringBuilder("function\tclass\trows\tlaunches\tmedian_ns_per_row\tmin_ns_per_row\tmedian_ms\tnon_finite_inputs_replaced\tmismatches\n");
        var failures = new List<string>();
        (string, string, float[])[] classes =
        [
            ("exponential", "typical [-105, 89]", typicalExponent),
            ("exponential", "all bit patterns", anyBits),
            ("exponential", "results subnormal [-103.97, -87.34]", subnormalResults),
            ("exponential", "results near overflow [88, 88.72]", nearOverflow),
            ("natural logarithm", "typical (0, 1e4]", positiveTypical),
            ("natural logarithm", "all positive bit patterns", positiveBits),
            ("natural logarithm", "subnormal arguments", subnormalArguments),
            ("natural logarithm", "near 1 (1 +- 0.05)", nearOne),
        ];
        var calibrations = new Dictionary<string, uint[]>(StringComparer.Ordinal)
        {
            [ExponentialIdentity] = Calibrate(ExponentialIdentity),
            [LogarithmIdentity] = Calibrate(LogarithmIdentity),
        };
        foreach (var (name, label, source) in classes)
        {
            var exponential = string.Equals(name, "exponential", StringComparison.Ordinal);
            var identity = exponential ? ExponentialIdentity : LogarithmIdentity;
            Func<float, float> cpu = exponential ? MathBlockScalar.Exponential : MathBlockScalar.NaturalLogarithm;
            var inputs = new float[TimedRows];
            var replaced = 0;
            for (var index = 0; index < TimedRows; index++)
            {
                var value = source[index];
                if (!MathBlockBits32.IsFinite(value))
                {
                    value = 0f;
                    replaced++;
                }

                inputs[index] = value;
            }

            using var compiled = Compile(identity, inputs);
            var (count, _, description) = RunAndCompare(compiled, inputs, cpu, calibrations[identity]);
            if (count != 0)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{name} / {label}: {count} mismatches; first {description}"));
            for (var warm = 0; warm < 2; warm++)
                Launch(compiled);
            var milliseconds = new double[TimedLaunches];
            for (var launch = 0; launch < TimedLaunches; launch++)
                milliseconds[launch] = Launch(compiled);
            Array.Sort(milliseconds);
            var median = milliseconds[TimedLaunches / 2];
            var best = milliseconds[0];
            table.Append(string.Create(
                CultureInfo.InvariantCulture,
                $"{name}\t{label}\t{TimedRows}\t{TimedLaunches}\t{median * 1e6 / TimedRows:F4}\t{best * 1e6 / TimedRows:F4}\t{median:F4}\t{replaced}\t{count}\n"));
        }

        var path = Path.Combine(AppContext.BaseDirectory, "device-scalar-timing.tsv");
        File.WriteAllText(path, table.ToString());
        output.WriteLine(path);
        output.WriteLine(table.ToString());
        Assert.True(failures.Count == 0, string.Join(" | ", failures));
    }

    private static MathBlocksCUDAProgram Compile(string identity, float[] inputs)
    {
        var (program, named) = MathBlockCudaDomainDeviceTests.Build(identity, [MathBlockValue.VectorOwned(inputs, default), MathBlockValue.Scalar(Fill)]);
        return new MathBlocksCUDAWorker().CompileWithOptions(program, MathBlocksCudaOptions.Default, named);
    }

    private static double Launch(MathBlocksCUDAProgram compiled)
    {
        var started = Stopwatch.GetTimestamp();
        compiled.ExecuteResident();
        compiled.Synchronize();
        return Stopwatch.GetElapsedTime(started).TotalMilliseconds;
    }

    /// <summary>Uploads the inputs, runs the device and compares every row with the CPU routine; returns the count of differing rows and a description of the first.</summary>
    private static (long Count, int FirstIndex, string Description) RunAndCompare(MathBlocksCUDAProgram compiled, float[] inputs, Func<float, float> cpu, uint[] calibration)
    {
        var named = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["input0"] = MathBlockValue.VectorOwned(inputs, default),
            ["input1"] = MathBlockValue.Scalar(Fill),
        };
        compiled.UploadInputs(named);
        compiled.ExecuteResident();
        var result = compiled.ReadOutputs()["result"];
        if (!result.IsValid)
            return (inputs.Length, 0, "the device result is invalid");
        var device = result.AsVector();
        const int Parts = 64;
        var counts = new long[Parts];
        var firsts = new int[Parts];
        var cpuBits = new uint[Parts];
        var deviceBits = new uint[Parts];
        Array.Fill(firsts, -1);
        var span = inputs.Length / Parts;
        Parallel.For(0, Parts, part =>
        {
            for (var index = part * span; index < (part + 1) * span; index++)
            {
                var raw = cpu(inputs[index]);
                var expected = MathBlockBits32.IsFinite(raw)
                    ? MathBlockBits32.ToBits(raw)
                    : calibration[MathBlockBits32.IsNaN(raw) ? 0 : (MathBlockBits32.IsNegative(raw) ? 2 : 1)];
                var actual = MathBlockBits32.ToBits(device[index]);
                if (expected == actual)
                    continue;
                if (counts[part]++ == 0)
                {
                    firsts[part] = index;
                    cpuBits[part] = expected;
                    deviceBits[part] = actual;
                }
            }
        });
        var total = counts.Sum();
        if (total == 0)
            return (0, -1, string.Empty);
        var lowest = Array.FindIndex(firsts, index => index >= 0);
        return (total, firsts[lowest], string.Create(
            CultureInfo.InvariantCulture,
            $"row {firsts[lowest]}: input bits 0x{MathBlockBits32.ToBits(inputs[firsts[lowest]]):X8}, CPU bits 0x{cpuBits[lowest]:X8}, device bits 0x{deviceBits[lowest]:X8}"));
    }

    /// <summary>
    /// Reads from the CoreCLR worker the bits the form gives a row whose function value is not finite: index 0 NaN, 1 positive infinity, 2 negative infinity (0xFFFFFFFF where no probe row gives that value). Each class of probe
    /// rows must agree among themselves.
    /// </summary>
    private static uint[] Calibrate(string identity)
    {
        var exponential = identity.Contains("exponential", StringComparison.Ordinal);
        var probes = exponential
            ? new float[][] { [], [100f, 1000f, 3e38f], [] }
            : new float[][] { [-1f, -3e38f, -float.Epsilon], [], [0f, -0f] };
        var bits = new uint[3];
        for (var kind = 0; kind < 3; kind++)
        {
            bits[kind] = uint.MaxValue;
            if (probes[kind].Length == 0)
                continue;
            var (program, named) = MathBlockCudaDomainDeviceTests.Build(identity, [MathBlockValue.Vector(probes[kind]), MathBlockValue.Scalar(Fill)]);
            var result = MathBlocksCoreCLRWorker.Shared.Execute(program, named)["result"];
            Assert.True(result.IsValid, $"{identity}: the CoreCLR probe {kind} is invalid.");
            var vector = result.AsVector();
            bits[kind] = MathBlockBits32.ToBits(vector[0]);
            for (var index = 1; index < vector.Count; index++)
                Assert.Equal(bits[kind], MathBlockBits32.ToBits(vector[index]));
        }

        return bits;
    }
}
