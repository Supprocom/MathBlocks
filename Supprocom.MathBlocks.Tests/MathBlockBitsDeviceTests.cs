using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The device parity of the single-precision bit-level primitives, in kernels of their own (MathBlockBitsDevice). For every function a kernel folds a checksum over
/// every one of the 2^32 patterns, and it must equal the checksum CoreCLR folds over the same function. When it does not, a probe kernel runs the function over special
/// values and a sample, and the first differing operands are reported with both results. It needs a CUDA device.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockBitsDeviceTests
{
    private const int Blocks = 1_024;
    private const int Threads = 256;
    private const int ChunkShift = 20;
    private const ulong Patterns = 1ul << 32;
    private const int ProbeSample = 1 << 20;
    private const int ReportedDifferences = 3;

    /// <summary>Verifies every function gives the same checksum on the device as on CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDeviceEqualsCoreCLR()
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
        try
        {
            for (var function = 0; function < MathBlockBitsSweep.FunctionCount; function++)
            {
                if (DeviceChecksum(module, partial, function) != HostChecksum(function))
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"function {function}: {Differences(module, function)}"));
            }
        }
        finally
        {
            _ = Driver.cuMemFree(partial);
            _ = Driver.cuModuleUnload(module);
        }

        Assert.True(failures.Count == 0, "The device differs from CoreCLR in: " + string.Join("; ", failures));
    }

    private static ulong HostChecksum(int function)
    {
        long total = 0;
        _ = Parallel.For(0, (int)(Patterns >> ChunkShift), chunk =>
        {
            var start = (uint)chunk << ChunkShift;
            var sum = 0ul;
            for (var offset = 0u; offset < (1u << ChunkShift); offset++)
            {
                var operand = start + offset;
                sum = unchecked(sum + MathBlockBitsSweep.Mix32(operand, MathBlockBitsSweep.Evaluate32(function, operand)));
            }

            _ = Interlocked.Add(ref total, unchecked((long)sum));
        });
        return unchecked((ulong)total);
    }

    private static ulong DeviceChecksum(IntPtr module, ulong partial, int function)
    {
        Launch(module, "bits32_checksum", [partial, Patterns, (ulong)function]);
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

    // Runs the probe over the zeros, the infinities, NaNs of both kinds and signs and a spread sample, and describes the first operands whose results differ.
    private static string Differences(IntPtr module, int function)
    {
        uint[] operands =
        [
            0u, 0x8000_0000u, 0x7f80_0000u, 0xff80_0000u, 0x7f80_0001u, 0xff80_0001u, 0x7fc0_0000u, 0xffc0_0000u,
            .. Enumerable.Range(0, ProbeSample).Select(index => (uint)index * 0x9e37_79b1u)
        ];
        var results = Probe(module, operands, function);
        var differences = operands.Zip(results)
            .Where(pair => pair.Second != MathBlockBitsSweep.Evaluate32(function, pair.First))
            .Take(ReportedDifferences)
            .Select(pair => string.Create(
                CultureInfo.InvariantCulture,
                $"input {pair.First:x8} device {pair.Second:x8} CoreCLR {MathBlockBitsSweep.Evaluate32(function, pair.First):x8}"))
            .ToArray();
        return differences.Length == 0 ? "no probed operand differs" : string.Join(", ", differences);
    }

    private static uint[] Probe(IntPtr module, uint[] operands, int function)
    {
        var bytes = new UIntPtr((uint)(operands.Length * sizeof(uint)));
        Driver.Require(Driver.cuMemAlloc(out var input, bytes), "cuMemAlloc");
        Driver.Require(Driver.cuMemAlloc(out var output, bytes), "cuMemAlloc");
        var results = new uint[operands.Length];
        var source = GCHandle.Alloc(operands, GCHandleType.Pinned);
        var target = GCHandle.Alloc(results, GCHandleType.Pinned);
        try
        {
            Driver.Require(Driver.cuMemcpyHtoD(input, source.AddrOfPinnedObject(), bytes), "cuMemcpyHtoD");
            Launch(module, "bits32_probe", [input, output, (ulong)operands.Length, (ulong)function]);
            Driver.Require(Driver.cuMemcpyDtoH(target.AddrOfPinnedObject(), output, bytes), "cuMemcpyDtoH");
            return results;
        }
        finally
        {
            source.Free();
            target.Free();
            _ = Driver.cuMemFree(input);
            _ = Driver.cuMemFree(output);
        }
    }

    // A launch of the 1,024 x 256 grid with 8-byte arguments (the last may be a 4-byte int, written in its low half), then a synchronise.
    private static void Launch(IntPtr module, string name, ulong[] arguments)
    {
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
    }
}
