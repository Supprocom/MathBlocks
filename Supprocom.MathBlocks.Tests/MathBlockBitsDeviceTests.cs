using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The device parity and speed of the bit-level primitives, in kernels of their own (MathBlockBitsDevice). For every function and precision a kernel folds a checksum of the
/// bit-level reference and, where a device instruction exists, of that instruction, over a sweep: every one of the 2^32 single-precision patterns, and 2^28 double-precision
/// patterns of MathBlockBitsSweep.Pattern64. The reference's checksum must equal the CoreCLR reference's, which is the parity of the device with CoreCLR; an instruction whose
/// checksum equals the reference's is bit-identical to it on this device, and is a candidate of the device rows of the choice table. The speed is the time of a longer launch
/// of the same kernel, in picoseconds per element. Lines go to the file named by MATHBLOCKS_DEVICE_LOG (tab separated: device, function, precision, variant, parity with
/// CoreCLR, picoseconds per element). It needs a CUDA device: about 6 minutes.
/// </summary>
public sealed class MathBlockBitsDeviceTests
{
    private const int Blocks = 1_024;
    private const int Threads = 256;
    private const long SingleCount = 1L << 32;
    private const long DoubleCount = 1L << 28;
    private const long TimedCount = 1L << 25;
    private const int TimedRepetitions = 16;

    // The functions that have a kernel, and the variants of each: (function, hardware variant exists).
    private static readonly (string Function, MathBlockBitsKind Kind, bool Hardware)[] Kernels =
    [
        ("abs", MathBlockBitsKind.Unary, true), ("neg", MathBlockBitsKind.Unary, true), ("trunc", MathBlockBitsKind.Unary, true), ("floor", MathBlockBitsKind.Unary, true),
        ("ceil", MathBlockBitsKind.Unary, true), ("round", MathBlockBitsKind.Unary, true), ("copysign", MathBlockBitsKind.Binary, true), ("min", MathBlockBitsKind.Binary, false),
        ("max", MathBlockBitsKind.Binary, false), ("ilogb", MathBlockBitsKind.Unary, true), ("scaleb", MathBlockBitsKind.Scale, true)
    ];

    /// <summary>Verifies the device's reference kernels give the CoreCLR reference's checksum, and records which device instructions are bit-identical and how fast each variant is.</summary>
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
                foreach (var (function, kind, hardware) in Kernels.Select(k => (k.Function, k.Kind, k.Hardware)).Append(("other", MathBlockBitsKind.Unary, false)))
                {
                    var variants = hardware ? new[] { "ref", "hw" } : new[] { "ref" };
                    foreach (var variant in variants)
                    {
                        var name = $"bits{bits}_{function}_{variant}";
                        var expected = Expected(function, bits, variant, count);
                        var device = Launch(module, name, partial, 0, count, 1);
                        var timedWatch = Stopwatch.StartNew();
                        _ = Launch(module, name, partial, 0, TimedCount, TimedRepetitions);
                        timedWatch.Stop();
                        var picoseconds = timedWatch.Elapsed.TotalMilliseconds * 1e9 / (TimedCount * (double)TimedRepetitions);
                        var parity = device == expected;
                        lines.Add(string.Create(CultureInfo.InvariantCulture, $"{DeviceName()}\t{function}\t{bits}\t{variant}\t{(parity ? "equal" : "DIFFERENT")}\t{picoseconds:F2}"));
                        if (!parity && string.Equals(variant, "ref", StringComparison.Ordinal))
                            failures.Add(name);
                    }
                }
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

    private static ulong Expected(string function, int bits, string variant, long count)
    {
        if (string.Equals(function, "other", StringComparison.Ordinal))
            return MathBlockBitsSweeps.FoldChecksum(bits, 0, count);
        var candidate = string.Equals(variant, "ref", StringComparison.Ordinal) ? "bits" : "hardware";
        var proofCase = MathBlockBitsProofCases.All.Single(item =>
            string.Equals(item.Function, function, StringComparison.Ordinal) && item.Bits == bits && string.Equals(item.Candidate, candidate, StringComparison.Ordinal));
        return proofCase.Checksum(0, count);
    }

    private static ulong Launch(IntPtr module, string name, ulong partial, long start, long count, int repetitions)
    {
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, name), "cuModuleGetFunction " + name);
        var storage = new IntPtr[4];
        var parameterArray = Marshal.AllocHGlobal(4 * IntPtr.Size);
        try
        {
            for (var index = 0; index < 4; index++)
                storage[index] = Marshal.AllocHGlobal(8);
            Marshal.WriteInt64(storage[0], unchecked((long)partial));
            Marshal.WriteInt64(storage[1], start);
            Marshal.WriteInt64(storage[2], count);
            Marshal.WriteInt32(storage[3], repetitions);
            for (var index = 0; index < 4; index++)
                Marshal.WriteIntPtr(parameterArray, index * IntPtr.Size, storage[index]);
            Driver.Require(
                Driver.cuLaunchKernel(function, Blocks, 1, 1, Threads, 1, 1, 0, IntPtr.Zero, parameterArray, IntPtr.Zero),
                "cuLaunchKernel " + name);
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize " + name);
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
}
