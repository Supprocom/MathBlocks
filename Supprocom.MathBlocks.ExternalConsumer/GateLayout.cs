using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.ExternalConsumer;

internal static class GateLayout
{
    public const int Alignment = 16;
    public const int MaximumArity = 8;

    // The kernel's descriptor: stage_count, family[2], opcode[2], input_count[2], output_slot[2], input_slots[2][MaximumArity].
    public const int DescriptorInts = 1 + 2 + 2 + 2 + 2 + (2 * MaximumArity);
    public const int DescriptorBytes = DescriptorInts * sizeof(int);

    public static int Align(int value) => checked((value + Alignment - 1) & -Alignment);

    public static int SlotOffset(Chunk chunk, int slot) => checked(chunk.SlotBase + (slot * MathBlockCudaSlotLayout.Size));

    private static int Allocate(ref int cursor, int bytes)
    {
        if (bytes == 0)
            return -1;
        cursor = Align(cursor);
        var offset = cursor;
        cursor = checked(cursor + bytes);
        return offset;
    }

    private static int Bytes(MathBlockType type, int capacity) => MathBlockCudaValueCodec.GetPayloadByteCount(type.Kind, capacity);

    private static int InputCapacity(GateCase item, int index) =>
        MathBlockCudaValueCodec.GetElementCount(item.Inputs[index].IsValid ? item.Inputs[index] : item.PlanInputs[index]);

    // The arena bytes one case needs, or -1 when a payload is too large for an int offset.
    public static long TryEstimate(GateCase item)
    {
        try
        {
            return Estimate(item);
        }
        catch (OverflowException)
        {
            return -1;
        }
    }

    private static long Estimate(GateCase item)
    {
        long total = DescriptorBytes + (Alignment * 6);
        var slots = item.Inputs.Length + 1 + (item.Chain is null ? 0 : item.Chain.Extra.Length + 1);
        total += (long)slots * MathBlockCudaSlotLayout.Size;
        for (var index = 0; index < item.Inputs.Length; index++)
            total += Bytes(item.PlanInputs[index].Type, InputCapacity(item, index)) + Alignment;
        total += Bytes(item.Plan1!.Value.OutputType, item.Plan1.Value.OutputCapacity) + item.Plan1.Value.ScratchBytes + (2 * Alignment);
        if (item.Plan2 is { } second)
            total += Bytes(second.OutputType, second.OutputCapacity) + second.ScratchBytes + (2 * Alignment);
        return total;
    }

    // Splits the launchable cases, in order, into chunks of at most maximumBytes and maximumCases (a larger case gets its own chunk),
    // and places every case.
    public static Chunk[] Plan(IEnumerable<GateCase> launchable, long maximumBytes, int maximumCases, int level)
    {
        var chunks = new List<Chunk>();
        var members = new List<List<PlacedCase>>();
        long used = 0;
        foreach (var item in launchable)
        {
            var size = Estimate(item);
            if (members.Count == 0 || members[^1].Count >= maximumCases || (used + size > maximumBytes && members[^1].Count > 0))
            {
                chunks.Add(new Chunk { Level = level });
                members.Add([]);
                used = 0;
            }
            members[^1].Add(new PlacedCase { Case = item });
            used += size;
        }
        var result = chunks.ToArray();
        for (var index = 0; index < result.Length; index++)
        {
            result[index].Cases = [.. members[index]];
            Place(result[index]);
        }
        return result;
    }

    private static void Place(Chunk chunk)
    {
        var slot = 0;
        foreach (var placed in chunk.Cases)
        {
            var item = placed.Case;
            placed.FirstSlot = slot;
            slot += item.Inputs.Length;
            placed.OutputSlot1 = slot++;
            if (item.Chain is { } chain)
            {
                placed.ExtraSlots = [.. Enumerable.Range(0, chain.Extra.Length).Select(offset => slot + offset)];
                slot += chain.Extra.Length;
                placed.OutputSlot2 = slot++;
            }
        }
        chunk.SlotCount = slot;
        chunk.SlotBase = Align(chunk.Cases.Length * DescriptorBytes);
        var cursor = checked(chunk.SlotBase + (slot * MathBlockCudaSlotLayout.Size));
        foreach (var placed in chunk.Cases)
        {
            var item = placed.Case;
            placed.InputCapacity = [.. Enumerable.Range(0, item.Inputs.Length).Select(index => InputCapacity(item, index))];
            placed.InputPayload = [.. Enumerable.Range(0, item.Inputs.Length)
                .Select(index => Allocate(ref cursor, Bytes(item.PlanInputs[index].Type, placed.InputCapacity[index])))];
            var plan1 = item.Plan1!.Value;
            placed.OutputPayload1 = Allocate(ref cursor, Bytes(plan1.OutputType, plan1.OutputCapacity));
            placed.Scratch1 = Allocate(ref cursor, plan1.ScratchBytes);
            if (item.Plan2 is { } plan2)
            {
                placed.OutputPayload2 = Allocate(ref cursor, Bytes(plan2.OutputType, plan2.OutputCapacity));
                placed.Scratch2 = Allocate(ref cursor, plan2.ScratchBytes);
            }
        }
        chunk.ArenaBytes = Align(cursor);
    }

    public static unsafe void Write(IntPtr arena, Chunk chunk)
    {
        new Span<byte>((void*)arena, chunk.ArenaBytes).Clear();
        for (var caseIndex = 0; caseIndex < chunk.Cases.Length; caseIndex++)
        {
            var placed = chunk.Cases[caseIndex];
            var item = placed.Case;
            for (var index = 0; index < item.Inputs.Length; index++)
                WriteInput(arena, chunk, placed.FirstSlot + index, placed.InputPayload[index], placed.InputCapacity[index], item.Inputs[index]);
            foreach (var (input, element, bits) in item.Patches)
                *(int*)((byte*)arena + placed.InputPayload[input] + (element * sizeof(float))) = bits;
            WriteOutput(arena, chunk, placed.OutputSlot1, placed.OutputPayload1, placed.Scratch1, item.Plan1!.Value);
            var descriptor = new int[DescriptorInts];
            descriptor[0] = item.Chain is null ? 1 : 2;
            descriptor[1] = (int)item.Contract.Family;
            descriptor[3] = item.Contract.Opcode;
            descriptor[5] = item.Inputs.Length;
            descriptor[7] = placed.OutputSlot1;
            for (var index = 0; index < item.Inputs.Length; index++)
                descriptor[9 + index] = placed.FirstSlot + index;
            if (item.Chain is { } chain)
            {
                for (var index = 0; index < chain.Extra.Length; index++)
                    WriteInput(arena, chunk, placed.ExtraSlots[index], -1, 0, chain.Extra[index]);
                WriteOutput(arena, chunk, placed.OutputSlot2, placed.OutputPayload2, placed.Scratch2, item.Plan2!.Value);
                descriptor[2] = (int)chain.Contract.Family;
                descriptor[4] = chain.Contract.Opcode;
                descriptor[6] = chain.References.Length;
                descriptor[8] = placed.OutputSlot2;
                for (var index = 0; index < chain.References.Length; index++)
                    descriptor[9 + MaximumArity + index] = chain.References[index] < 0
                        ? placed.OutputSlot1
                        : placed.ExtraSlots[chain.References[index]];
            }
            MemoryMarshal.AsBytes(descriptor.AsSpan()).CopyTo(new Span<byte>((byte*)arena + (caseIndex * DescriptorBytes), DescriptorBytes));
        }
    }

    private static void WriteInput(IntPtr arena, Chunk chunk, int slot, int payload, int capacity, MathBlockValue value) =>
        MathBlockCudaValueCodec.WriteValue(arena, SlotOffset(chunk, slot), payload, payload < 0 ? 0ul : (ulong)payload, 0ul, capacity, value);

    private static void WriteOutput(IntPtr arena, Chunk chunk, int slot, int payload, int scratch, MathBlockCudaOperationPlan plan) =>
        MathBlockCudaValueCodec.WriteHeader(
            arena,
            SlotOffset(chunk, slot),
            payload < 0 ? 0ul : (ulong)payload,
            scratch < 0 ? 0ul : (ulong)scratch,
            plan.OutputCapacity,
            new MathBlockType(plan.OutputType.Kind, plan.OutputType.Unit, plan.OutputRows, plan.OutputColumns),
            valid: false);

    // Adds the device address of the arena to every pointer of every slot in an image written with offsets.
    public static unsafe void Relocate(IntPtr arena, Chunk chunk, ulong deviceBase)
    {
        for (var slot = 0; slot < chunk.SlotCount; slot++)
        {
            var offset = SlotOffset(chunk, slot);
            foreach (var field in new[] { MathBlockCudaSlotLayout.DataPointerOffset, MathBlockCudaSlotLayout.ScratchPointerOffset })
            {
                var pointer = (ulong*)((byte*)arena + offset + field);
                if (*pointer != 0)
                    *pointer += deviceBase;
            }
        }
    }
}
