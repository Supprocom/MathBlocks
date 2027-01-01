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
        public int needed_scratch_units;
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
    private static void mathblocks_window_rolling_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_window_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_elementwise_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaDevice]
    private static MathBlockSlot** mathblocks_dispatch_inputs(
        [CudaReadOnly] MathBlockSlot** inputs)
    {
        // CSharp2CUDA 0.3.1 lowers conditional input reads through mutable pointer
        // temporaries. Only the dispatcher casts the pointer array; operation
        // implementations still wrap each input slot with Cuda.ReadOnly.
        return (MathBlockSlot**)(ulong)inputs;
    }

    // The 4 bytes after the boolean value are reserved: every dispatch writes 0 there in its output, so a host that still keeps its valid flag there
    // (a slot of an earlier version) reads an invalid result, and one that keeps a stale flag there does not read it as valid. The needed
    // amount of an earlier refusal in the output is replaced by the one its inputs carry, or 0.
    [CudaDevice]
    private static void mathblocks_clear_reserved([CudaReadOnly] MathBlockSlot** inputs, int input_count, MathBlockSlot* output)
    {
        if (Cuda.ThreadIdx.X == 0)
        {
            output->reserved = 0;
            output->needed_scratch_units = mathblocks_carried_amount(inputs, input_count);
        }
    }

    // What the first input that could not be computed for lack of room hands on, so that every result that depends on it says what was
    // missing: a negative number, twice the amount, plus 1 when it counts result elements and not units of working memory; 0 when no input
    // lacks anything. Such an input is invalid and holds the units it needed, an amount handed on to it, or a count above its capacity.
    // A complex value is one element and says count 1 also where none is planned, so its count says nothing.
    [CudaDevice]
    private static int mathblocks_carried_amount([CudaReadOnly] MathBlockSlot** inputs, int input_count)
    {
        MathBlockSlot** slots = mathblocks_dispatch_inputs(inputs);
        for (int index = 0; index < input_count; index++)
        {
            MathBlockSlot* input = slots[index];
            if (input == null || input->valid)
                continue;
            if (input->needed_scratch_units < 0)
                return input->needed_scratch_units;
            bool elements = input->needed_scratch_units == 0 && input->count > input->capacity &&
                !(input->count == 1 && input->rows == 0 && input->columns == 0);
            int amount = elements ? input->count : input->needed_scratch_units;
            if (amount > 0)
                return -((amount < 1073741823 ? amount : 1073741823) * 2 + (elements ? 1 : 0));
        }
        return 0;
    }

    // Boolean slots share the zero shape (columns == 0, count == 0) with scalar slots and carry their value in boolean_value; their
    // scalar_value is unused. Elementwise broadcast scalar operands (every argument before the fill of a non-sibling form, and every
    // argument of a validity sibling) are checked per row inside mathblocks_elementwise_row_core, so a non-finite broadcast scalar
    // marks every row invalid and keeps the output vector valid, as on CoreCLR; only the fill scalar (the last input of a non-sibling
    // elementwise form) is a whole-operation scalar parameter.
    [CudaDevice]
    private static bool mathblocks_skip_scalar_finite_check(int family, int opcode, int index, int input_count)
    {
        if (family == 6)
            return (opcode >= 50 && opcode <= 52 && (index == 0 || index == 1)) || ((opcode == 53 || opcode == 54) && index == 0);
        if (family == 7)
            return opcode == 15 && index == 2;
        if (family == 11)
            return (opcode == 68 || opcode == 69) && index == 2;
        if (family == 12)
            return (opcode & 1) != 0 || index < input_count - 1;
        return false;
    }

    // The one check of the scalar inputs, as on CoreCLR. A scalar slot has columns == 0 and count == 0 in the value ABI; a Boolean slot has the
    // same zero shape and carries its value in boolean_value instead. Every thread reads the same inputs and gets the same answer; on false
    // thread 0 writes an invalid result and no operation runs.
    [CudaDevice]
    private static bool mathblocks_scalar_inputs_finite(
        int family,
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        MathBlockSlot** slots = mathblocks_dispatch_inputs(inputs);
        bool finite = true;
        for (int index = 0; index < input_count; index++)
        {
            if (slots[index] != null &&
                slots[index]->columns == 0 &&
                slots[index]->count == 0 &&
                !mathblocks_skip_scalar_finite_check(family, opcode, index, input_count) &&
                !float.IsFinite(slots[index]->scalar_value))
            {
                finite = false;
            }
        }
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

    [CudaExternal(IsPure = true)]
    private static int mathblocks_limit_explicit_subset_size() => throw new NotSupportedException();

    // The one check of the working memory: what the operation needs for these shapes, by the formula the planner sizes it with, against the size
    // the output slot holds. A slot without scratch holds 0, so a missing pointer fails here too. On false thread 0 writes an invalid result and
    // no operation runs; the slot then holds the needed units, which the host reports. The formula counts units of eight bytes.
    // Inputs that are invalid by their shapes and larger than planned in a length, in rows or in columns fail here too, because the slot really is
    // too small for them.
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
            first == null ? 0 : first->columns,
            mathblocks_limit_explicit_subset_size());
        bool fits = units <= output->scratch_bytes / 8;
        if (!fits && Cuda.ThreadIdx.X == 0)
        {
            output->scalar_value = 0.0f;
            output->boolean_value = 0;
            output->rows = 0;
            output->count = 0;
            output->valid = 0;
            output->needed_scratch_units = units > 2147483647L ? 2147483647 : (int)units;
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
        mathblocks_clear_reserved(inputs, input_count, output);
        if (!mathblocks_scalar_inputs_finite(family, opcode, inputs, input_count, output) ||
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
            case 7:
                // The rolling median and quantile (opcodes 5 and 7) are rows of the order-statistic windows.
                if (opcode == 5 || opcode == 7)
                    mathblocks_window_rolling_dispatch(opcode, dispatchInputs, input_count, output);
                else
                    mathblocks_sequence_path_dispatch(opcode, dispatchInputs, input_count, output);
                break;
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
