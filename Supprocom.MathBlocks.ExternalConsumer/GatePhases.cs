using System.Diagnostics;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;

namespace Supprocom.MathBlocks.ExternalConsumer;

// The three phases of the gate. Prepare builds every case and compiles the kernel and needs no CUDA device; Run is the only phase that
// touches the device (upload, launch, download per chunk); Compare reads the downloaded arenas and needs no device either.
internal static class GatePhases
{
    private const string KernelName = "external_operation_contract";
    private const long MaximumCaseBytes = 256L * 1024 * 1024;

    public static void Say(string text) => Console.Out.WriteLine(text);

    public static IReadOnlyList<MathBlockCudaOperationContract> Contracts(GateOptions options)
    {
        var all = MathBlockCudaDeviceModule.Operations;
        const string drop = "drop-operation=";
        if (options.Inject is { } injection && injection.StartsWith(drop, StringComparison.Ordinal))
        {
            var identity = injection[drop.Length..];
            Say($"INJECTED FAULT: the CUDA side of the gate does not see '{identity}'.");
            return [.. all.Where(item => !string.Equals(item.Identity, identity, StringComparison.Ordinal))];
        }
        return all;
    }

    // NVRTC ignores source line endings; this is not a fingerprinted fixture.
#pragma warning disable MA0136
    public static string CreateKernelSource() => $$"""
        struct ExternalOperationDescriptor
        {
            int stage_count;
            int family[2];
            int opcode[2];
            int input_count[2];
            int output_slot[2];
            int input_slots[{{2 * GateLayout.MaximumArity}}];
        };

        extern "C" __global__ void {{KernelName}}(
            const ExternalOperationDescriptor* operations,
            int operation_count,
            MathBlockSlot* slots)
        {
            int ordinal = (int)blockIdx.x;
            if (ordinal >= operation_count)
                return;
            ExternalOperationDescriptor operation = operations[ordinal];
            for (int stage = 0; stage < operation.stage_count; ++stage)
            {
                const MathBlockSlot* inputs[{{GateLayout.MaximumArity}}];
                for (int index = 0; index < operation.input_count[stage]; ++index)
                    inputs[index] = &slots[operation.input_slots[stage * {{GateLayout.MaximumArity}} + index]];
                mathblocks_operation_dispatch(
                    operation.family[stage],
                    operation.opcode[stage],
                    inputs,
                    operation.input_count[stage],
                    &slots[operation.output_slot[stage]]);
            }
        }
        """;
#pragma warning restore MA0136

    public static Prepared Prepare(GateOptions options)
    {
        var timer = Stopwatch.StartNew();
        var contracts = MathBlockCudaDeviceModule.Operations;
        var cases = GateGenerator.Build(options.Seed, contracts, options.Only);
        foreach (var item in cases.Where(candidate => candidate.Launchable))
        {
            var bytes = GateLayout.TryEstimate(item);
            if (bytes < 0 || bytes > MaximumCaseBytes)
            {
                item.PlanError = $"TooLarge: the plan needs {(bytes < 0 ? "more than 2 GiB" : $"{bytes} bytes")} of arena for one case; the gate allocates at most {MaximumCaseBytes} bytes per case";
            }
        }
        var chunks = GateLayout.Plan(
            cases.Where(item => item.Launchable).Skip(options.FirstCase).Take((int)Math.Clamp((long)options.LastCase - options.FirstCase + 1, 0, int.MaxValue)),
            options.ChunkBytes,
            options.ChunkCases,
            0);
        var next = new int[3];
        foreach (var chunk in chunks)
            Subdivide(chunk, options, next);
        var text = new StringBuilder();
        foreach (var item in cases)
            text.Append(item.Group).Append('|').Append(item.Identity).Append('|').Append(item.Label).Append('\n');
        foreach (var chunk in chunks)
            text.Append(CultureInfo.InvariantCulture, $"{chunk.Id}:{chunk.ArenaBytes}:{chunk.Cases.Length}\n");
        var fingerprint = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(text.ToString())));
        Say($"prepare: {cases.Length} cases built, {cases.Count(item => item.Launchable)} launchable in {chunks.Length} chunks, " +
            $"seed {options.Seed}, {timer.Elapsed.TotalSeconds:F1} s (CoreCLR evaluation and planning, no device)");
        return new Prepared(contracts, cases, chunks, fingerprint);
    }

    // Level 1 holds the cases of a level-0 chunk in launches of 25, level 2 one case per launch; ids count per level.
    private static void Subdivide(Chunk chunk, GateOptions options, int[] next)
    {
        chunk.Id = next[chunk.Level]++;
        if (chunk.Level == 2)
            return;
        chunk.Children = GateLayout.Plan(chunk.Cases.Select(placed => placed.Case), options.ChunkBytes, chunk.Level == 0 ? 25 : 1, chunk.Level + 1);
        foreach (var child in chunk.Children)
            Subdivide(child, options, next);
    }

    private static IEnumerable<Chunk> Walk(IEnumerable<Chunk> chunks) =>
        chunks.SelectMany(chunk => new[] { chunk }.Concat(Walk(chunk.Children)));

    public static unsafe void WriteWork(GateOptions options, Prepared prepared, string architecture)
    {
        var timer = Stopwatch.StartNew();
        Directory.CreateDirectory(options.WorkDirectory);
        var ptx = options.PtxFile is { } reused
            ? File.ReadAllBytes(reused)
            : GateNvrtc.CompilePtx(MathBlockCudaDeviceModule.ComposeSource(CreateKernelSource()), "mathblocks-external-consumer.cu", architecture);
        File.WriteAllBytes(Path.Combine(options.WorkDirectory, "gate.ptx"), ptx);
        var manifest = new List<string>
        {
            $"fingerprint {prepared.Fingerprint}",
            $"architecture {architecture}",
            $"abi {MathBlockCudaDeviceModule.AbiFingerprint}"
        };
        foreach (var chunk in Walk(prepared.Chunks).ToArray())
        {
            var arena = Marshal.AllocHGlobal(chunk.ArenaBytes);
            try
            {
                GateLayout.Write(arena, chunk);
                File.WriteAllBytes(
                    Path.Combine(options.WorkDirectory, $"{chunk.Name}.in"),
                    new ReadOnlySpan<byte>((void*)arena, chunk.ArenaBytes));
            }
            finally
            {
                Marshal.FreeHGlobal(arena);
            }
            manifest.Add(string.Create(
                CultureInfo.InvariantCulture,
                $"chunk {chunk.Level} {chunk.Id} {chunk.ArenaBytes} {chunk.Cases.Length} {chunk.SlotBase} {chunk.SlotCount} {string.Join(',', chunk.Children.Select(child => child.Id))}"));
        }
        File.WriteAllLines(Path.Combine(options.WorkDirectory, "manifest.txt"), manifest);
        File.WriteAllLines(
            Path.Combine(options.WorkDirectory, "cases.txt"),
 prepared.Chunks.SelectMany(chunk => chunk.Cases.Select(placed => $"chunk {chunk.Id} | {placed.Case.Group} | {placed.Case.Identity} | {placed.Case.Label}")));
        Say($"prepare: kernel compiled for {architecture} with {MathBlockCudaNvrtcLibrary.Current}; arenas and manifest written to " +
            $"{options.WorkDirectory}, {timer.Elapsed.TotalSeconds:F1} s");
    }

    private sealed record ManifestEntry(int Level, int Id, int ArenaBytes, int Cases, int SlotBase, int SlotCount, int[] Children);

    private static Dictionary<(int Level, int Id), ManifestEntry> ReadManifest(GateOptions options) =>
        File.ReadAllLines(Path.Combine(options.WorkDirectory, "manifest.txt"))
            .Where(line => line.StartsWith("chunk ", StringComparison.Ordinal))
            .Select(line => line.Split(' '))
            .Select(part => new ManifestEntry(
                int.Parse(part[1], CultureInfo.InvariantCulture),
                int.Parse(part[2], CultureInfo.InvariantCulture),
                int.Parse(part[3], CultureInfo.InvariantCulture),
                int.Parse(part[4], CultureInfo.InvariantCulture),
                int.Parse(part[5], CultureInfo.InvariantCulture),
                int.Parse(part[6], CultureInfo.InvariantCulture),
                part.Length > 7 && part[7].Length > 0 ? [.. part[7].Split(',').Select(id => int.Parse(id, CultureInfo.InvariantCulture))] : []))
            .ToDictionary(entry => (entry.Level, entry.Id));

    // The device phase: no case building, no CoreCLR evaluation, no compile. Every launch runs in a child process, because an illegal
    // address ends the CUDA context of the process that hits it; a launch that fails is run again as its smaller children, down to one case.
    public static void RunDevice(GateOptions options)
    {
        var entries = ReadManifest(options);
        var total = Stopwatch.StartNew();
        var state = new RunState();
        foreach (var entry in entries.Values.Where(item => item.Level == 0).OrderBy(item => item.Id))
            RunWithFallback(options, entries, entry, state);
        Say($"run: {state.Launches} launches in child processes, {state.Failed.Count} cases or launches failed, device time {state.DeviceMilliseconds:F1} ms in launches " +
            $"(longest {state.Longest:F1} ms), {total.Elapsed.TotalSeconds:F1} s in all");
        foreach (var failure in state.Failed.ToArray())
            Say($"run: LAUNCH FAILED {failure}");
    }

    private sealed class RunState
    {
        public int Launches { get; set; }
        public double DeviceMilliseconds { get; set; }
        public double Longest { get; set; }
        public List<string> Failed { get; } = [];
    }

    private static void RunWithFallback(GateOptions options, Dictionary<(int Level, int Id), ManifestEntry> entries, ManifestEntry entry, RunState state)
    {
        var name = $"L{entry.Level}-{entry.Id:D5}";
        if (File.Exists(Path.Combine(options.WorkDirectory, $"{name}.out")))
            return;
        var start = new ProcessStartInfo(Environment.ProcessPath!)
        {
            UseShellExecute = false,
            RedirectStandardOutput = true,
            RedirectStandardError = true
        };
        foreach (var argument in new[] { Environment.GetCommandLineArgs()[0], "run-chunk", "--level", entry.Level.ToString(CultureInfo.InvariantCulture),
                     "--only-chunk", entry.Id.ToString(CultureInfo.InvariantCulture), "--work", options.WorkDirectory })
            start.ArgumentList.Add(argument);
        using var child = Process.Start(start)!;
        // A launch that does not finish is a failure too: the child is stopped (it is our own process) and the launch is split.
        var finished = child.WaitForExit(TimeSpan.FromSeconds(options.LaunchSeconds));
        if (!finished)
            child.Kill(entireProcessTree: true);
        var output = finished ? child.StandardOutput.ReadToEnd() : string.Empty;
        var errorText = finished ? child.StandardError.ReadToEnd() : $"Timeout: the launch did not finish in {options.LaunchSeconds} s";
        state.Launches++;
        if (finished && child.ExitCode == 0)
        {
            var line = output.Split('\n').FirstOrDefault(text => text.StartsWith("launch-ms ", StringComparison.Ordinal));
            if (line is not null && double.TryParse(line["launch-ms ".Length..], NumberStyles.Float, CultureInfo.InvariantCulture, out var milliseconds))
            {
                state.DeviceMilliseconds += milliseconds;
                state.Longest = Math.Max(state.Longest, milliseconds);
            }
            return;
        }
        var reason = errorText.Split('\n').FirstOrDefault(text => text.Contains("Exception", StringComparison.Ordinal) || text.StartsWith("Timeout", StringComparison.Ordinal))?.Trim() ?? (finished ? $"exit code {child.ExitCode}" : errorText);
        if (entry.Children.Length == 0)
        {
            File.WriteAllText(Path.Combine(options.WorkDirectory, $"{name}.failed"), reason);
            state.Failed.Add($"{name} ({entry.Cases} case): {reason}");
            return;
        }
        Say($"run: launch {name} ({entry.Cases} cases) failed: {reason}; running its {entry.Children.Length} smaller launches");
        File.WriteAllText(Path.Combine(options.WorkDirectory, $"{name}.failed"), reason);
        foreach (var childId in entry.Children)
            RunWithFallback(options, entries, entries[(entry.Level + 1, childId)], state);
    }

    // The child process: one launch of one chunk.
    public static unsafe void RunOneChunk(GateOptions options)
    {
        var entry = ReadManifest(options)[(options.Level, options.OnlyChunk!.Value)];
        var architecture = File.ReadAllLines(Path.Combine(options.WorkDirectory, "manifest.txt"))
            .First(line => line.StartsWith("architecture ", StringComparison.Ordinal))["architecture ".Length..];
        var deviceArchitecture = GateDriver.Initialize();
        if (!string.Equals(architecture, deviceArchitecture, StringComparison.Ordinal))
            throw new InvalidOperationException($"The kernel was compiled for {architecture}; the device is {deviceArchitecture}.");
        var module = IntPtr.Zero;
        var stream = IntPtr.Zero;
        try
        {
            GateDriver.Require(GateDriver.cuModuleLoadData(out module, File.ReadAllBytes(Path.Combine(options.WorkDirectory, "gate.ptx"))), "cuModuleLoadData");
            GateDriver.Require(GateDriver.cuModuleGetFunction(out var function, module, KernelName), "cuModuleGetFunction");
            GateDriver.Require(GateDriver.cuStreamCreate(out stream, 1), "cuStreamCreate");
            var elapsed = RunChunk(options, function, stream, entry);
            Say(string.Create(CultureInfo.InvariantCulture, $"launch-ms {elapsed:F3}"));
        }
        finally
        {
            if (stream != IntPtr.Zero)
                _ = GateDriver.cuStreamDestroy(stream);
            if (module != IntPtr.Zero)
                _ = GateDriver.cuModuleUnload(module);
        }
    }

    private static unsafe double RunChunk(GateOptions options, IntPtr function, IntPtr stream, ManifestEntry entry)
    {
        var chunk = new Chunk { Id = entry.Id, Level = entry.Level, ArenaBytes = entry.ArenaBytes, SlotBase = entry.SlotBase, SlotCount = entry.SlotCount };
        var blocks = entry.Cases;
        var bytes = new UIntPtr(checked((uint)chunk.ArenaBytes));
        var host = Marshal.AllocHGlobal(chunk.ArenaBytes);
        var device = 0ul;
        var values = Array.Empty<IntPtr>();
        var pointers = IntPtr.Zero;
        try
        {
            var image = File.ReadAllBytes(Path.Combine(options.WorkDirectory, $"{chunk.Name}.in"));
            image.CopyTo(new Span<byte>((void*)host, chunk.ArenaBytes));
            GateDriver.Require(GateDriver.cuMemAlloc(out device, bytes), "cuMemAlloc");
            GateLayout.Relocate(host, chunk, device);
            GateDriver.Require(GateDriver.cuMemcpyHtoD(device, host, bytes), "cuMemcpyHtoD");
            (pointers, values) = CreateKernelArguments(device, blocks, checked(device + (ulong)chunk.SlotBase));
            var timer = Stopwatch.StartNew();
            GateDriver.Require(
                GateDriver.cuLaunchKernel(
                    function, (uint)blocks, 1, 1, (uint)MathBlockCudaDeviceModule.DispatcherBlockSize, 1, 1, 0, stream, pointers, IntPtr.Zero),
                "cuLaunchKernel");
            GateDriver.Require(GateDriver.cuStreamSynchronize(stream), "cuStreamSynchronize");
            var elapsed = timer.Elapsed.TotalMilliseconds;
            GateDriver.Require(GateDriver.cuMemcpyDtoH(host, device, bytes), "cuMemcpyDtoH");
            File.WriteAllBytes(
                Path.Combine(options.WorkDirectory, $"{chunk.Name}.out"),
                new ReadOnlySpan<byte>((void*)host, chunk.ArenaBytes));
            return elapsed;
        }
        finally
        {
            foreach (var value in values)
                Marshal.FreeHGlobal(value);
            if (pointers != IntPtr.Zero)
                Marshal.FreeHGlobal(pointers);
            if (device != 0ul)
                _ = GateDriver.cuMemFree(device);
            Marshal.FreeHGlobal(host);
        }
    }

    private static (IntPtr PointerArray, IntPtr[] Values) CreateKernelArguments(ulong operations, int operationCount, ulong slots)
    {
        var values = new[] { AllocateUInt64(operations), AllocateInt32(operationCount), AllocateUInt64(slots) };
        var pointers = Marshal.AllocHGlobal(checked(values.Length * IntPtr.Size));
        for (var index = 0; index < values.Length; index++)
            Marshal.WriteIntPtr(pointers, index * IntPtr.Size, values[index]);
        return (pointers, values);
    }

    private static IntPtr AllocateUInt64(ulong value)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(ulong));
        Marshal.WriteInt64(pointer, unchecked((long)value));
        return pointer;
    }

    private static IntPtr AllocateInt32(int value)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(int));
        Marshal.WriteInt32(pointer, value);
        return pointer;
    }

    // Reads the arena a chunk's launch downloaded; the case's output is read through the codec, as a consumer would. A launch that failed
    // is replaced by its smaller launches; a case whose own launch failed gets the failure as its result.
    public static Dictionary<GateCase, CudaOutcome> ReadResults(GateOptions options, Prepared prepared)
    {
        var results = new Dictionary<GateCase, CudaOutcome>();
        var manifest = File.ReadAllLines(Path.Combine(options.WorkDirectory, "manifest.txt"));
        var stored = manifest.First(line => line.StartsWith("fingerprint ", StringComparison.Ordinal))["fingerprint ".Length..];
        if (!string.Equals(stored, prepared.Fingerprint, StringComparison.Ordinal))
            throw new InvalidOperationException("The cases rebuilt for the comparison differ from the cases that were run (different seed, filter or package).");
        var flipped = new bool[1];
        foreach (var chunk in prepared.Chunks)
            ReadChunk(options, chunk, results, flipped);
        return results;
    }

    private static unsafe void ReadChunk(GateOptions options, Chunk chunk, Dictionary<GateCase, CudaOutcome> results, bool[] flipped)
    {
        var path = Path.Combine(options.WorkDirectory, $"{chunk.Name}.out");
        if (!File.Exists(path))
        {
            var failure = Path.Combine(options.WorkDirectory, $"{chunk.Name}.failed");
            if (chunk.Children.Length > 0 && File.Exists(failure))
            {
                foreach (var child in chunk.Children)
                    ReadChunk(options, child, results, flipped);
                return;
            }
            var reason = File.Exists(failure) ? File.ReadAllText(failure) : "the launch was not run";
            foreach (var placed in chunk.Cases)
                results[placed.Case] = new CudaOutcome(default, $"CUDA launch of this case failed: {reason}");
            return;
        }
        var arena = Marshal.AllocHGlobal(chunk.ArenaBytes);
        try
        {
            File.ReadAllBytes(path).CopyTo(new Span<byte>((void*)arena, chunk.ArenaBytes));
            foreach (var placed in chunk.Cases)
            {
                if (!flipped[0] && string.Equals(options.Inject, "flip-bit", StringComparison.Ordinal) && TryFlipBit(arena, chunk, placed))
                {
                    flipped[0] = true;
                    Say($"INJECTED FAULT: bit 0 of the first stored result of '{placed.Case.Identity}' ({placed.Case.Label}) was flipped after the download.");
                }
                results[placed.Case] = Read(arena, chunk, placed);
            }
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }

    private static unsafe bool TryFlipBit(IntPtr arena, Chunk chunk, PlacedCase placed)
    {
        var slot = GateLayout.SlotOffset(chunk, placed.FinalSlot);
        var header = (MathBlockCudaSlotDescriptor*)((byte*)arena + slot);
        if (header->Valid == 0)
            return false;
        var kind = placed.Case.FinalPlan.OutputType.Kind;
        if (kind == MathBlockValueKind.Scalar)
        {
            *(int*)((byte*)arena + slot + MathBlockCudaSlotLayout.ScalarValueOffset) ^= 1;
            return true;
        }
        if (kind == MathBlockValueKind.Vector && header->Count > 0)
        {
            *(int*)((byte*)arena + placed.FinalPayload) ^= 1;
            return true;
        }
        return false;
    }

    private static unsafe CudaOutcome Read(IntPtr arena, Chunk chunk, PlacedCase placed)
    {
        var slot = GateLayout.SlotOffset(chunk, placed.FinalSlot);
        try
        {
            return new CudaOutcome(
                MathBlockCudaValueCodec.ReadValue(arena, slot, placed.FinalPayload, placed.Case.FinalPlan.OutputType),
                null);
        }
        // A result the codec cannot read (a count above the capacity, a nonfinite element) is a result CUDA produced; it is recorded.
#pragma warning disable CA1031
        catch (Exception exception)
#pragma warning restore CA1031
        {
            var header = *(MathBlockCudaSlotDescriptor*)((byte*)arena + slot);
            return new CudaOutcome(
                default,
                $"{exception.GetType().Name}: {exception.Message} (slot valid {header.Valid}, count {header.Count}, capacity {header.Capacity})");
        }
    }
}
