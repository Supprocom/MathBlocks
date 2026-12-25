using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using Soft = MathBlockSoftDouble;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Device proof and timing of the soft-double, for the Supervisor's device slot. The soft route is compared bit for bit with the hardware double of the CoreCLR over 2^21 stratified rows, and the
/// native fp64 route likewise (NaN payloads aside, which the native route does not canonicalize); then every soft candidate and the native instruction are timed as a dependent chain.
/// Set MATHBLOCKS_SOFTDOUBLE_DEVICE_TSV to a file to receive the timing table.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockSoftDoubleDeviceTests
{
    internal const int ParityRows = 1 << 21;
    private const int TimingRows = 1 << 22;

    // The slots of the parity kernel that the native fp64 route also fills.
    private static readonly int[] NativeSlots = [0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 15, 16];

    private static ulong ExpectedHardware(int slot, ulong a, ulong b, ulong c)
    {
        double x = SoftDoubleProof.Dbl(a), y = SoftDoubleProof.Dbl(b), z = SoftDoubleProof.Dbl(c);
        return slot switch
        {
            0 => SoftDoubleProof.Bits(x + y),
            1 => SoftDoubleProof.Bits(x - y),
            2 => SoftDoubleProof.Bits(x * y),
            3 => SoftDoubleProof.Bits(x / y),
            4 => SoftDoubleProof.Bits(Math.Sqrt(x)),
            5 or 6 => SoftDoubleProof.Bits(Math.FusedMultiplyAdd(x, y, z)),
            7 => SoftDoubleProof.Bits(Math.Floor(x)),
            8 => SoftDoubleProof.Bits(Math.Ceiling(x)),
            9 => SoftDoubleProof.Bits(Math.Truncate(x)),
            10 => SoftDoubleProof.Bits(Math.Round(x, MidpointRounding.ToEven)),
            11 => SoftDoubleProof.Bits(Math.Round(x, MidpointRounding.AwayFromZero)),
            12 => SoftDoubleProof.Bits(-x),
            13 => SoftDoubleProof.Bits(Math.Abs(x)),
            14 => SoftDoubleProof.Bits(Math.CopySign(x, y)),
            15 => BitConverter.SingleToUInt32Bits((float)x),
            16 => SoftDoubleProof.Bits((double)(long)a),
            17 => (ulong)(long)x,
            18 => SoftDoubleProof.Bits(Math.ScaleB(x, (int)(b >> 53) - 512)),
            19 => (ulong)(long)Math.ILogB(x),
            22 => (ulong)(long)(int)x,
            _ => Soft.TotalOrderKey(a) is var key && slot == 25 ? (ulong)key : 0UL
        };
    }

    // Slots without a hardware twin, from the soft code on the CoreCLR (the same source the device runs).
    private static ulong ExpectedSoft(int slot, ulong a, ulong b)
    {
        switch (slot)
        {
            case 20:
                return Soft.FrExp(a, out _);
            case 21:
                return Soft.FromSingle((uint)a);
            case 23:
                _ = Soft.FrExp(a, out var e);
                return (ulong)(long)e;
            case 24:
                return (Soft.Equal(a, b) ? 1UL : 0UL) | (Soft.Less(a, b) ? 2UL : 0UL) | (Soft.LessEqual(a, b) ? 4UL : 0UL) | (Soft.Unordered(a, b) ? 8UL : 0UL)
                    | (Soft.IsFinite(a) ? 16UL : 0UL) | (Soft.IsNaN(a) ? 32UL : 0UL) | (Soft.IsInfinity(a) ? 64UL : 0UL) | (Soft.IsSubnormal(a) ? 128UL : 0UL) | (Soft.IsZero(a) ? 256UL : 0UL);
            default:
                return 0UL;
        }
    }

    internal static ulong Expected(int slot, ulong a, ulong b, ulong c) =>
        slot is 20 or 21 or 23 or 24 ? ExpectedSoft(slot, a, b) : (slot >= 26 ? 0UL : ExpectedHardware(slot, a, b, c));

    private static bool IsNaN(ulong v) => (v & 0x7FFFFFFFFFFFFFFFUL) > 0x7FF0000000000000UL;

    /// <summary>Compares one slot: 0 equal, 1 equal up to a NaN payload (the soft route must give the canonical NaN, the native route any NaN), 2 a mismatch. Slot 15 holds a float pattern, every other float-valued slot a double.</summary>
    internal static int ParityVerdict(int slot, ulong want, ulong got, bool native)
    {
        if (want == got)
            return 0;
        if (slot == 15)
        {
            var wantNan = (want & 0x7FFFFFFFUL) > 0x7F800000UL;
            var gotNan = (got & 0x7FFFFFFFUL) > 0x7F800000UL;
            return wantNan && gotNan && (native || got == Soft.CanonicalNaNSingle) ? 1 : 2;
        }

        if ((slot <= 14 || slot == 18) && IsNaN(want) && IsNaN(got) && (native || got == Soft.CanonicalNaN))
            return 1;
        return 2;
    }

    internal static (ulong[] A, ulong[] B, ulong[] C) ParityInputs()
    {
        var rng = new Random(20261201);
        var a = new ulong[ParityRows];
        var b = new ulong[ParityRows];
        var c = new ulong[ParityRows];
        for (var i = 0; i < ParityRows; i++)
        {
            a[i] = i < SoftDoubleProof.Edge.Length ? SoftDoubleProof.Edge[i] : SoftDoubleProof.Pattern(rng, rng.Next(SoftDoubleProof.ClassCount));
            b[i] = i % 7 == 0 ? a[i] ^ (ulong)(rng.NextInt64() & 7) : SoftDoubleProof.Pattern(rng, rng.Next(SoftDoubleProof.ClassCount));
            c[i] = SoftDoubleProof.Pattern(rng, rng.Next(SoftDoubleProof.ClassCount));
        }

        return (a, b, c);
    }

    private static IntPtr LoadModule(out string kernelSource)
    {
        kernelSource = MathBlockSoftDoubleTranspileTests.TranspileSoftDouble();
        var compile = typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
            .GetMethod("CompilePtxWithoutDevice", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public, [typeof(string), typeof(string), typeof(string)])!;
        var ptx = (byte[])compile.Invoke(null, [kernelSource, "mathblocks-soft-double.cu", "compute_86"])!;
        Driver.Initialize();
        Driver.Require(Driver.cuModuleLoadData(out var module, ptx), "cuModuleLoadData");
        return module;
    }

    private static void Launch(IntPtr module, string kernel, ulong[] pointers, int[] ints, int rows)
    {
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, kernel), "cuModuleGetFunction " + kernel);
        var count = pointers.Length + ints.Length;
        var table = Marshal.AllocHGlobal(count * IntPtr.Size);
        var blocks = new IntPtr[count];
        try
        {
            for (var i = 0; i < pointers.Length; i++)
            {
                var block = Marshal.AllocHGlobal(sizeof(ulong));
                Marshal.WriteInt64(block, (long)pointers[i]);
                blocks[i] = block;
                Marshal.WriteIntPtr(table, i * IntPtr.Size, block);
            }

            for (var i = 0; i < ints.Length; i++)
            {
                var block = Marshal.AllocHGlobal(sizeof(int));
                Marshal.WriteInt32(block, ints[i]);
                blocks[pointers.Length + i] = block;
                Marshal.WriteIntPtr(table, (pointers.Length + i) * IntPtr.Size, block);
            }

            Driver.Require(Driver.cuLaunchKernel(function, (uint)((rows + 255) / 256), 1, 1, 256, 1, 1, 0, IntPtr.Zero, table, IntPtr.Zero), "cuLaunchKernel " + kernel);
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize " + kernel);
        }
        finally
        {
            for (var i = 0; i < blocks.Length; i++)
            {
                if (blocks[i] != IntPtr.Zero)
                    Marshal.FreeHGlobal(blocks[i]);
            }

            Marshal.FreeHGlobal(table);
        }
    }

    private static ulong Upload(ulong[] data)
    {
        var bytes = new UIntPtr((uint)(data.Length * sizeof(ulong)));
        Driver.Require(Driver.cuMemAlloc(out var pointer, bytes), "cuMemAlloc");
        var handle = GCHandle.Alloc(data, GCHandleType.Pinned);
        try
        {
            Driver.Require(Driver.cuMemcpyHtoD(pointer, handle.AddrOfPinnedObject(), bytes), "cuMemcpyHtoD");
        }
        finally
        {
            handle.Free();
        }

        return pointer;
    }

    private static ulong Allocate(long bytes)
    {
        Driver.Require(Driver.cuMemAlloc(out var pointer, new UIntPtr((ulong)bytes)), "cuMemAlloc");
        return pointer;
    }

    private static ulong[] Download(ulong pointer, long count)
    {
        var data = new ulong[count];
        var handle = GCHandle.Alloc(data, GCHandleType.Pinned);
        try
        {
            Driver.Require(Driver.cuMemcpyDtoH(handle.AddrOfPinnedObject(), pointer, new UIntPtr((ulong)(count * sizeof(ulong)))), "cuMemcpyDtoH");
        }
        finally
        {
            handle.Free();
        }

        return data;
    }

    /// <summary>Verifies the soft route and the native fp64 route against the hardware double of the CoreCLR over 2^21 stratified rows: the soft route bit for bit, the native route up to the NaN payload.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void SoftAndNativeRoutesMatchTheHardwareDoubleOnTheDevice()
    {
        var module = LoadModule(out _);
        var (a, b, c) = ParityInputs();

        ulong pa = Upload(a), pb = Upload(b), pc = Upload(c), po = Allocate((long)ParityRows * SoftDoubleDeviceSource.ParitySlots * sizeof(ulong));
        var report = new StringBuilder();
        var failures = 0L;
        foreach (var (kernel, native) in new[] { ("soft_double_parity", false), ("native_double_parity", true) })
        {
            Launch(module, kernel, [pa, pb, pc, po], [ParityRows], ParityRows);
            var result = Download(po, (long)ParityRows * SoftDoubleDeviceSource.ParitySlots);
            var slots = native ? NativeSlots : Enumerable.Range(0, 26).ToArray();
            var mismatches = new long[SoftDoubleDeviceSource.ParitySlots];
            var nanOnly = new long[SoftDoubleDeviceSource.ParitySlots];
            for (var row = 0; row < ParityRows; row++)
            {
                foreach (var slot in slots)
                {
                    var want = Expected(slot, a[row], b[row], c[row]);
                    var got = result[((long)row * SoftDoubleDeviceSource.ParitySlots) + slot];
                    var verdict = ParityVerdict(slot, want, got, native);
                    if (verdict == 1)
                        nanOnly[slot]++;
                    else if (verdict == 2 && mismatches[slot]++ < 5)
                        report.Append(CultureInfo.InvariantCulture, $"  first mismatches {(native ? "native" : "soft")} slot={slot} row={row} a=0x{a[row]:X16} b=0x{b[row]:X16} c=0x{c[row]:X16} got=0x{got:X16} want=0x{want:X16}\n");
                }
            }

            foreach (var slot in slots)
            {
                failures += mismatches[slot];
                report.Append(CultureInfo.InvariantCulture, $"{(native ? "native" : "soft")} {SoftDoubleDeviceSource.ParityOperations[Math.Min(slot, SoftDoubleDeviceSource.ParityOperations.Length - 1)],-10} slot={slot,2} mismatches={mismatches[slot]} nan-payload-only={nanOnly[slot]}\n");
            }
        }

        var path = Environment.GetEnvironmentVariable("MATHBLOCKS_SOFTDOUBLE_DEVICE_TSV");
        if (!string.IsNullOrEmpty(path))
            File.AppendAllText(path, report.ToString());
        Assert.True(failures == 0, report.ToString());
    }

    /// <summary>Times each soft candidate and the native fp64 instruction as a dependent chain over 2^22 rows and writes the table (kernel, operation, route, best ms, million operations per second).</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void TimeTheSoftCandidatesAgainstTheNativeInstruction()
    {
        var module = LoadModule(out _);
        var rng = new Random(77);
        var a = new ulong[TimingRows];
        var b = new ulong[TimingRows];
        var c = new ulong[TimingRows];
        for (var i = 0; i < TimingRows; i++)
        {
            a[i] = SoftDoubleProof.Bits(1.0 + rng.NextDouble());
            b[i] = SoftDoubleProof.Bits(1.0 + (rng.NextDouble() * 1e-6));
            c[i] = SoftDoubleProof.Bits(rng.NextDouble() * 1e-6);
        }

        ulong pa = Upload(a), pb = Upload(b), pc = Upload(c), po = Allocate((long)TimingRows * sizeof(ulong));
        var table = new StringBuilder("kernel\toperation\troute\treps\tbest_ms\tmillion_ops_per_s\n");
        foreach (var (kernel, operation, native) in SoftDoubleDeviceSource.Benchmarks)
        {
            var reps = operation.StartsWith("div", StringComparison.Ordinal) || operation.StartsWith("sqrt", StringComparison.Ordinal) ? 8 : 32;
            var best = double.MaxValue;
            for (var attempt = 0; attempt < 6; attempt++)
            {
                var clock = Stopwatch.StartNew();
                Launch(module, kernel, [pa, pb, pc, po], [TimingRows, reps], TimingRows);
                var ms = clock.Elapsed.TotalMilliseconds;
                if (attempt > 0)
                    best = Math.Min(best, ms);
            }

            table.Append(CultureInfo.InvariantCulture, $"{kernel}\t{operation}\t{(native ? "native" : "soft")}\t{reps}\t{best:F3}\t{TimingRows * (double)reps / best / 1000.0:F1}\n");
        }

        var path = Environment.GetEnvironmentVariable("MATHBLOCKS_SOFTDOUBLE_DEVICE_TSV");
        if (!string.IsNullOrEmpty(path))
            File.AppendAllText(path, table.ToString());
        Assert.Contains("bench_soft_add", table.ToString(), StringComparison.Ordinal);
    }
}
