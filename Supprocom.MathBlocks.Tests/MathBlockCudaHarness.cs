using System.Collections.Concurrent;
using System.Diagnostics;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Runs a program on the card with what a customer has: <see cref="MathBlockCudaOperationContract.PlanCUDA(IReadOnlyList{MathBlockValue}, MathBlockDomainOptions, int)"/>
/// plans every operation node, <see cref="MathBlockCudaValueCodec"/> writes and reads the slots, and one kernel compiled after
/// <see cref="MathBlockCudaDeviceModule.ComposeSource(string, MathBlockDomainOptions)"/> calls <c>mathblocks_operation_dispatch</c> for each node in
/// order, in one block. A program is data for that kernel, so it is compiled once per set of domain options.
/// </summary>
internal static class MathBlockCudaHarness
{
    internal const string KernelName = "mathblocks_test_program";

    // A step of the kernel: family, opcode, input count, output slot, then the input slots.
    internal const int MaximumInputs = 16;

    private const int Alignment = 16;

    private const byte GuardPattern = 0xA5;

    // What the arena holds where nothing is written, so that a kernel that reads memory it should not shows it in its results.
    private const byte UnwrittenPattern = 0xFF;

    // NVRTC ignores source line endings; this is not a fingerprinted fixture.
#pragma warning disable MA0136
    internal const string KernelSource = """
        extern "C" __global__ void mathblocks_test_program(MathBlockSlot* slots, const int* steps, int step_count)
        {
            for (int step = 0; step < step_count; ++step)
            {
                const int family = steps[0];
                const int opcode = steps[1];
                const int input_count = steps[2];
                const int output_slot = steps[3];
                const MathBlockSlot* inputs[16];
                for (int index = 0; index < input_count; ++index)
                    inputs[index] = &slots[steps[4 + index]];
                mathblocks_operation_dispatch(family, opcode, inputs, input_count, &slots[output_slot]);
                __syncthreads();
                steps += 4 + input_count;
            }
        }

        // Phase 1 of every window operation of a program, one block each.
        extern "C" __global__ void mathblocks_test_window_header(MathBlockSlot* slots, const int* steps, int blocks)
        {
            for (int window = 0; window < (int)blockIdx.x; ++window)
                steps += 4 + steps[2];
            const MathBlockSlot* inputs[16];
            for (int index = 0; index < steps[2]; ++index)
                inputs[index] = &slots[steps[4 + index]];
            mathblocks_window_run(steps[1], inputs, steps[2], &slots[steps[3]], 0, blocks, 1);
        }

        // Phase 2 of every window operation of a program, blocks blocks each.
        extern "C" __global__ void mathblocks_test_window_rows(MathBlockSlot* slots, const int* steps, int blocks)
        {
            for (int window = 0; window < (int)blockIdx.x / blocks; ++window)
                steps += 4 + steps[2];
            const MathBlockSlot* inputs[16];
            for (int index = 0; index < steps[2]; ++index)
                inputs[index] = &slots[steps[4 + index]];
            mathblocks_window_run(steps[1], inputs, steps[2], &slots[steps[3]], (int)blockIdx.x % blocks, blocks, 2);
        }
        """;
#pragma warning restore MA0136

    // One loaded module per device source; the process releases them when it ends.
    private static readonly ConcurrentDictionary<string, Lazy<(IntPtr Module, IntPtr Function)>> Modules = new(StringComparer.Ordinal);

    private const string WindowHeaderKernelName = "mathblocks_test_window_header";

    private const string WindowRowsKernelName = "mathblocks_test_window_rows";

    // CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT
    private const int MultiprocessorCount = 16;

    /// <summary>The blocks of the rows of a window operation that device 0 runs at once. Needs a device.</summary>
    internal static int WindowBlocksAtOnce()
    {
        var (module, _) = Load(MathBlockDomainOptions.Default);
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, WindowRowsKernelName), "cuModuleGetFunction");
        Driver.Require(
            Driver.cuOccupancyMaxActiveBlocksPerMultiprocessor(
                out var blocks, function, MathBlockCudaDeviceModule.DispatcherBlockSize, UIntPtr.Zero),
            "cuOccupancyMaxActiveBlocksPerMultiprocessor");
        Driver.Require(Driver.cuDeviceGet(out var device, 0), "cuDeviceGet");
        Driver.Require(Driver.cuDeviceGetAttribute(out var multiprocessors, MultiprocessorCount, device), "cuDeviceGetAttribute");
        return blocks * multiprocessors;
    }

    /// <summary>Runs the program and returns its outputs. Needs a device.</summary>
    internal static IReadOnlyDictionary<string, MathBlockValue> Execute(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> inputs,
        MathBlockDomainOptions? domainOptions = null) =>
        Run(program, inputs, domainOptions).Outputs;

    /// <summary>Runs the program. Needs a device.</summary>
    /// <param name="program">The program.</param>
    /// <param name="inputs">The inputs by name.</param>
    /// <param name="domainOptions">The domain options the device source is compiled with (null for the defaults).</param>
    /// <param name="blockSize">The threads of the one block that runs the program.</param>
    /// <param name="scratchGuardBytes">Bytes of a fixed pattern right behind each node's planned scratch; the result names the nodes whose pattern changed.</param>
    /// <param name="scratchShortBytes">Bytes taken off the scratch size each operation's slot holds; the memory itself keeps the planned size.</param>
    /// <param name="scratchPlanInputs">
    /// Inputs whose plan gives the scratch size each operation's slot holds, and where its guard starts, in place of the plan of
    /// <paramref name="inputs"/>: what a consumer does who keeps the plan of smaller inputs. Everything else is planned for <paramref name="inputs"/>.
    /// </param>
    /// <param name="launches">How often the kernel is launched on the same arena; <see cref="MathBlockCudaHarnessResult.KernelTime"/> is the fastest.</param>
    /// <param name="planInputs">When non-null, plans every slot, payload, and scratch from these inputs while launching with <paramref name="inputs"/>.</param>
    /// <param name="editArena">Changes the host copy of the arena after it is written and before it is uploaded.</param>
    /// <param name="relaunchInputs">When non-null, writes these inputs into the arena the launches left, slots as they are, and launches once more.</param>
    /// <param name="readRefusalsAsInvalid">Reads a slot refused for too little working memory as an invalid value, in place of the exception, so the other outputs can be read.</param>
    /// <param name="whileLoaded">Is called after the run, while the arena is still on the card, with the result and one launch of the kernel.</param>
    /// <param name="window">
    /// When non-null, every operation of the program is a window operation on inputs of the program, and one launch is the two kernels that call
    /// <c>mathblocks_window_run</c> over these blocks, in place of the kernel that calls the dispatcher.
    /// </param>
    internal static MathBlockCudaHarnessResult Run(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> inputs,
        MathBlockDomainOptions? domainOptions = null,
        int blockSize = MathBlockCudaDeviceModule.DispatcherBlockSize,
        int scratchGuardBytes = 0,
        int scratchShortBytes = 0,
        IReadOnlyDictionary<string, MathBlockValue>? scratchPlanInputs = null,
        int launches = 1,
        IReadOnlyDictionary<string, MathBlockValue>? planInputs = null,
        Action<IntPtr, Layout>? editArena = null,
        IReadOnlyDictionary<string, MathBlockValue>? relaunchInputs = null,
        bool readRefusalsAsInvalid = false,
        Action<MathBlockCudaHarnessResult, Action>? whileLoaded = null,
        MathBlockCudaWindowBlocks? window = null)
    {
        domainOptions ??= MathBlockDomainOptions.Default;
        var layout = Plan(program, planInputs ?? inputs, domainOptions, blockSize, scratchGuardBytes, inputs, window?.Scratch ?? 1);
        if (scratchPlanInputs is not null)
            layout = layout with { ScratchBytes = Plan(program, scratchPlanInputs, domainOptions, blockSize).ScratchBytes };
        var (module, function) = Load(domainOptions);
        return Launch(program, inputs, InternalPrecisionReflection.GetPrecision(domainOptions), blockSize, scratchGuardBytes, scratchShortBytes, launches, editArena, relaunchInputs, readRefusalsAsInvalid, whileLoaded, layout, module, function, window);
    }

    /// <summary>Where every slot, payload and scratch of a program lies in one arena, and the steps of the kernel. Needs no device.</summary>
    internal sealed record Layout(
        MathBlockType[] Types,
        int[] Capacities,
        int[] PayloadOffsets,
        int[] ScratchOffsets,
        int[] ScratchBytes,
        int[] Steps,
        int StepCount,
        int DataBytes,
        int ArenaBytes);

    /// <summary>
    /// Plans every node. The prototype of an intermediate value is its CoreCLR result, or zeros of its planned shape when that result is invalid;
    /// only sizes come from it, never a value the card computes with. The slot and payload of a program input also hold its value in
    /// <paramref name="launchInputs"/> when that is larger.
    /// </summary>
    internal static Layout Plan(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> inputs,
        MathBlockDomainOptions domainOptions,
        int blockSize,
        int scratchGuardBytes = 0,
        IReadOnlyDictionary<string, MathBlockValue>? launchInputs = null,
        int scratchBlocks = 1)
    {
        var nodes = program.PlanNodes;
        var precision = InternalPrecisionReflection.GetPrecision(domainOptions);
        var prototypes = new MathBlockValue[nodes.Count];
        var types = new MathBlockType[nodes.Count];
        var capacities = new int[nodes.Count];
        var scratchBytes = new int[nodes.Count];
        var steps = new List<int>();
        var stepCount = 0;
        foreach (var node in nodes)
        {
            if (node.Kind == MathBlockProgramNodeKind.Operation)
            {
                var contract = MathBlockCudaDeviceModule.GetOperation(node.OperationIdentity!);
                var arguments = node.Inputs.Select(input => prototypes[input]).ToArray();
                var planned = arguments
                    .Select((value, index) => value.IsValid
                        ? value
                        : Zeros(types[node.Inputs[index]], capacities[node.Inputs[index]], precision))
                    .ToArray();
                var plan = contract.PlanCUDA(planned, domainOptions, blockSize);
                types[node.Index] = new MathBlockType(plan.OutputType.Kind, plan.OutputType.Unit, plan.OutputRows, plan.OutputColumns);
                capacities[node.Index] = plan.OutputCapacity;
                scratchBytes[node.Index] = checked(plan.ScratchBytes * scratchBlocks);
                prototypes[node.Index] = contract.EvaluateCoreCLR(arguments, domainOptions);
                steps.Add((int)contract.Family);
                steps.Add(contract.Opcode);
                steps.Add(node.Inputs.Count);
                steps.Add(node.Index);
                steps.AddRange(node.Inputs);
                stepCount++;
            }
            else
            {
                var value = node.Kind == MathBlockProgramNodeKind.Constant ? node.Value : inputs[node.Name!];
                prototypes[node.Index] = value;
                types[node.Index] = value.Type;
                capacities[node.Index] = value.IsValid ? MathBlockCudaValueCodec.GetElementCount(value) : 0;
            }
        }

        foreach (var node in nodes)
        {
            if (node.Kind == MathBlockProgramNodeKind.Input && launchInputs is not null && launchInputs[node.Name!] is { IsValid: true } launched)
                capacities[node.Index] = Math.Max(capacities[node.Index], MathBlockCudaValueCodec.GetElementCount(launched));
        }

        // The slots, then the payloads, then the scratch, which is not copied back.
        var cursor = Align(checked(nodes.Count * MathBlockCudaSlotLayout.Size));
        var payloadOffsets = new int[nodes.Count];
        for (var index = 0; index < nodes.Count; index++)
            payloadOffsets[index] = Allocate(ref cursor, InternalPrecisionReflection.GetPayloadByteCount(types[index].Kind, capacities[index], precision));
        var dataBytes = Align(cursor);
        cursor = dataBytes;
        var scratchOffsets = new int[nodes.Count];
        for (var index = 0; index < nodes.Count; index++)
        {
            scratchOffsets[index] = Allocate(ref cursor, scratchBytes[index]);
            if (scratchBytes[index] > 0)
                cursor = checked(cursor + scratchGuardBytes);
        }
        return new Layout(types, capacities, payloadOffsets, scratchOffsets, scratchBytes, [.. steps], stepCount, dataBytes, Align(cursor));
    }

    // A value of the planned shape, for the plan of a consumer of an invalid value.
    private static MathBlockValue Zeros(MathBlockType type, int capacity, object precision)
    {
        var doubles = precision.Equals(InternalPrecisionReflection.DoublePrecision);
        var length = type.Rows > 0 ? type.Rows : capacity;
        return type.Kind switch
        {
            MathBlockValueKind.Scalar => doubles ? InternalPrecisionReflection.DoubleScalar(0d, type.Unit) : MathBlockValue.Scalar(0f, type.Unit),
            MathBlockValueKind.Boolean => MathBlockValue.Boolean(false),
            MathBlockValueKind.Complex => MathBlockValue.Complex(default, type.Unit),
            MathBlockValueKind.Vector => doubles
                ? InternalPrecisionReflection.DoubleVector(new double[length], type.Unit)
                : MathBlockValue.Vector(new float[length], type.Unit),
            MathBlockValueKind.BooleanVector => MathBlockValue.BooleanVector(new bool[length]),
            MathBlockValueKind.Matrix => doubles
                ? InternalPrecisionReflection.DoubleMatrixValue(InternalPrecisionReflection.CreateDoubleMatrix(type.Rows, type.Columns, new double[checked(type.Rows * type.Columns)]), type.Unit)
                : MathBlockValue.Matrix(new MathBlockMatrix(type.Rows, type.Columns, new float[checked(type.Rows * type.Columns)]), type.Unit),
            MathBlockValueKind.ComplexVector => MathBlockValue.ComplexVector(new Complex[length], type.Unit),
            MathBlockValueKind.ComplexMatrix => MathBlockValue.ComplexMatrix(
                new MathBlockComplexMatrix(type.Rows, type.Columns, new Complex[checked(type.Rows * type.Columns)]), type.Unit),
            _ => throw new NotSupportedException($"The harness has no prototype for an invalid '{type.Kind}' value.")
        };
    }

    private static (IntPtr Module, IntPtr Function) Load(MathBlockDomainOptions domainOptions)
    {
        Driver.Initialize();
        return Modules.GetOrAdd(
            MathBlockCudaDeviceModule.GetSourceFingerprint(domainOptions),
            static (_, options) => new Lazy<(IntPtr Module, IntPtr Function)>(() =>
            {
                var ptx = MathBlockCudaTestPtx.Compile(KernelSource, "mathblocks-test-program.cu", options);
                Driver.Require(Driver.cuModuleLoadData(out var module, ptx), "cuModuleLoadData");
                Driver.Require(Driver.cuModuleGetFunction(out var function, module, KernelName), "cuModuleGetFunction");
                return (module, function);
            }),
            domainOptions).Value;
    }

    private static MathBlockCudaHarnessResult Launch(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> inputs,
        object precision,
        int blockSize,
        int scratchGuardBytes,
        int scratchShortBytes,
        int launches,
        Action<IntPtr, Layout>? editArena,
        IReadOnlyDictionary<string, MathBlockValue>? relaunchInputs,
        bool readRefusalsAsInvalid,
        Action<MathBlockCudaHarnessResult, Action>? whileLoaded,
        Layout layout,
        IntPtr module,
        IntPtr function,
        MathBlockCudaWindowBlocks? window)
    {
        var host = Marshal.AllocHGlobal(layout.DataBytes);
        var stepsHost = Marshal.AllocHGlobal(checked((layout.Steps.Length + 1) * sizeof(int)));
        var arguments = Marshal.AllocHGlobal(3 * IntPtr.Size);
        var slotsArgument = Marshal.AllocHGlobal(sizeof(ulong));
        var stepsArgument = Marshal.AllocHGlobal(sizeof(ulong));
        var countArgument = Marshal.AllocHGlobal(sizeof(int));
        var arena = 0ul;
        var steps = 0ul;
        try
        {
            UploadArena(program, inputs, precision, layout, host, scratchGuardBytes, scratchShortBytes, editArena, out arena);
            UploadSteps(layout, stepsHost, out steps);

            Driver.Require(
                Driver.cuModuleGetGlobal(out var counts, out var countBytes, module, MathBlockCudaDeviceModule.NonConvergenceCountsSymbol),
                "cuModuleGetGlobal");
            Driver.Require(Driver.cuMemsetD8(counts, 0, countBytes), "cuMemsetD8");

            Marshal.WriteInt64(slotsArgument, unchecked((long)arena));
            Marshal.WriteInt64(stepsArgument, unchecked((long)steps));
            Marshal.WriteInt32(countArgument, layout.StepCount);
            Marshal.WriteIntPtr(arguments, 0, slotsArgument);
            Marshal.WriteIntPtr(arguments, IntPtr.Size, stepsArgument);
            Marshal.WriteIntPtr(arguments, 2 * IntPtr.Size, countArgument);
            var header = IntPtr.Zero;
            var rows = IntPtr.Zero;
            if (window is not null)
            {
                Driver.Require(Driver.cuModuleGetFunction(out header, module, WindowHeaderKernelName), "cuModuleGetFunction");
                Driver.Require(Driver.cuModuleGetFunction(out rows, module, WindowRowsKernelName), "cuModuleGetFunction");
            }

            void LaunchBlocks(IntPtr kernel, int blocks) => Driver.Require(
                Driver.cuLaunchKernel(kernel, (uint)blocks, 1, 1, (uint)blockSize, 1, 1, 0, IntPtr.Zero, arguments, IntPtr.Zero),
                "cuLaunchKernel");
            void LaunchKernel()
            {
                if (window is null)
                {
                    LaunchBlocks(function, 1);
                    return;
                }

                // The third argument of the window kernels is the number of blocks of one operation. A launch copies its arguments,
                // and the stream starts the second kernel once the first has ended.
                Marshal.WriteInt32(countArgument, window.Header);
                LaunchBlocks(header, layout.StepCount);
                Marshal.WriteInt32(countArgument, window.Rows);
                LaunchBlocks(rows, checked(layout.StepCount * window.Rows));
            }

            var fastest = TimeLaunches(launches, LaunchKernel);
            if (relaunchInputs is not null)
                Relaunch(program, relaunchInputs, layout, host, arena, LaunchKernel);

            var result = ReadResult(
                program,
                precision,
                layout,
                host,
                arena,
                counts,
                countBytes,
                scratchGuardBytes,
                readRefusalsAsInvalid,
                fastest);
            whileLoaded?.Invoke(result, LaunchKernel);
            return result;
        }
        finally
        {
            if (steps != 0ul)
                _ = Driver.cuMemFree(steps);
            if (arena != 0ul)
                _ = Driver.cuMemFree(arena);
            Marshal.FreeHGlobal(countArgument);
            Marshal.FreeHGlobal(stepsArgument);
            Marshal.FreeHGlobal(slotsArgument);
            Marshal.FreeHGlobal(arguments);
            Marshal.FreeHGlobal(stepsHost);
            Marshal.FreeHGlobal(host);
        }
    }

    private static void UploadArena(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> inputs,
        object precision,
        Layout layout,
        IntPtr host,
        int scratchGuardBytes,
        int scratchShortBytes,
        Action<IntPtr, Layout>? editArena,
        out ulong arena)
    {
        Driver.Require(Driver.cuMemAlloc(out arena, new UIntPtr((ulong)layout.ArenaBytes)), "cuMemAlloc");
        Driver.Require(Driver.cuMemsetD8(arena, UnwrittenPattern, new UIntPtr((ulong)layout.ArenaBytes)), "cuMemsetD8");
        foreach (var guard in Guards(layout, scratchGuardBytes))
            Driver.Require(Driver.cuMemsetD8(arena + guard.Offset, GuardPattern, new UIntPtr((ulong)scratchGuardBytes)), "cuMemsetD8");
        Write(program, inputs, precision, layout, host, arena, scratchShortBytes);
        editArena?.Invoke(host, layout);
        Driver.Require(Driver.cuMemcpyHtoD(arena, host, new UIntPtr((ulong)layout.DataBytes)), "cuMemcpyHtoD");
    }

    private static void UploadSteps(Layout layout, IntPtr stepsHost, out ulong steps)
    {
        var stepBytes = new UIntPtr((ulong)(layout.Steps.Length + 1) * sizeof(int));
        Marshal.WriteInt32(stepsHost, layout.Steps.Length * sizeof(int), 0);
        Marshal.Copy(layout.Steps, 0, stepsHost, layout.Steps.Length);
        Driver.Require(Driver.cuMemAlloc(out steps, stepBytes), "cuMemAlloc");
        Driver.Require(Driver.cuMemcpyHtoD(steps, stepsHost, stepBytes), "cuMemcpyHtoD");
    }

    private static TimeSpan TimeLaunches(int launches, Action launchKernel)
    {
        var fastest = TimeSpan.MaxValue;
        for (var launch = 0; launch < launches; launch++)
        {
            var started = Stopwatch.GetTimestamp();
            launchKernel();
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
            var elapsed = Stopwatch.GetElapsedTime(started);
            if (elapsed < fastest)
                fastest = elapsed;
        }

        return fastest;
    }

    private static void Relaunch(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> relaunchInputs,
        Layout layout,
        IntPtr host,
        ulong arena,
        Action launchKernel)
    {
        Driver.Require(Driver.cuMemcpyDtoH(host, arena, new UIntPtr((ulong)layout.DataBytes)), "cuMemcpyDtoH");
        foreach (var node in program.PlanNodes.Where(node => node.Kind == MathBlockProgramNodeKind.Input))
        {
            var payload = layout.PayloadOffsets[node.Index];
            MathBlockCudaValueCodec.WriteValue(
                host,
                node.Index * MathBlockCudaSlotLayout.Size,
                payload,
                payload < 0 ? 0ul : arena + (ulong)payload,
                0ul,
                layout.Capacities[node.Index],
                relaunchInputs[node.Name!]);
        }

        Driver.Require(Driver.cuMemcpyHtoD(arena, host, new UIntPtr((ulong)layout.DataBytes)), "cuMemcpyHtoD");
        launchKernel();
        Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
    }

    private static MathBlockCudaHarnessResult ReadResult(
        MathBlockProgram program,
        object precision,
        Layout layout,
        IntPtr host,
        ulong arena,
        ulong counts,
        UIntPtr countBytes,
        int scratchGuardBytes,
        bool readRefusalsAsInvalid,
        TimeSpan fastest)
    {
        Driver.Require(Driver.cuMemcpyDtoH(host, arena, new UIntPtr((ulong)layout.DataBytes)), "cuMemcpyDtoH");
        // The units the dispatcher needed lie in the 4 bytes after the scratch size.
        for (var index = 0; readRefusalsAsInvalid && index < layout.Types.Length; index++)
            Marshal.WriteInt32(host, (index * MathBlockCudaSlotLayout.Size) + MathBlockCudaSlotLayout.ScratchBytesOffset + sizeof(int), 0);
        var damaged = DamagedGuards(layout, scratchGuardBytes, arena);
        Dictionary<string, MathBlockValue> outputs;
        try
        {
            outputs = Read(program, precision, layout, host);
        }
        catch (InvalidOperationException exception)
        {
            // A caller that expects the exception still sees whether a guard changed.
            exception.Data[nameof(MathBlockCudaHarnessResult.NodesThatWrotePastTheirScratch)] = damaged;
            throw;
        }

        return new MathBlockCudaHarnessResult(outputs, ReadCounts(counts, checked((int)countBytes)), damaged)
        {
            KernelTime = fastest
        };
    }

    // Where the guard of each node with scratch starts: the first byte after the planned scratch.
    private static IEnumerable<(int Node, ulong Offset)> Guards(Layout layout, int guardBytes)
    {
        for (var index = 0; guardBytes > 0 && index < layout.ScratchBytes.Length; index++)
        {
            if (layout.ScratchBytes[index] > 0)
                yield return (index, (ulong)(layout.ScratchOffsets[index] + layout.ScratchBytes[index]));
        }
    }

    private static List<int> DamagedGuards(Layout layout, int guardBytes, ulong arena)
    {
        var damaged = new List<int>();
        var host = Marshal.AllocHGlobal(guardBytes + 1);
        try
        {
            foreach (var guard in Guards(layout, guardBytes))
            {
                Driver.Require(Driver.cuMemcpyDtoH(host, arena + guard.Offset, new UIntPtr((ulong)guardBytes)), "cuMemcpyDtoH");
                var bytes = new byte[guardBytes];
                Marshal.Copy(host, bytes, 0, guardBytes);
                if (bytes.Any(value => value != GuardPattern))
                    damaged.Add(guard.Node);
            }
        }
        finally
        {
            Marshal.FreeHGlobal(host);
        }

        return damaged;
    }

    /// <summary>Writes the slots and the input and constant payloads of a program into the host copy of its arena. Needs no device.</summary>
    internal static void Write(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> inputs,
        object precision,
        Layout layout,
        IntPtr host,
        ulong arena,
        int scratchShortBytes = 0)
    {
        // The slots and the input payloads are written below; everything else keeps the pattern of the arena.
        var unwritten = new byte[layout.DataBytes];
        Array.Fill(unwritten, UnwrittenPattern);
        Marshal.Copy(unwritten, 0, host, layout.DataBytes);
        foreach (var node in program.PlanNodes)
        {
            var slot = node.Index * MathBlockCudaSlotLayout.Size;
            var payload = layout.PayloadOffsets[node.Index];
            var payloadPointer = payload < 0 ? 0ul : arena + (ulong)payload;
            var scratch = layout.ScratchOffsets[node.Index];
            var scratchPointer = scratch < 0 ? 0ul : arena + (ulong)scratch;
            if (node.Kind == MathBlockProgramNodeKind.Operation)
            {
                InternalPrecisionReflection.WriteHeader(
                    host, slot, payloadPointer, scratchPointer, Math.Max(layout.ScratchBytes[node.Index] - scratchShortBytes, 0), layout.Capacities[node.Index], layout.Types[node.Index], valid: false, precision);
            }
            else
            {
                MathBlockCudaValueCodec.WriteValue(
                    host,
                    slot,
                    payload,
                    payloadPointer,
                    scratchPointer,
                    layout.Capacities[node.Index],
                    node.Kind == MathBlockProgramNodeKind.Constant ? node.Value : inputs[node.Name!]);
            }
        }
    }

    /// <summary>The key of the exception data that holds the message of reading an output that did not fit.</summary>
    internal const string OutputMessage = "OutputMessage";

    // An invalid operation result has the node's type, as the result of MathBlockProgram.Evaluate does.
    private static Dictionary<string, MathBlockValue> Read(MathBlockProgram program, object precision, Layout layout, IntPtr host)
    {
        var outputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var anyInvalid = false;
        foreach (var (name, index) in program.OutputNodeIndexes)
        {
            var node = program.PlanNodes[index];
            MathBlockValue value;
            try
            {
                value = InternalPrecisionReflection.ReadValue(
                    host, index * MathBlockCudaSlotLayout.Size, layout.PayloadOffsets[index], layout.Types[index], precision);
            }
            catch (InvalidOperationException output)
            {
                // The exception names the first node that did not fit and keeps the message of reading the output.
                try
                {
                    ThrowIfANodeDidNotFit(program, layout, host);
                }
                catch (InvalidOperationException first)
                {
                    first.Data[OutputMessage] = output.Message;
                    throw;
                }

                throw;
            }

            if (!value.IsValid)
            {
                anyInvalid = true;
                if (node.Kind == MathBlockProgramNodeKind.Operation && value.Type != node.Type)
                {
                    value = precision.Equals(InternalPrecisionReflection.DoublePrecision)
                        ? InternalPrecisionReflection.InvalidDouble(node.Type, value.InvalidReason!)
                        : MathBlockValue.Invalid(node.Type, value.InvalidReason!);
                }
            }

            outputs.Add(name, value);
        }

        if (anyInvalid)
            ThrowIfANodeDidNotFit(program, layout, host);
        return outputs;
    }

    // The node whose result did not fit is often an intermediate one, whose consumers are then plainly invalid.
    private static void ThrowIfANodeDidNotFit(MathBlockProgram program, Layout layout, IntPtr host)
    {
        foreach (var node in program.PlanNodes)
        {
            if (node.Kind != MathBlockProgramNodeKind.Operation)
                continue;
            var slot = Marshal.PtrToStructure<MathBlockCudaSlotDescriptor>(
                IntPtr.Add(host, node.Index * MathBlockCudaSlotLayout.Size));
            if (slot.Valid == 0 && InternalPrecisionReflection.DidNotFit(slot, layout.Types[node.Index].Kind))
                throw InternalPrecisionReflection.ResultDidNotFit(slot, node.OperationIdentity);
        }
    }

    // The module's counters are in the order of MathBlockCudaDeviceModule.Operations.
    private static Dictionary<string, long> ReadCounts(ulong counts, int bytes)
    {
        var host = Marshal.AllocHGlobal(bytes);
        try
        {
            Driver.Require(Driver.cuMemcpyDtoH(host, counts, new UIntPtr((ulong)bytes)), "cuMemcpyDtoH");
            var result = new Dictionary<string, long>(StringComparer.Ordinal);
            var operations = MathBlockCudaDeviceModule.Operations;
            for (var index = 0; index < operations.Count; index++)
            {
                var count = Marshal.ReadInt64(host, index * sizeof(long));
                if (count != 0)
                    result.Add(operations[index].Identity, count);
            }

            return result;
        }
        finally
        {
            Marshal.FreeHGlobal(host);
        }
    }

    private static int Align(int value) => checked(value + Alignment - 1) & -Alignment;

    // The offset of an allocation of the arena, or -1 for none.
    private static int Allocate(ref int cursor, int bytes)
    {
        if (bytes == 0)
            return -1;
        var offset = Align(cursor);
        cursor = checked(offset + bytes);
        return offset;
    }
}
