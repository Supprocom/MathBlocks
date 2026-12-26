using System.Diagnostics;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Proves the Single exponential and natural logarithm of the CUDA device bit-for-bit against the CPU routines (MathBlockScalar.Exponential and NaturalLogarithm), and times them per input class.
/// The rows go through the elementwise forms (elementwise.scalar.exponential@1 and elementwise.scalar.natural-logarithm@1) in chunks of 2^24 rows. A row whose CPU result is not finite is invalid in the form and holds the fill; the bits
/// of that case are read from the CoreCLR worker on a few probe rows, so the comparison needs no assumption about them. An input that is not finite cannot enter a vector and is replaced by 0 (counted and reported).
/// They need a CUDA device and are excluded from the device-free runs.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockScalarDeviceParityProofTests(ITestOutputHelper output)
{
    private const int ChunkRows = 1 << 24;
    private const int ChunksPerFunction = 256;
    private const int TimedRows = 1_000_000;
    private const int NanRows = 1 << 24;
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
        foreach (var (identity, name, isExponential, offset) in new (string, string, bool, int)[]
        {
            (ExponentialIdentity, "exponential", true, 0),
            (LogarithmIdentity, "natural logarithm", false, ChunksPerFunction),
        })
        {
            var first = Math.Max(firstChunk, offset) - offset;
            var end = Math.Min(endChunk, offset + ChunksPerFunction) - offset;
            if (first >= end)
                continue;
            var calibration = Calibrate(identity);
            var buffers = new float[][] { new float[ChunkRows], new float[ChunkRows] };
            using var compiled = Compile(identity, buffers[0]);
            long rows = 0;
            long mismatches = 0;
            long skipped = 0;
            string firstMismatch = string.Empty;
            var hasPrevious = false;
            MathBlockValue prevResult = default;
            var watch = Stopwatch.StartNew();
            for (var chunk = first; chunk < end; chunk++)
            {
                var currInputs = buffers[chunk & 1];
                skipped += FillChunkInputs(currInputs, chunk);
                MathBlockValue currResult = default;
                if (hasPrevious)
                {
                    (long Count, int FirstIndex, string Description) prevComparison = default;
                    var prevInputs = buffers[(chunk - 1) & 1];
                    var capturedPrevResult = prevResult;
                    Parallel.Invoke(
                        () => currResult = RunDevice(compiled, currInputs),
                        () => prevComparison = Compare(prevInputs, capturedPrevResult, isExponential, calibration));
                    RecordComparison(prevComparison, ref mismatches, ref firstMismatch);
                }
                else
                {
                    currResult = RunDevice(compiled, currInputs);
                }

                rows += ChunkRows;
                prevResult = currResult;
                hasPrevious = true;
            }

            if (hasPrevious)
                RecordComparison(Compare(buffers[(end - 1) & 1], prevResult, isExponential, calibration), ref mismatches, ref firstMismatch);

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
            var (count, _, description) = RunAndCompare(compiled, inputs, exponential, calibrations[identity]);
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

    /// <summary>
    /// Compares the fused consumer kernel (MathBlockFusedExpression.CudaSource, the route on which a consumer's own float buffer reaches mathblocks_exponential and mathblocks_natural_logarithm without the finite check of the
    /// elementwise rows) with the CPU on every NaN payload of both signs (2^23 mantissas x 2 signs, which includes +Infinity and -Infinity as mantissa 0): one launch of 2^24 raw rows per function, the output buffer read back bit for bit.
    /// The CPU side is the routine the fused CoreCLR evaluation applies to each row (MathBlockScalar.Exponential and NaturalLogarithm). The first mismatch gives the input bits, the CPU bits and the device bits; the counts split
    /// the mismatches into rows where both results are not finite (payload or sign only) and rows where finiteness differs.
    /// </summary>
    internal static IEnumerable<MathBlockFusedExpression> SharedExpressions()
    {
        foreach (var identifier in new[] { "vector.exponential", "vector.natural-logarithm" })
        {
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var input = builder.Input("x", MathBlockValue.Vector([0f]).Type);
            yield return MathBlockFusedExpression.Create(builder.Output("y", builder.Apply(identifier, 1, input)).Build());
        }

        foreach (var item in FusedNanCases())
            yield return item.Expression;
    }

    /// <summary>Verifies raw NaN and infinity inputs of fused exponential and natural logarithm match CoreCLR bit for bit.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDARawNaNAndInfinityInputsOfTheFusedExponentialAndLogarithmMatchTheCpuBitForBit()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        Driver.Initialize();
        var failures = new List<string>();
        foreach (var (identifier, name, cpu) in new (string, string, Func<float, float>)[]
        {
            ("vector.exponential", "exponential", MathBlockScalar.Exponential),
            ("vector.natural-logarithm", "natural logarithm", MathBlockScalar.NaturalLogarithm),
        })
        {
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var input = builder.Input("x", MathBlockValue.Vector([0f]).Type);
            var expression = MathBlockFusedExpression.Create(builder.Output("y", builder.Apply(identifier, 1, input)).Build());
            var module = MathBlockCudaSharedTestModule.GetModuleForFunction(expression.CudaKernelName);
            var inputBits = new uint[NanRows];
            for (var row = 0; row < NanRows; row++)
                inputBits[row] = ((uint)row >> 23 << 31) | MathBlockBits32.ExponentMask | ((uint)row & MathBlockBits32.MantissaMask);
            var (deviceBits, mask) = LaunchRawFused(module, expression.CudaKernelName, inputBits);
            long mismatches = 0;
            long bothNonFinite = 0;
            var first = string.Empty;
            for (var row = 0; row < NanRows; row++)
            {
                var raw = cpu(MathBlockBits32.FromBits(inputBits[row]));
                var expected = MathBlockBits32.IsFinite(raw) ? MathBlockBits32.ToBits(raw) : MathBlockBits32.CanonicalNaNBits;
                if (expected == deviceBits[row])
                    continue;
                if (mismatches++ == 0)
                    first = $"input bits 0x{inputBits[row]:X8}, CPU bits 0x{expected:X8}, device bits 0x{deviceBits[row]:X8}";
                if (!MathBlockBits32.IsFinite(MathBlockBits32.FromBits(expected)) && !MathBlockBits32.IsFinite(MathBlockBits32.FromBits(deviceBits[row])))
                    bothNonFinite++;
            }

            output.WriteLine(string.Create(
                CultureInfo.InvariantCulture,
                $"{name}: {NanRows} raw NaN and infinity rows, {mismatches} mismatches ({bothNonFinite} with both results not finite), invalid mask 0x{mask:X}; first {first}"));
            if (mismatches != 0)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{name}: {mismatches} mismatches ({bothNonFinite} both not finite); first {first}"));
        }

        Assert.True(failures.Count == 0, string.Join(" | ", failures));
    }

    private static unsafe (uint[] Output, ulong Mask) LaunchRawFused(IntPtr module, string kernel, uint[] inputBits)
    {
        var rows = inputBits.Length;
        var bytes = new UIntPtr((uint)(rows * sizeof(uint)));
        var allocations = new List<ulong>();
        ulong Allocate(UIntPtr size)
        {
            Driver.Require(Driver.cuMemAlloc(out var pointer, size), "cuMemAlloc");
            allocations.Add(pointer);
            return pointer;
        }

        ulong UploadTable(ulong value)
        {
            var pointer = Allocate(new UIntPtr(8));
            Driver.Require(Driver.cuMemcpyHtoD(pointer, (IntPtr)(&value), new UIntPtr(8)), "cuMemcpyHtoD");
            return pointer;
        }

        try
        {
            var inputBuffer = Allocate(bytes);
            fixed (uint* source = inputBits)
                Driver.Require(Driver.cuMemcpyHtoD(inputBuffer, (IntPtr)source, bytes), "cuMemcpyHtoD");
            var outputBuffer = Allocate(bytes);
            var validityBuffer = Allocate(bytes);
            var inputTable = UploadTable(inputBuffer);
            var outputTable = UploadTable(outputBuffer);
            var validityOutputTable = UploadTable(validityBuffer);
            var scalars = Allocate(new UIntPtr(8));
            var maskBuffer = Allocate(new UIntPtr(8));
            ulong zero = 0;
            Driver.Require(Driver.cuMemcpyHtoD(maskBuffer, (IntPtr)(&zero), new UIntPtr(8)), "cuMemcpyHtoD");
            ulong noValidity = 0;
            long rowCount = rows;
            var parameters = stackalloc IntPtr[7];
            parameters[0] = (IntPtr)(&inputTable);
            parameters[1] = (IntPtr)(&scalars);
            parameters[2] = (IntPtr)(&noValidity);
            parameters[3] = (IntPtr)(&rowCount);
            parameters[4] = (IntPtr)(&outputTable);
            parameters[5] = (IntPtr)(&validityOutputTable);
            parameters[6] = (IntPtr)(&maskBuffer);
            Driver.Require(Driver.cuModuleGetFunction(out var function, module, kernel), "cuModuleGetFunction " + kernel);
            var options = MathBlocksCudaOptions.Default;
            var blocks = (uint)Math.Min((long)options.FusedMaximumBlocks, ((long)rows + options.FusedBlockSize - 1) / options.FusedBlockSize);
            Driver.Require(
                Driver.cuLaunchKernel(function, blocks, 1, 1, (uint)options.FusedBlockSize, 1, 1, 0, IntPtr.Zero, (IntPtr)parameters, IntPtr.Zero),
                "cuLaunchKernel " + kernel);
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
            var result = new uint[rows];
            fixed (uint* destination = result)
                Driver.Require(Driver.cuMemcpyDtoH((IntPtr)destination, outputBuffer, bytes), "cuMemcpyDtoH");
            ulong mask = 0;
            Driver.Require(Driver.cuMemcpyDtoH((IntPtr)(&mask), maskBuffer, new UIntPtr(8)), "cuMemcpyDtoH");
            return (result, mask);
        }
        finally
        {
            foreach (ref var pointer in System.Runtime.InteropServices.CollectionsMarshal.AsSpan(allocations))
                _ = Driver.cuMemFree(pointer);
        }
    }

    /// <summary>
    /// Compares the fused consumer kernel with the CPU, bit for bit, on the operations whose NaN comes from propagation or from a bit copy (add, add-scalar, subtract, multiply, divide, scale, square, exponential, power, absolute, select,
    /// complex create with real, imaginary and magnitude), with natural logarithm, square root and positive part as the canonical-NaN control. The inputs are raw float bits that a consumer's own buffer can hold. Unary operations take all 2^23
    /// NaN payloads of both signs (mantissa 0 is +-Infinity); binary operations take a strided payload set (mantissas k * 256 and k * 256 + 0x55, so the quiet bit is set and clear, both signs) against finite, +-0, +-Infinity and NaN operands in both
    /// orders, plus every pair of those operands; the scalar operations take the same payload set and operands as the vector and a list of finite, infinite and NaN scalars. The CPU side is the function the fused CoreCLR switch applies to each
    /// row. The per-operation table (mismatches, NaN-versus-NaN mismatches, other mismatches, the invalid mask and the first mismatch) is printed and written to device-nan-propagation.tsv beside the test assembly before the Fact fails on any mismatch.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAFusedNaNPropagationAndBitCopyOperationsMatchTheCpuBitForBit()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        Driver.Initialize();
        var cases = FusedNanCases();

        var rows = FusedNanRows();
        var table = new StringBuilder("operation\trows\tvalid_row_mismatches\tinvalid_row_mismatches\texpected_invalid_mask\tinvalid_mask\tvalidity_rows_not_one\tfirst_mismatch\n");
        var failures = new List<string>();
        foreach (var (name, expression, kind, cpu) in cases)
            RunNanCase(MathBlockCudaSharedTestModule.GetModuleForFunction(expression.CudaKernelName), name, expression, kind, cpu, rows, table, failures);

        File.WriteAllText(Path.Combine(AppContext.BaseDirectory, "device-nan-propagation.tsv"), table.ToString());
        output.WriteLine(table.ToString());
        Assert.True(failures.Count == 0, string.Join(" | ", failures));
    }

    private static (uint[] PairA, uint[] PairB, uint[] BaseRows, uint[] AllRaw, uint[] ScalarBits) FusedNanRows()
    {
        var payloads = new List<uint>();
        for (var k = 0; k < 32_768; k++)
            foreach (var mantissa in new[] { (uint)k * 256u, ((uint)k * 256u) + 0x55u })
                foreach (var sign in new[] { 0u, MathBlockBits32.SignMask })
                    payloads.Add(sign | MathBlockBits32.ExponentMask | mantissa);
        uint[] operands =
        [
            MathBlockBits32.ToBits(1.5f), MathBlockBits32.ToBits(-2.5f), MathBlockBits32.ToBits(3f), MathBlockBits32.ToBits(0.1f), 0u, MathBlockBits32.SignMask,
            0x7f80_0000u, 0xff80_0000u, 0x7fc0_0000u, 0xffc0_0000u, 0x7f80_0001u, 0xffff_ffffu, 0x7fc1_2345u, 0xff81_2345u,
        ];
        var pairA = new List<uint>();
        var pairB = new List<uint>();
        foreach (ref var payload in System.Runtime.InteropServices.CollectionsMarshal.AsSpan(payloads))
        {
            foreach (var operand in operands)
            {
                pairA.Add(payload);
                pairB.Add(operand);
                pairA.Add(operand);
                pairB.Add(payload);
            }
        }

        foreach (var left in operands)
        {
            foreach (var right in operands)
            {
                pairA.Add(left);
                pairB.Add(right);
            }
        }

        var baseRows = new List<uint>(payloads);
        baseRows.AddRange(operands);
        foreach (var extra in new[] { 2.5f, 0.5f, -0.5f, 1f, -1f, 2f, -3f })
            baseRows.Add(MathBlockBits32.ToBits(extra));
        var allRaw = new uint[NanRows];
        for (var row = 0; row < NanRows; row++)
            allRaw[row] = ((uint)row >> 23 << 31) | MathBlockBits32.ExponentMask | ((uint)row & MathBlockBits32.MantissaMask);
        uint[] scalarBits =
        [
            MathBlockBits32.ToBits(2f), MathBlockBits32.ToBits(-3f), 0u, MathBlockBits32.SignMask, MathBlockBits32.ToBits(0.5f), MathBlockBits32.ToBits(-1.5f), MathBlockBits32.ToBits(1f),
            0x7f80_0000u, 0xff80_0000u, 0x7fc0_0000u, 0xffc1_2345u, 0x7f80_0001u,
        ];
        return ([.. pairA], [.. pairB], [.. baseRows], allRaw, scalarBits);
    }

    private static void RunNanCase(
        IntPtr module,
        string name,
        MathBlockFusedExpression expression,
        int kind,
        Func<uint, float, float, float> cpu,
        (uint[] PairA, uint[] PairB, uint[] BaseRows, uint[] AllRaw, uint[] ScalarBits) rows,
        StringBuilder table,
        List<string> failures)
    {
        var (pairA, pairB, baseRows, allRaw, scalarBits) = rows;
        var rowsA = kind switch { Unary => allRaw, WithScalar => baseRows, _ => pairA };
        var rowsB = kind is Pair or Select ? pairB : null;
        var rowFlags = kind == Select ? Enumerable.Range(0, rowsA.Length).Select(row => (uint)(row & 1)).ToArray() : null;
        long total = 0;
        long validMismatches = 0;
        long invalidMismatches = 0;
        long validityNotOne = 0;
        ulong invalidMask = 0;
        ulong expectedMask = 0;
        var complex = name.StartsWith("complex", StringComparison.Ordinal);
        var first = string.Empty;
        foreach (var scalarOperand in kind == WithScalar ? scalarBits : [0u])
        {
            var vectors = new Dictionary<string, uint[]>(StringComparer.Ordinal);
            var names = expression.VectorInputNames;
            switch (kind)
            {
                case Select:
                    vectors[names[0]] = rowFlags!;
                    vectors[names[1]] = rowsA;
                    vectors[names[2]] = rowsB!;
                    break;
                case Pair:
                    vectors[names[0]] = rowsA;
                    vectors[names[1]] = rowsB!;
                    break;
                default:
                    vectors[names[0]] = rowsA;
                    break;
            }

            var (deviceBits, deviceValidity, mask) = LaunchFused(module, expression, vectors, kind == WithScalar ? [MathBlockBits32.FromBits(scalarOperand)] : []);
            invalidMask |= mask;
            for (var row = 0; row < rowsA.Length; row++)
            {
                var second = kind == WithScalar ? scalarOperand : rowsB is null ? 0u : rowsB[row];
                var flag = rowFlags is null ? 0u : rowFlags[row];
                var result = cpu(flag, MathBlockBits32.FromBits(rowsA[row]), MathBlockBits32.FromBits(second));
                var valid = MathBlockBits32.IsFinite(result);
                var expected = valid ? MathBlockBits32.ToBits(result) : MathBlockBits32.CanonicalNaNBits;
                if (complex && (!MathBlockBits32.IsFinite(MathBlockBits32.FromBits(rowsA[row])) || !MathBlockBits32.IsFinite(MathBlockBits32.FromBits(second))))
                    expectedMask |= 1UL;
                if (!valid)
                    expectedMask |= complex ? 2UL : 1UL;
                total++;
                if (deviceValidity[row] != 1u)
                    validityNotOne++;
                if (expected == deviceBits[row])
                    continue;
                if (valid)
                    validMismatches++;
                else
                    invalidMismatches++;
                if (validMismatches + invalidMismatches == 1)
                    first = $"flag {flag}, input bits 0x{rowsA[row]:X8} 0x{second:X8}, CPU bits 0x{expected:X8}, device bits 0x{deviceBits[row]:X8}";
            }
        }

        var maskDiffers = expectedMask != invalidMask;
        table.Append(CultureInfo.InvariantCulture, $"{name}\t{total}\t{validMismatches}\t{invalidMismatches}\t0x{expectedMask:X}\t0x{invalidMask:X}\t{validityNotOne}\t{first}\n");
        if (validMismatches + invalidMismatches != 0 || maskDiffers || validityNotOne != 0)
            failures.Add($"{name}: {validMismatches} valid-row and {invalidMismatches} invalid-row mismatches, mask expected 0x{expectedMask:X} got 0x{invalidMask:X}, {validityNotOne} validity rows not 1");
    }

    // The library's square root for one value: zero and +Infinity unchanged, a negative or NaN argument the canonical quiet NaN, else the correctly rounded root.
    private static float LibrarySquareRoot(float value) =>
        value == 0f || float.IsPositiveInfinity(value) ? value
        : value < 0f || float.IsNaN(value) ? MathBlockBits32.FromBits(0x7fc0_0000u)
        : MathF.Sqrt(value);

    private static MathBlockFusedExpression Make(string[] identifiers, params (string Name, MathBlockType Type)[] inputs)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select(item => builder.Input(item.Name, item.Type)).ToArray();
        var node = builder.Apply(identifiers[0], 1, nodes);
        for (var index = 1; index < identifiers.Length; index++)
            node = builder.Apply(identifiers[index], 1, node);
        return MathBlockFusedExpression.Create(builder.Output("y", node).Build());
    }

    private static ulong AllocateDevice(List<ulong> allocations, int bytes)
    {
        Driver.Require(Driver.cuMemAlloc(out var pointer, new UIntPtr((uint)Math.Max(bytes, 8))), "cuMemAlloc");
        allocations.Add(pointer);
        return pointer;
    }

    private static unsafe ulong UploadDevice<T>(List<ulong> allocations, T[] values)
        where T : unmanaged
    {
        var bytes = values.Length * sizeof(T);
        var pointer = AllocateDevice(allocations, bytes);
        fixed (T* source = values)
            Driver.Require(Driver.cuMemcpyHtoD(pointer, (IntPtr)source, new UIntPtr((uint)bytes)), "cuMemcpyHtoD");
        return pointer;
    }

    // One launch of the consumer kernel of a fused expression with a single Number output over raw input buffers: the vector inputs by name (floats as bits, Boolean flags as 0 and 1), the scalar inputs in order.
    private static unsafe (uint[] Output, uint[] Validity, ulong Mask) LaunchFused(IntPtr module, MathBlockFusedExpression expression, Dictionary<string, uint[]> vectors, float[] scalarValues)
    {
        var rows = vectors[expression.VectorInputNames[0]].Length;
        var allocations = new List<ulong>();
        try
        {
            var inputPointers = new ulong[expression.VectorInputNames.Count];
            for (var ordinal = 0; ordinal < inputPointers.Length; ordinal++)
                inputPointers[ordinal] = UploadDevice(allocations, vectors[expression.VectorInputNames[ordinal]]);
            var inputTable = UploadDevice(allocations, inputPointers);
            var scalars = UploadDevice(allocations, scalarValues.Length == 0 ? new float[1] : scalarValues);
            var outputBuffer = AllocateDevice(allocations, rows * sizeof(uint));
            var outputTable = UploadDevice(allocations, new[] { outputBuffer });
            var validityBuffer = AllocateDevice(allocations, rows * sizeof(uint));
            var validityTable = UploadDevice(allocations, new[] { validityBuffer });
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
            Driver.Require(Driver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction " + expression.CudaKernelName);
            var options = MathBlocksCudaOptions.Default;
            var blocks = (uint)Math.Min((long)options.FusedMaximumBlocks, (rows + options.FusedBlockSize - 1L) / options.FusedBlockSize);
            Driver.Require(
                Driver.cuLaunchKernel(function, blocks, 1, 1, (uint)options.FusedBlockSize, 1, 1, 0, IntPtr.Zero, (IntPtr)parameters, IntPtr.Zero),
                "cuLaunchKernel " + expression.CudaKernelName);
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
            var result = new uint[rows];
            fixed (uint* destination = result)
                Driver.Require(Driver.cuMemcpyDtoH((IntPtr)destination, outputBuffer, new UIntPtr((uint)(rows * sizeof(uint)))), "cuMemcpyDtoH");
            ulong mask = 0;
            Driver.Require(Driver.cuMemcpyDtoH((IntPtr)(&mask), maskBuffer, new UIntPtr(8)), "cuMemcpyDtoH");
            var validity = new uint[rows];
            fixed (uint* destination = validity)
                Driver.Require(Driver.cuMemcpyDtoH((IntPtr)destination, validityBuffer, new UIntPtr((uint)(rows * sizeof(uint)))), "cuMemcpyDtoH");
            return (result, validity, mask);
        }
        finally
        {
            foreach (ref var pointer in System.Runtime.InteropServices.CollectionsMarshal.AsSpan(allocations))
                _ = Driver.cuMemFree(pointer);
        }
    }

    /// <summary>
    /// Times the consumer kernel of the fused expression add, exponential, multiply over 2^24 rows (finite values, with a NaN row every 97th, +Infinity every 193rd and -Infinity every 389th) with the canonicalising select of a non-finite number
    /// output (isfinite(n) ? n : mathblocks_quiet_nan()) against the same kernel without it. The kernel without it is a test-only variant of MathBlockFusedExpression.CudaSource, made by replacing that select text with its first operand.
    /// The two kernels alternate, which goes first alternates per round, after 3 warm-up launches each; the time is the launch plus its synchronization (no transfer). The table (median and minimum of 21 launches each, the ratio, and the rows where
    /// the two outputs differ in a finite result, which must be 0) goes to device-fused-canonical-nan-timing.tsv beside the test assembly.
    /// </summary>
    [Fact]
    [Trait("Category", "Performance")]
    [Trait("Category", "CudaDevice")]
    public void CUDATimesTheFusedKernelWithAndWithoutTheCanonicalNaNSelect()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        Driver.Initialize();
        var vector = MathBlockValue.Vector([0f]).Type;
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var a = builder.Input("a", vector);
        var b = builder.Input("b", vector);
        var c = builder.Input("c", vector);
        var sum = builder.Apply("vector.add", 1, a, b);
        var exponential = builder.Apply("vector.exponential", 1, sum);
        var expression = MathBlockFusedExpression.Create(builder.Output("y", builder.Apply("vector.multiply", 1, exponential, c)).Build());
        var withSource = expression.CudaSource;
        const string Marker = "outputs[0] = isfinite(";
        var start = withSource.IndexOf(Marker, StringComparison.Ordinal);
        Assert.True(start >= 0, "The canonicalising select is not in the fused source.");
        var nodeStart = start + Marker.Length;
        var node = withSource[nodeStart..withSource.IndexOf(')', nodeStart)];
        var withoutSource = withSource.Replace($"isfinite({node}) ? {node} : mathblocks_quiet_nan()", node, StringComparison.Ordinal);
        Assert.NotEqual(withSource, withoutSource, StringComparer.Ordinal);

        var random = new Random(20_261_203);
        var first = new uint[NanRows];
        var second = new uint[NanRows];
        var third = new uint[NanRows];
        for (var row = 0; row < NanRows; row++)
        {
            first[row] = MathBlockBits32.ToBits((float)((random.NextDouble() * 60.0) - 30.0));
            second[row] = MathBlockBits32.ToBits((float)((random.NextDouble() * 60.0) - 30.0));
            third[row] = MathBlockBits32.ToBits((float)((random.NextDouble() * 4.0) - 2.0));
            if (row % 97 == 0)
                first[row] = 0x7fc1_2345u;
            if (row % 193 == 0)
                second[row] = 0x7f80_0000u;
            if (row % 389 == 0)
                first[row] = 0xff80_0000u;
        }

        var vectors = new Dictionary<string, uint[]>(StringComparer.Ordinal) { ["a"] = first, ["b"] = second, ["c"] = third };
        var (withTimes, withoutTimes, finiteDifferences, nonFiniteDifferences) = TimeFusedVariants(expression, withSource, withoutSource, vectors, 21);
        Array.Sort(withTimes);
        Array.Sort(withoutTimes);
        var withMedian = withTimes[withTimes.Length / 2];
        var withoutMedian = withoutTimes[withoutTimes.Length / 2];
        var table = new StringBuilder("variant\trows\tlaunches\tmedian_ms\tmin_ms\tmedian_ns_per_row\tratio_to_without\tfinite_rows_differing\tnon_finite_rows_differing\n");
        table.Append(string.Create(
            CultureInfo.InvariantCulture,
            $"with the canonicalising select\t{NanRows}\t{withTimes.Length}\t{withMedian:F4}\t{withTimes[0]:F4}\t{withMedian * 1e6 / NanRows:F4}\t{withMedian / withoutMedian:F4}\t{finiteDifferences}\t{nonFiniteDifferences}\n"));
        table.Append(string.Create(
            CultureInfo.InvariantCulture,
            $"without (test-only source variant)\t{NanRows}\t{withoutTimes.Length}\t{withoutMedian:F4}\t{withoutTimes[0]:F4}\t{withoutMedian * 1e6 / NanRows:F4}\t1\t{finiteDifferences}\t{nonFiniteDifferences}\n"));
        File.WriteAllText(Path.Combine(AppContext.BaseDirectory, "device-fused-canonical-nan-timing.tsv"), table.ToString());
        output.WriteLine(table.ToString());
        Assert.Equal(0L, finiteDifferences);
    }

    private static unsafe (double[] With, double[] Without, long FiniteDifferences, long NonFiniteDifferences) TimeFusedVariants(
        MathBlockFusedExpression expression,
        string withSource,
        string withoutSource,
        Dictionary<string, uint[]> vectors,
        int rounds)
    {
        Driver.Require(Driver.cuModuleLoadData(out var withModule, MathBlockCudaTestPtx.Compile(withSource, "canonical-nan-with.cu")), "cuModuleLoadData");
        Driver.Require(Driver.cuModuleLoadData(out var withoutModule, MathBlockCudaTestPtx.Compile(withoutSource, "canonical-nan-without.cu")), "cuModuleLoadData");
        var rows = vectors[expression.VectorInputNames[0]].Length;
        var allocations = new List<ulong>();
        try
        {
            Driver.Require(Driver.cuModuleGetFunction(out var withFunction, withModule, expression.CudaKernelName), "cuModuleGetFunction");
            Driver.Require(Driver.cuModuleGetFunction(out var withoutFunction, withoutModule, expression.CudaKernelName), "cuModuleGetFunction");
            var inputPointers = new ulong[expression.VectorInputNames.Count];
            for (var ordinal = 0; ordinal < inputPointers.Length; ordinal++)
                inputPointers[ordinal] = UploadDevice(allocations, vectors[expression.VectorInputNames[ordinal]]);
            var inputTable = UploadDevice(allocations, inputPointers);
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
            var blockSize = (uint)options.FusedBlockSize;
            var parameterBlock = (IntPtr)parameters;
            double Time(IntPtr function)
            {
                var started = Stopwatch.GetTimestamp();
                Driver.Require(Driver.cuLaunchKernel(function, blocks, 1, 1, blockSize, 1, 1, 0, IntPtr.Zero, parameterBlock, IntPtr.Zero), "cuLaunchKernel");
                Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
                return Stopwatch.GetElapsedTime(started).TotalMilliseconds;
            }

            for (var warm = 0; warm < 3; warm++)
            {
                _ = Time(withFunction);
                _ = Time(withoutFunction);
            }

            _ = Time(withFunction);
            var withOutput = DownloadWords(outputBuffer, rows);
            _ = Time(withoutFunction);
            var withoutOutput = DownloadWords(outputBuffer, rows);
            var withTimes = new double[rounds];
            var withoutTimes = new double[rounds];
            for (var round = 0; round < rounds; round++)
            {
                if (round % 2 == 0)
                {
                    withTimes[round] = Time(withFunction);
                    withoutTimes[round] = Time(withoutFunction);
                }
                else
                {
                    withoutTimes[round] = Time(withoutFunction);
                    withTimes[round] = Time(withFunction);
                }
            }

            var (finiteDifferences, nonFiniteDifferences) = CountDifferences(withOutput, withoutOutput);
            return (withTimes, withoutTimes, finiteDifferences, nonFiniteDifferences);
        }
        finally
        {
            foreach (ref var pointer in System.Runtime.InteropServices.CollectionsMarshal.AsSpan(allocations))
                _ = Driver.cuMemFree(pointer);
            _ = Driver.cuModuleUnload(withModule);
            _ = Driver.cuModuleUnload(withoutModule);
        }
    }

    private const int Unary = 0;
    private const int Pair = 1;
    private const int WithScalar = 2;
    private const int Select = 3;

    private static (string Name, MathBlockFusedExpression Expression, int Kind, Func<uint, float, float, float> Cpu)[] FusedNanCases()
    {
        var vector = MathBlockValue.Vector([0f]).Type;
        var flags = MathBlockValue.BooleanVector([true]).Type;
        var scalar = MathBlockValue.Scalar(1f).Type;
        return
        [
            ("absolute", Make(["vector.absolute"], ("a", vector)), Unary, (_, a, _) => MathBlockBits32.Abs(a)),
            ("square", Make(["vector.square"], ("a", vector)), Unary, (_, a, _) => a * a),
            ("exponential", Make(["vector.exponential"], ("a", vector)), Unary, (_, a, _) => MathBlockScalar.Exponential(a)),
            ("natural-logarithm (control)", Make(["vector.natural-logarithm"], ("a", vector)), Unary, (_, a, _) => MathBlockScalar.NaturalLogarithm(a)),
            ("square-root (control)", Make(["vector.square-root"], ("a", vector)), Unary, (_, a, _) => LibrarySquareRoot(a)),
            ("positive-part (control)", Make(["vector.positive-part"], ("a", vector)), Unary, (_, a, _) => MathBlockBits32.Max(a, 0f)),
            ("add", Make(["vector.add"], ("a", vector), ("b", vector)), Pair, (_, a, b) => a + b),
            ("subtract", Make(["vector.subtract"], ("a", vector), ("b", vector)), Pair, (_, a, b) => a - b),
            ("multiply", Make(["vector.multiply"], ("a", vector), ("b", vector)), Pair, (_, a, b) => a * b),
            ("divide", Make(["vector.divide"], ("a", vector), ("b", vector)), Pair, (_, a, b) => a / b),
            ("complex create + real", Make(["complex-vector.create", "complex-vector.real"], ("a", vector), ("b", vector)), Pair, (_, a, b) => new Complex(a, b).Real),
            ("complex create + imaginary", Make(["complex-vector.create", "complex-vector.imaginary"], ("a", vector), ("b", vector)), Pair, (_, a, b) => new Complex(a, b).Imaginary),
            ("complex create + magnitude", Make(["complex-vector.create", "complex-vector.magnitude"], ("a", vector), ("b", vector)), Pair, (_, a, b) => MathBlockComplex.Magnitude(new Complex(a, b))),
            ("select", Make(["vector.select"], ("c", flags), ("a", vector), ("b", vector)), Select, (flag, a, b) => flag != 0u ? a : b),
            ("add-scalar", Make(["vector.add-scalar"], ("a", vector), ("s", scalar)), WithScalar, (_, a, s) => a + s),
            ("scale", Make(["vector.scale"], ("a", vector), ("s", scalar)), WithScalar, (_, a, s) => a * s),
            ("power", Make(["vector.power"], ("a", vector), ("s", scalar)), WithScalar, (_, a, s) => MathBlockScalar.Power(a, s)),
        ];
    }

    private static unsafe uint[] DownloadWords(ulong pointer, int count)
    {
        var result = new uint[count];
        fixed (uint* destination = result)
            Driver.Require(Driver.cuMemcpyDtoH((IntPtr)destination, pointer, new UIntPtr((uint)(count * sizeof(uint)))), "cuMemcpyDtoH");
        return result;
    }

    // The rows where two output buffers differ, split by whether the second buffer's value is finite.
    private static (long Finite, long NonFinite) CountDifferences(uint[] left, uint[] right)
    {
        long finite = 0;
        long nonFinite = 0;
        for (var row = 0; row < left.Length; row++)
        {
            if (left[row] == right[row])
                continue;
            if (MathBlockBits32.IsFinite(MathBlockBits32.FromBits(right[row])))
                finite++;
            else
                nonFinite++;
        }

        return (finite, nonFinite);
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

    private static long FillChunkInputs(float[] buffer, int chunk)
    {
        var baseBits = (uint)chunk << 24;
        // Exponent 0xFF sits in bits 23..30, so only chunks whose low 7 bits are 0x7F can contain non-finite bit patterns.
        if ((chunk & 0x7F) != 0x7F)
        {
            Parallel.For(0, 64, part =>
            {
                var from = part * (ChunkRows / 64);
                for (var index = from; index < from + (ChunkRows / 64); index++)
                    buffer[index] = MathBlockBits32.FromBits(baseBits + (uint)index);
            });
            return 0L;
        }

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

                buffer[index] = value;
            }

            Interlocked.Add(ref chunkSkipped, local);
        });
        return chunkSkipped;
    }

    private static void RecordComparison((long Count, int FirstIndex, string Description) comparison, ref long mismatches, ref string firstMismatch)
    {
        if (comparison.Count == 0)
            return;
        if (mismatches == 0)
            firstMismatch = comparison.Description;
        mismatches += comparison.Count;
    }

    private static MathBlockValue RunDevice(MathBlocksCUDAProgram compiled, float[] inputs)
    {
        var named = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["input0"] = MathBlockValue.VectorOwned(inputs, default),
            ["input1"] = MathBlockValue.Scalar(Fill),
        };
        compiled.UploadInputs(named);
        compiled.ExecuteResident();
        return compiled.ReadOutputs()["result"];
    }

    /// <summary>Uploads the inputs, runs the device and compares every row with the CPU routine; returns the count of differing rows and a description of the first.</summary>
    private static (long Count, int FirstIndex, string Description) RunAndCompare(MathBlocksCUDAProgram compiled, float[] inputs, bool isExponential, uint[] calibration) =>
        Compare(inputs, RunDevice(compiled, inputs), isExponential, calibration);

    private static (long Count, int FirstIndex, string Description) Compare(float[] inputs, MathBlockValue result, bool isExponential, uint[] calibration)
    {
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
        var cal0 = calibration[0];
        var cal1 = calibration[1];
        var cal2 = calibration[2];
        Parallel.For(0, Parts, part =>
        {
            var start = part * span;
            var end = start + span;
            var localCount = 0L;
            var localFirst = -1;
            var localCpu = 0u;
            var localDevice = 0u;
            if (isExponential)
            {
                for (var index = start; index < end; index++)
                {
                    var raw = MathBlockScalar.Exponential(inputs[index]);
                    var expected = MathBlockBits32.IsFinite(raw)
                        ? MathBlockBits32.ToBits(raw)
                        : (MathBlockBits32.IsNaN(raw) ? cal0 : (MathBlockBits32.IsNegative(raw) ? cal2 : cal1));
                    var actual = MathBlockBits32.ToBits(device[index]);
                    if (expected != actual)
                    {
                        if (localCount++ == 0)
                        {
                            localFirst = index;
                            localCpu = expected;
                            localDevice = actual;
                        }
                    }
                }
            }
            else
            {
                for (var index = start; index < end; index++)
                {
                    var raw = MathBlockScalar.NaturalLogarithm(inputs[index]);
                    var expected = MathBlockBits32.IsFinite(raw)
                        ? MathBlockBits32.ToBits(raw)
                        : (MathBlockBits32.IsNaN(raw) ? cal0 : (MathBlockBits32.IsNegative(raw) ? cal2 : cal1));
                    var actual = MathBlockBits32.ToBits(device[index]);
                    if (expected != actual)
                    {
                        if (localCount++ == 0)
                        {
                            localFirst = index;
                            localCpu = expected;
                            localDevice = actual;
                        }
                    }
                }
            }

            counts[part] = localCount;
            firsts[part] = localFirst;
            cpuBits[part] = localCpu;
            deviceBits[part] = localDevice;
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
