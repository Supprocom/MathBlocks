#pragma warning disable CS0078, CS0649

using System;
using Supprocom.CSharp2CUDA;

[TranspileToCUDA]
internal static unsafe class DeviceDispatchModule
{
    [CudaExternal]
    public struct MathBlockSlot
    {
        public float scalar_value;
        public CudaInt32 valid;
        public ulong data_pointer;
        public ulong scratch_pointer;
        public CudaInt32 boolean_value;
        public int reserved;
        public int rows;
        public int columns;
        public int count;
        public int capacity;
        public int scratch_bytes;
        public int reserved_after_scratch;
    }

    [CudaExternal]
    private static void mathblocks_advanced_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_complex_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_geometry_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_graph_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_matrix_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_probability_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_scalar_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_sequence_path_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_statistics_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_transport_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_vector_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_window_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_elementwise_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    // The 4 bytes after the boolean value are reserved: every dispatch writes 0 there in its output, so a host that still keeps its valid flag there
    // (a slot of an earlier version) reads an invalid result, and one that keeps a stale flag there does not read it as valid.
    [CudaDevice]
    private static void mathblocks_clear_reserved(MathBlockSlot* output)
    {
        if (Cuda.ThreadIdx.X == 0)
            output->reserved = 0;
    }

    [CudaDevice]
    private static MathBlockSlot** mathblocks_dispatch_inputs(
        [CudaReadOnly] MathBlockSlot** inputs)
    {
        // CSharp2CUDA 0.3.1 lowers conditional input reads through mutable pointer
        // temporaries. Only the dispatcher casts the pointer array; operation
        // implementations still wrap each input slot with Cuda.ReadOnly.
        return (MathBlockSlot**)(ulong)inputs;
    }

    // The one check of the scalar inputs, as on CoreCLR. A scalar slot has columns == 0 and count == 0 in the value ABI. Every thread reads the
    // same inputs and gets the same answer; on false thread 0 writes an invalid result and no operation runs.
    [CudaDevice]
    private static bool mathblocks_scalar_inputs_finite(
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        MathBlockSlot** slots = mathblocks_dispatch_inputs(inputs);
        bool finite = true;
        for (int index = 0; index < input_count; index++)
            if (slots[index] != null && slots[index]->columns == 0 && slots[index]->count == 0 && !float.IsFinite(slots[index]->scalar_value))
                finite = false;
        if (!finite && Cuda.ThreadIdx.X == 0)
        {
            output->scalar_value = 0.0f;
            output->boolean_value = 0;
            output->rows = 0;
            output->count = 0;
            output->valid = 0;
        }
        return finite;
    }

    // The one check of the working memory: what the operation needs for these shapes, by the formula the planner sizes it with, against the size
    // the output slot holds. A slot without scratch holds 0, so a missing pointer fails here too. On false thread 0 writes an invalid result and
    // no operation runs. The formula counts units of eight bytes.
    [CudaDevice]
    private static bool mathblocks_scratch_fits(
        int family,
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        MathBlockSlot** slots = mathblocks_dispatch_inputs(inputs);
        MathBlockSlot* first = input_count > 0 ? slots[0] : null;
        MathBlockSlot* second = input_count > 1 ? slots[1] : null;
        MathBlockSlot* third = input_count > 2 ? slots[2] : null;
        long units = Supprocom.MathBlocks.MathBlockScratchRequirement.Units(
            family,
            opcode,
            first == null ? 0 : first->count,
            second == null ? 0 : second->count,
            third == null ? 0 : third->count,
            first == null ? 0 : first->rows,
            first == null ? 0 : first->columns);
        bool fits = units <= output->scratch_bytes / 8;
        if (!fits && Cuda.ThreadIdx.X == 0)
        {
            output->scalar_value = 0.0f;
            output->boolean_value = 0;
            output->rows = 0;
            output->count = 0;
            output->valid = 0;
        }
        return fits;
    }

    [CudaDevice]
    private static void mathblocks_operation_dispatch(
        int family,
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(inputs, input_count, output) ||
            !mathblocks_scratch_fits(family, opcode, inputs, input_count, output))
        {
            Cuda.SyncThreads();
            return;
        }
        MathBlockSlot** dispatchInputs = mathblocks_dispatch_inputs(inputs);
        switch (family)
        {
            case 0: mathblocks_advanced_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 1: mathblocks_complex_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 2: mathblocks_geometry_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 3: mathblocks_graph_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 4: mathblocks_matrix_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 5: mathblocks_probability_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 6: mathblocks_scalar_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 7: mathblocks_sequence_path_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 8: mathblocks_statistics_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 9: mathblocks_transport_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 10: mathblocks_vector_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 11: mathblocks_window_dispatch(opcode, dispatchInputs, input_count, output); break;
            case 12: mathblocks_elementwise_dispatch(opcode, dispatchInputs, input_count, output); break;
            default:
                if (Cuda.ThreadIdx.X == 0)
                {
                    output->valid = 0;
                    output->count = 0;
                }
                break;
        }
        Cuda.SyncThreads();
    }
}
