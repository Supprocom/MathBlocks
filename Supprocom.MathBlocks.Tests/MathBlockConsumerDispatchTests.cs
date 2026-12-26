using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Runs operations through the public dispatcher from one consumer-owned kernel, the way a consumer's kernel does: slots written by the codec, one launch
/// block per case. Every operation's first regression case, and the 158 empty-vector cases of the elementwise forms (all vector arguments empty; one
/// of two empty, in both orders), give CoreCLR's result, with validity and shape. A host that lays its slots out as 0.7.3 does (valid at offset 28,
/// columns 0 for vectors) gets an invalid result for every operation, and the dispatcher writes 0 to offset 28 of every output.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockConsumerDispatchTests
{
    private const int Alignment = 16;
    private const int DescriptorBytes = 20;

#pragma warning disable MA0136
    internal const string Kernel = """
        struct ConsumerOperationDescriptor { int family; int opcode; int first_input_slot; int input_count; int output_slot; };

        extern "C" __global__ void consumer_operation(const ConsumerOperationDescriptor* operations, int operation_count, MathBlockSlot* slots)
        {
            int ordinal = (int)blockIdx.x;
            if (ordinal >= operation_count)
                return;
            ConsumerOperationDescriptor operation = operations[ordinal];
            const MathBlockSlot* inputs[8];
            for (int index = 0; index < operation.input_count; ++index)
                inputs[index] = &slots[operation.first_input_slot + index];
            mathblocks_operation_dispatch(operation.family, operation.opcode, inputs, operation.input_count, &slots[operation.output_slot]);
        }
        """;
#pragma warning restore MA0136

    /// <summary>Verifies the dispatcher gives CoreCLR's result, with validity and shape, for every operation's first regression case and the 158 empty-vector cases.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheDispatcherEqualsCoreCLROnEveryOperationAndOnTheEmptyVectorCases()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cases = AllCases.Value;
        var empty = cases.Where(item => string.Equals(item.Group, "empty", StringComparison.Ordinal)).ToArray();
        Assert.Equal(158, empty.Length);
        Assert.Equal(675, cases.Count(item => string.Equals(item.Group, "first", StringComparison.Ordinal)));
        var outcomes = Run(cases, oldHostLayout: false, staleOutputValid: true);
        var failures = new List<string>();
        for (var index = 0; index < cases.Count; index++)
            if (!outcomes[index].Equal)
                failures.Add($"{cases[index].Group} {cases[index].Label}: CoreCLR {Describe(cases[index].Expected)}; CUDA {Describe(outcomes[index].Actual)}");
        Assert.True(failures.Count == 0, $"{failures.Count} of {cases.Count} cases differ ({empty.Count(item => failures.Exists(text => text.StartsWith("empty " + item.Label, StringComparison.Ordinal)))} of the 158 empty-vector cases):\n" + string.Join('\n', failures.Take(40)));
        Assert.All(outcomes, outcome => Assert.Equal(0, outcome.ReservedAfterLaunch));
    }

    /// <summary>Verifies a host that lays its slots out as 0.7.3 does gets no valid result from any of the 675 operations, and a stale flag at offset 28 does not survive.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void AHostWithTheEarlierSlotLayoutGetsNoValidResult()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cases = AllCases.Value.Where(item => string.Equals(item.Group, "first", StringComparison.Ordinal)).ToList();
        Assert.Equal(675, cases.Count);
        var outcomes = Run(cases, oldHostLayout: true, staleOutputValid: true);
        var valid = Enumerable.Range(0, cases.Count).Where(index => outcomes[index].Actual.IsValid).Select(index => cases[index].Label).ToArray();
        Assert.True(valid.Length == 0, $"{valid.Length} of {cases.Count} operations gave a valid result: {string.Join(", ", valid.Take(20))}.");
        Assert.All(outcomes, outcome => Assert.Equal(0, outcome.ReservedAfterLaunch));
    }

    /// <summary>
    /// Verifies scalar input slots that a kernel wrote, for a comparison and a Poisson rate.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void ANaNInAScalarParameterSlotGivesAnInvalidResult()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        (string Identity, int Input, float Value)[] parameters =
        [
            ("scalar.less-than@1", 0, float.NaN),
            ("probability.poisson-cdf@1", 0, float.NaN)
        ];
        var cases = parameters.Select(parameter => Make(
            "parameter",
            parameter.Identity,
            MathBlockCudaDeviceModule.GetOperation(parameter.Identity),
            MathBlockCatalog.Standard.Get(parameter.Identity[..^2]).RegressionCases[0].Inputs.ToArray())).ToList();

        var outcomes = Run(cases, oldHostLayout: false, staleOutputValid: false, (host, slotBase) =>
        {
            for (var index = 0; index < cases.Count; index++)
            {
                var slot = slotBase + (cases[index].FirstInputSlot + parameters[index].Input) * MathBlockCudaSlotLayout.Size;
                Marshal.WriteInt32(host, slot + MathBlockCudaSlotLayout.ScalarValueOffset, BitConverter.SingleToInt32Bits(parameters[index].Value));
            }
        });

        var valid = Enumerable.Range(0, cases.Count).Where(index => outcomes[index].Actual.IsValid)
            .Select(index => $"{cases[index].Label} input {parameters[index].Input} {parameters[index].Value}").ToArray();
        Assert.True(valid.Length == 0, "Valid results: " + string.Join(", ", valid));
    }

    // Built once for both tests; each run sets the offsets and slots of every case again.
    private static readonly Lazy<List<DispatchCase>> AllCases = new(BuildCases);

    private static List<DispatchCase> BuildCases()
    {
        var list = new List<DispatchCase>();
        foreach (var contract in MathBlockCudaDeviceModule.Operations)
        {
            var first = contract.RegressionCases[0];
            list.Add(Make("first", $"{contract.Identity}/{first.Name}", contract, first.Inputs.ToArray()));
        }

        foreach (var contract in MathBlockCudaDeviceModule.Operations)
        {
            if (!contract.Identity.StartsWith("elementwise.", StringComparison.Ordinal) && !contract.Identity.StartsWith("elementwise-valid.", StringComparison.Ordinal))
                continue;
            var sample = contract.RegressionCases[0].Inputs.ToArray();
            var vectors = Enumerable.Range(0, sample.Length).Where(index => sample[index].Type.Kind == MathBlockValueKind.Vector).ToArray();
            MathBlockValue[] With(Func<int, bool> three)
            {
                var inputs = (MathBlockValue[])sample.Clone();
                foreach (var index in vectors)
                {
                    var values = sample[index].AsVector().ToArray();
                    inputs[index] = three(index)
                        ? MathBlockValue.Vector(Enumerable.Range(0, 3).Select(item => values.Length == 0 ? 0.5f : values[item % values.Length]).ToArray(), sample[index].Type.Unit)
                        : MathBlockValue.Vector(Array.Empty<float>(), sample[index].Type.Unit);
                }

                return inputs;
            }

            list.Add(Make("empty", $"{contract.Identity}/all vectors empty", contract, With(_ => false)));
            if (vectors.Length >= 2)
            {
                list.Add(Make("empty", $"{contract.Identity}/first 3 elements, second empty", contract, With(index => index == vectors[0])));
                list.Add(Make("empty", $"{contract.Identity}/first empty, second 3 elements", contract, With(index => index == vectors[1])));
            }
        }

        return list;
    }

    private static DispatchCase Make(string group, string label, MathBlockCudaOperationContract contract, MathBlockValue[] values)
    {
        var plan = contract.PlanCUDA(values);
        var expected = contract.EvaluateCoreCLR(values);
        return new DispatchCase(group, label, contract, values, plan, expected);
    }

    private static Outcome[] Run(List<DispatchCase> cases, bool oldHostLayout, bool staleOutputValid, Action<IntPtr, int>? alter = null)
    {
        var slotBase = Align(cases.Count * DescriptorBytes);
        var arenaBytes = PlanArena(cases, slotBase);
        var host = Marshal.AllocHGlobal(arenaBytes);
        var buffers = new List<ulong>();
        var small = new List<IntPtr>();
        try
        {
            Marshal.Copy(new byte[arenaBytes], 0, host, arenaBytes);
            Driver.Initialize();
            Driver.Require(Driver.cuMemAlloc(out var device, new UIntPtr((uint)arenaBytes)), "cuMemAlloc");
            buffers.Add(device);
            FillArena(cases, host, device, slotBase, oldHostLayout, staleOutputValid);
            alter?.Invoke(host, slotBase);
            Driver.Require(Driver.cuMemcpyHtoD(device, host, new UIntPtr((uint)arenaBytes)), "cuMemcpyHtoD");
            var families = cases.Select(item => (int)item.Contract.Family).Distinct().Order().ToArray();
            IntPtr[] arguments =
            [
                Box(0, small),
                Box(device, small),
                Box(device + (ulong)slotBase, small),
                Box(cases.Count, small),
                Box(0, small),
                Box(0, small),
                Box(0, small),
                Box(0, small)
            ];
            var parameterArray = Marshal.AllocHGlobal(arguments.Length * IntPtr.Size);
            small.Add(parameterArray);
            for (var index = 0; index < arguments.Length; index++)
                Marshal.WriteIntPtr(parameterArray, index * IntPtr.Size, arguments[index]);
            foreach (var family in families)
            {
                var function = MathBlockCudaSharedTestModule.GetFamilyDispatchFunction(family);
                Driver.Require(Driver.cuLaunchKernel(function, (uint)cases.Count, 1, 1, MathBlockCudaDeviceModule.DispatcherBlockSize, 1, 1, 0, IntPtr.Zero, parameterArray, IntPtr.Zero), "cuLaunchKernel");
            }
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
            Driver.Require(Driver.cuMemcpyDtoH(host, device, new UIntPtr((uint)arenaBytes)), "cuMemcpyDtoH");
            return ReadOutcomes(cases, host, slotBase);
        }
        finally
        {
            for (var index = 0; index < small.Count; index++)
                Marshal.FreeHGlobal(small[index]);
            for (var index = 0; index < buffers.Count; index++)
                _ = Driver.cuMemFree(buffers[index]);
            Marshal.FreeHGlobal(host);
        }
    }

    // Gives every case its payload, output and scratch offsets and returns the size of the arena: descriptors, slots, then the payloads.
    private static int PlanArena(List<DispatchCase> cases, int slotBase)
    {
        var slotCount = 0;
        for (var caseIndex = 0; caseIndex < cases.Count; caseIndex++)
            slotCount += cases[caseIndex].Values.Length + 1;
        var cursor = slotBase + slotCount * MathBlockCudaSlotLayout.Size;
        for (var caseIndex = 0; caseIndex < cases.Count; caseIndex++)
        {
            var item = cases[caseIndex];
            item.InputOffsets = new int[item.Values.Length];
            for (var index = 0; index < item.Values.Length; index++)
                item.InputOffsets[index] = Allocate(ref cursor, MathBlockCudaValueCodec.GetPayloadByteCount(item.Values[index].Type.Kind, MathBlockCudaValueCodec.GetElementCount(item.Values[index])));
            item.OutputOffset = Allocate(ref cursor, MathBlockCudaValueCodec.GetPayloadByteCount(item.Plan.OutputType.Kind, item.Plan.OutputCapacity));
            item.ScratchOffset = Allocate(ref cursor, item.Plan.ScratchBytes);
        }

        return Align(cursor);
    }

    // Writes every input slot with the codec, every output header as not valid, and the descriptors. An output header whose offset 28 holds a stale 1 is what
    // a host of an earlier version leaves there.
    private static void FillArena(List<DispatchCase> cases, IntPtr host, ulong device, int slotBase, bool oldHostLayout, bool staleOutputValid)
    {
        var nextSlot = 0;
        for (var caseIndex = 0; caseIndex < cases.Count; caseIndex++)
        {
            var item = cases[caseIndex];
            item.FirstInputSlot = nextSlot;
            for (var index = 0; index < item.Values.Length; index++)
            {
                var offset = item.InputOffsets[index];
                var pointer = offset < 0 ? 0UL : device + (ulong)offset;
                var slotOffset = slotBase + nextSlot * MathBlockCudaSlotLayout.Size;
                MathBlockCudaValueCodec.WriteValue(host, slotOffset, offset, pointer, 0UL, MathBlockCudaValueCodec.GetElementCount(item.Values[index]), item.Values[index]);
                if (oldHostLayout)
                    ToEarlierLayout(host, slotOffset);
                nextSlot++;
            }

            item.OutputSlot = nextSlot++;
            var outputPointer = item.OutputOffset < 0 ? 0UL : device + (ulong)item.OutputOffset;
            var scratchPointer = item.ScratchOffset < 0 ? 0UL : device + (ulong)item.ScratchOffset;
            var layoutType = new MathBlockType(item.Plan.OutputType.Kind, item.Plan.OutputType.Unit, item.Plan.OutputRows, item.Plan.OutputColumns);
            var outputSlotOffset = slotBase + item.OutputSlot * MathBlockCudaSlotLayout.Size;
            MathBlockCudaValueCodec.WriteHeader(host, outputSlotOffset, outputPointer, scratchPointer, item.Plan.OutputCapacity, layoutType, valid: false);
            if (oldHostLayout)
                ToEarlierLayout(host, outputSlotOffset);
            if (staleOutputValid)
                Marshal.WriteInt32(host, outputSlotOffset + MathBlockCudaSlotLayout.ReservedOffset, 1);
            var descriptor = host + caseIndex * DescriptorBytes;
            Marshal.WriteInt32(descriptor, 0, (int)item.Contract.Family);
            Marshal.WriteInt32(descriptor, 4, item.Contract.Opcode);
            Marshal.WriteInt32(descriptor, 8, item.FirstInputSlot);
            Marshal.WriteInt32(descriptor, 12, item.Values.Length);
            Marshal.WriteInt32(descriptor, 16, item.OutputSlot);
        }
    }

    private static Outcome[] ReadOutcomes(List<DispatchCase> cases, IntPtr host, int slotBase)
    {
        var outcomes = new Outcome[cases.Count];
        for (var caseIndex = 0; caseIndex < cases.Count; caseIndex++)
        {
            var item = cases[caseIndex];
            var slotOffset = slotBase + item.OutputSlot * MathBlockCudaSlotLayout.Size;
            var actual = MathBlockCudaValueCodec.ReadValue(host, slotOffset, item.OutputOffset, item.Plan.OutputType);
            var equal = Bytes(item.Expected, item.Plan.OutputCapacity).AsSpan().SequenceEqual(Bytes(actual, item.Plan.OutputCapacity));
            outcomes[caseIndex] = new Outcome(actual, equal, Marshal.ReadInt32(host, slotOffset + MathBlockCudaSlotLayout.ReservedOffset));
        }

        return outcomes;
    }

    // A slot as 0.7.3 lays it out: the valid flag at offset 28 (offset 4 holds nothing) and columns 0 for a vector.
    private static void ToEarlierLayout(IntPtr arena, int slotOffset)
    {
        var valid = Marshal.ReadInt32(arena, slotOffset + MathBlockCudaSlotLayout.ValidOffset);
        Marshal.WriteInt32(arena, slotOffset + MathBlockCudaSlotLayout.ValidOffset, 0);
        Marshal.WriteInt32(arena, slotOffset + MathBlockCudaSlotLayout.ReservedOffset, valid);
        if (Marshal.ReadInt32(arena, slotOffset + MathBlockCudaSlotLayout.ColumnsOffset) == 1)
            Marshal.WriteInt32(arena, slotOffset + MathBlockCudaSlotLayout.ColumnsOffset, 0);
    }

    // Every byte the codec writes for a value: validity, shape, payload. Equal bytes are equal values, bit for bit.
    private static byte[] Bytes(MathBlockValue value, int capacity)
    {
        var count = value.IsValid ? MathBlockCudaValueCodec.GetElementCount(value) : 0;
        var payload = MathBlockCudaValueCodec.GetPayloadByteCount(value.Type.Kind, Math.Max(capacity, count));
        var size = MathBlockCudaSlotLayout.Size + payload;
        var arena = Marshal.AllocHGlobal(size);
        try
        {
            Marshal.Copy(new byte[size], 0, arena, size);
            MathBlockCudaValueCodec.WriteValue(arena, 0, payload == 0 ? -1 : MathBlockCudaSlotLayout.Size, 0UL, 0UL, Math.Max(capacity, count), value);
            var bytes = new byte[size];
            Marshal.Copy(arena, bytes, 0, size);
            return bytes;
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }

    private static string Describe(MathBlockValue value) =>
        !value.IsValid ? "invalid" : value.Type.Kind switch
        {
            MathBlockValueKind.Scalar => value.AsScalar().ToString("R", System.Globalization.CultureInfo.InvariantCulture),
            MathBlockValueKind.Vector => "[" + string.Join(',', value.AsVector().Select(item => item.ToString("R", System.Globalization.CultureInfo.InvariantCulture))) + "]",
            MathBlockValueKind.BooleanVector => "[" + string.Join(',', value.AsBooleanVector()) + "]",
            _ => value.Type.ToString()
        };

    private static int Allocate(ref int cursor, int bytes)
    {
        if (bytes == 0)
            return -1;
        cursor = Align(cursor);
        var offset = cursor;
        cursor = checked(cursor + bytes);
        return offset;
    }

    private static int Align(int value) => (value + Alignment - 1) & -Alignment;

    private static IntPtr Box(ulong value, List<IntPtr> small)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(ulong));
        Marshal.WriteInt64(pointer, (long)value);
        small.Add(pointer);
        return pointer;
    }

    private static IntPtr Box(int value, List<IntPtr> small)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(int));
        Marshal.WriteInt32(pointer, value);
        small.Add(pointer);
        return pointer;
    }

    private readonly record struct Outcome(MathBlockValue Actual, bool Equal, int ReservedAfterLaunch);

    private sealed class DispatchCase(string group, string label, MathBlockCudaOperationContract contract, MathBlockValue[] values, MathBlockCudaOperationPlan plan, MathBlockValue expected)
    {
        public string Group { get; } = group;
        public string Label { get; } = label;
        public MathBlockCudaOperationContract Contract { get; } = contract;
        public MathBlockValue[] Values { get; } = values;
        public MathBlockCudaOperationPlan Plan { get; } = plan;
        public MathBlockValue Expected { get; } = expected;
        public int[] InputOffsets { get; set; } = [];
        public int OutputOffset { get; set; }
        public int ScratchOffset { get; set; }
        public int FirstInputSlot { get; set; }
        public int OutputSlot { get; set; }
    }
}
