using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The device parity and speed of the bit-level primitives, in kernels of their own (MathBlockBitsDevice). For every function and precision a kernel folds a checksum of the
/// bit-level reference and, where a device instruction exists, of that instruction, over a sweep: every one of the 2^32 single-precision patterns, and 2^28 double-precision
/// patterns of MathBlockBitsSweep.Pattern64 (they include signalling NaNs, zeros, infinities, subnormals and the halfway values). The reference's checksum must equal the
/// CoreCLR reference's, which is the parity of the device with CoreCLR. An instruction is compared with the reference (the column that decides whether it can be a choice) and,
/// for information, with the CoreCLR instruction of the same function. When it differs from the reference, a probe kernel runs both over the edge list and a sample and the first
/// three differing operands are printed with both results. The speed is a dependent chain of the function in registers (no memory traffic), the best of five launches, measured twice
/// in separate passes so the noise shows; it is in picoseconds per evaluation. Lines go to the file named by MATHBLOCKS_DEVICE_LOG (tab separated: device, function, precision,
/// variant, against the reference, against the CoreCLR instruction, picoseconds of pass 1, picoseconds of pass 2, checksum of the timed launch). Variants: ref, hw (the instruction), hy (the hybrid). It needs a CUDA device: about 16 minutes.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockBitsDeviceTests
{
    private const int Blocks = 1_024;
    private const int Threads = 256;
    private const long SingleCount = 1L << 32;
    private const long DoubleCount = 1L << 28;
    private const long TimedCount = 1L << 22;
    private const int TimedLaunches = 5;
    private const int ProbeSample = 1 << 20;

    // The functions that have a kernel, and the variants of each beyond the reference: hw is the device instruction, hy the hybrid (the reference for a NaN operand, the
    // instruction otherwise). scaleb has no instruction candidate: scalbnf compiles to ex2.approx.ftz, which the allow-list forbids.
    private static readonly (string Function, string[] Variants)[] Kernels =
    [
        ("abs", ["hw", "hy"]), ("neg", ["hw", "hy"]), ("trunc", ["hw", "hy"]), ("floor", ["hw", "hy"]), ("ceil", ["hw", "hy"]), ("round", ["hw", "hy"]),
        ("copysign", ["hw"]), ("min", []), ("max", []), ("ilogb", ["hw", "hy"]), ("scaleb", []), ("other", [])
    ];

    /// <summary>Verifies the device's reference kernels give the CoreCLR reference's checksum, and records which device instructions are bit-identical to the reference and how fast each variant is.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceReferenceEqualsCoreCLRAndTheInstructionsAreMeasured()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var compile = typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
            .GetMethod("CompilePtx", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public, [typeof(string), typeof(string)])!;
        var ptx = (byte[])compile.Invoke(null, [MathBlockBitsDeviceSourceTests.TranspiledSource(), "mathblocks-bits.cu"])!;
        Driver.Initialize();
        Driver.Require(Driver.cuModuleLoadData(out var module, ptx), "cuModuleLoadData");
        Driver.Require(Driver.cuMemAlloc(out var partial, new UIntPtr((uint)(Blocks * Threads * sizeof(ulong)))), "cuMemAlloc");
        var failures = new List<string>();
        var lines = new List<string>();
        try
        {
            foreach (var bits in new[] { 32, 64 })
            {
                var count = bits == 32 ? SingleCount : DoubleCount;
                foreach (var (function, extra) in Kernels)
                {
                    var reference = Expected(function, bits, "bits", count);
                    foreach (var variant in extra.Prepend("ref"))
                    {
                        var name = $"bits{bits}_{function}_{variant}";
                        var device = Launch(module, name, partial, 0, count, 1, out _);
                        var againstReference = device == reference;
                        var cpuInstruction = string.Equals(variant, "hw", StringComparison.Ordinal) ? Expected(function, bits, "hardware", count) : reference;
                        var againstInstruction = device == cpuInstruction;
                        if (!againstReference && string.Equals(variant, "ref", StringComparison.Ordinal))
                            failures.Add(name);
                        lines.Add(string.Create(CultureInfo.InvariantCulture, $"{DeviceName()}\t{function}\t{bits}\t{variant}\t{(againstReference ? "equal" : "DIFFERENT")}\t{(againstInstruction ? "equal" : "DIFFERENT")}"));
                        if (!againstReference && !string.Equals(variant, "ref", StringComparison.Ordinal))
                            lines.AddRange(Mismatches(module, function, bits, variant));
                    }
                }
            }

            // Two passes over every kernel; the repetitions are found in the first (a launch of at least 100 ms), and the checksum of a launch shows that the work was done.
            var rows = lines.Where(line => line.Split('\t').Length == 6).ToList();
            var picoseconds = new List<(double First, double Second, ulong Checksum)>();
            var repetitionsOf = new int[rows.Count];
            for (var pass = 0; pass < 2; pass++)
            {
                for (var index = 0; index < rows.Count; index++)
                {
                    var fields = rows[index].Split('\t');
                    var name = $"bits{fields[2]}_{fields[1]}_{fields[3]}";
                    if (pass == 0)
                        repetitionsOf[index] = FindRepetitions(module, name, partial);
                    var best = BestOf(module, name, partial, repetitionsOf[index], out var checksum);
                    var value = best * 1e9 / (TimedCount * (double)repetitionsOf[index]);
                    if (pass == 0)
                        picoseconds.Add((value, 0, checksum));
                    else
                        picoseconds[index] = (picoseconds[index].First, value, checksum);
                }
            }

            for (var index = 0; index < rows.Count; index++)
            {
                var position = lines.IndexOf(rows[index]);
                lines[position] = string.Create(CultureInfo.InvariantCulture, $"{rows[index]}\t{picoseconds[index].First:F3}\t{picoseconds[index].Second:F3}\t{picoseconds[index].Checksum:x16}");
            }
        }
        finally
        {
            _ = Driver.cuMemFree(partial);
            _ = Driver.cuModuleUnload(module);
        }

        Console.WriteLine(string.Join('\n', lines));
        var path = Environment.GetEnvironmentVariable("MATHBLOCKS_DEVICE_LOG");
        if (!string.IsNullOrEmpty(path))
            File.AppendAllLines(path, lines);
        Assert.True(failures.Count == 0, "The device reference differs from CoreCLR in: " + string.Join(", ", failures));
    }

    private static string DeviceName() => Environment.GetEnvironmentVariable("MATHBLOCKS_DEVICE_NAME") ?? "device";

    private static ulong Expected(string function, int bits, string candidate, long count)
    {
        if (string.Equals(function, "other", StringComparison.Ordinal))
            return MathBlockBitsSweeps.FoldChecksum(bits, 0, count);
        var proofCase = MathBlockBitsProofCases.All.Single(item =>
            string.Equals(item.Function, function, StringComparison.Ordinal) && item.Bits == bits && string.Equals(item.Candidate, candidate, StringComparison.Ordinal));
        return proofCase.Checksum(0, count);
    }

    // Runs the variant's and the reference's probe over the edge list and a sample, and describes the operands whose results differ: the first three of each class of operand
    // (signalling or quiet NaN, either sign, and every operand that is not a NaN), with the number of each class.
    private static List<string> Mismatches(IntPtr module, string function, int bits, string variant)
    {
        var operands = new List<ulong>();
        if (bits == 32)
        {
            operands.AddRange(MathBlockBitsSweeps.SingleEdges.Select(edge => (ulong)edge));
            for (var index = 0; index < ProbeSample; index++)
                operands.Add((uint)((ulong)index * 0x9e37_79b1ul));
        }
        else
        {
            operands.AddRange(MathBlockBitsSweeps.DoubleEdges);
            for (var index = 0; index < ProbeSample; index++)
                operands.Add(MathBlockBitsSweep.Pattern64((ulong)index));
        }

        var candidate = Probe(module, $"bits{bits}_{function}_{variant}_probe", operands, bits);
        var reference = Probe(module, $"bits{bits}_{function}_ref_probe", operands, bits);
        var result = new List<string>();
        var width = bits == 32 ? "x8" : "x16";
        var signBit = bits == 32 ? 0x8000_0000ul : 0x8000_0000_0000_0000ul;
        var exponent = bits == 32 ? 0x7f80_0000ul : 0x7ff0_0000_0000_0000ul;
        var quiet = bits == 32 ? 0x0040_0000ul : 0x0008_0000_0000_0000ul;
        var magnitudeMask = bits == 32 ? 0x7fff_fffful : 0x7fff_ffff_ffff_fffful;
        var counts = new Dictionary<string, int>(StringComparer.Ordinal);
        for (var index = 0; index < operands.Count; index++)
        {
            if (candidate[index] == reference[index])
                continue;
            var operand = operands[index];
            var isNaN = (operand & magnitudeMask) > exponent;
            var kind = !isNaN ? "not a NaN" : ((operand & quiet) != 0 ? "quiet NaN" : "signalling NaN") + ((operand & signBit) != 0 ? ", negative" : ", positive");
            counts[kind] = counts.GetValueOrDefault(kind) + 1;
            if (counts[kind] <= 3)
            {
                result.Add(string.Create(
                    CultureInfo.InvariantCulture,
                    $"  mismatch {function}/{bits}/{variant} [{kind}]: input {operand.ToString(width, CultureInfo.InvariantCulture)} {variant} {candidate[index].ToString(width, CultureInfo.InvariantCulture)} reference {reference[index].ToString(width, CultureInfo.InvariantCulture)}"));
            }
        }

        foreach (var (kind, count) in counts.OrderBy(pair => pair.Key, StringComparer.Ordinal))
            result.Add(string.Create(CultureInfo.InvariantCulture, $"  {function}/{bits}/{variant}: {count} of {operands.Count} probed operands differ, class {kind}"));
        if (counts.Count == 0)
            result.Add(string.Create(CultureInfo.InvariantCulture, $"  {function}/{bits}/{variant}: no probed operand differs (the checksums differ elsewhere in the sweep)"));
        return result;
    }

    private static ulong[] Probe(IntPtr module, string name, List<ulong> operands, int bits)
    {
        var size = bits == 32 ? sizeof(uint) : sizeof(ulong);
        var bytes = new UIntPtr((uint)(operands.Count * size));
        Driver.Require(Driver.cuMemAlloc(out var input, bytes), "cuMemAlloc");
        Driver.Require(Driver.cuMemAlloc(out var output, bytes), "cuMemAlloc");
        var host = Marshal.AllocHGlobal(operands.Count * size);
        try
        {
            for (var index = 0; index < operands.Count; index++)
            {
                if (bits == 32)
                    Marshal.WriteInt32(host, index * 4, unchecked((int)(uint)operands[index]));
                else
                    Marshal.WriteInt64(host, index * 8, unchecked((long)operands[index]));
            }

            Driver.Require(Driver.cuMemcpyHtoD(input, host, bytes), "cuMemcpyHtoD");
            LaunchRaw(module, name, [input, output, (ulong)operands.Count], [8, 8, 8]);
            Driver.Require(Driver.cuMemcpyDtoH(host, output, bytes), "cuMemcpyDtoH");
            var result = new ulong[operands.Count];
            for (var index = 0; index < result.Length; index++)
                result[index] = bits == 32 ? (uint)Marshal.ReadInt32(host, index * 4) : unchecked((ulong)Marshal.ReadInt64(host, index * 8));
            return result;
        }
        finally
        {
            Marshal.FreeHGlobal(host);
            _ = Driver.cuMemFree(input);
            _ = Driver.cuMemFree(output);
        }
    }

    // A launch of the 1,024 x 256 grid with 8-byte arguments (the last may be a 4-byte int, written in its low half), then a synchronise; returns the milliseconds of launch and synchronise.
    private static double LaunchRaw(IntPtr module, string name, ulong[] arguments, int[] sizes)
    {
        _ = sizes;
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, name), "cuModuleGetFunction " + name);
        var storage = new IntPtr[arguments.Length];
        var parameterArray = Marshal.AllocHGlobal(arguments.Length * IntPtr.Size);
        try
        {
            for (var index = 0; index < arguments.Length; index++)
            {
                storage[index] = Marshal.AllocHGlobal(8);
                Marshal.WriteInt64(storage[index], unchecked((long)arguments[index]));
                Marshal.WriteIntPtr(parameterArray, index * IntPtr.Size, storage[index]);
            }

            var watch = Stopwatch.StartNew();
            Driver.Require(
                Driver.cuLaunchKernel(function, Blocks, 1, 1, Threads, 1, 1, 0, IntPtr.Zero, parameterArray, IntPtr.Zero),
                "cuLaunchKernel " + name);
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize " + name);
            watch.Stop();
            return watch.Elapsed.TotalMilliseconds;
        }
        finally
        {
            foreach (var pointer in storage)
            {
                if (pointer != IntPtr.Zero)
                    Marshal.FreeHGlobal(pointer);
            }

            Marshal.FreeHGlobal(parameterArray);
        }
    }

    private static ulong Launch(IntPtr module, string name, ulong partial, long start, long count, int repetitions, out double milliseconds)
    {
        milliseconds = LaunchRaw(module, name, [partial, (ulong)start, (ulong)count, (ulong)(uint)repetitions], [8, 8, 8, 4]);
        var staging = new ulong[Blocks * Threads];
        var handle = GCHandle.Alloc(staging, GCHandleType.Pinned);
        try
        {
            Driver.Require(Driver.cuMemcpyDtoH(handle.AddrOfPinnedObject(), partial, new UIntPtr((uint)(staging.Length * sizeof(ulong)))), "cuMemcpyDtoH");
        }
        finally
        {
            handle.Free();
        }

        ulong total = 0;
        foreach (var value in staging)
            total = unchecked(total + value);
        return total;
    }

    // The number of chained repetitions that makes one launch last at least 100 ms.
    private static int FindRepetitions(IntPtr module, string name, ulong partial)
    {
        var repetitions = 16;
        while (repetitions < (1 << 20))
        {
            _ = Launch(module, name, partial, 0, TimedCount, repetitions, out var milliseconds);
            if (milliseconds >= 100.0)
                break;
            repetitions *= 2;
        }

        return repetitions;
    }

    private static double BestOf(IntPtr module, string name, ulong partial, int repetitions, out ulong checksum)
    {
        var best = double.MaxValue;
        checksum = 0;
        for (var launch = 0; launch < TimedLaunches; launch++)
        {
            checksum = Launch(module, name, partial, 0, TimedCount, repetitions, out var milliseconds);
            best = Math.Min(best, milliseconds);
        }

        return best;
    }
}
