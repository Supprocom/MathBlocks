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
    private static void mathblocks_vector_phase(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output, int phase, int row_start, int row_stride) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_window_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_elementwise_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_elementwise_run(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output, int thread, int threads) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_window_rolling_dispatch(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_window_run(int opcode, MathBlockSlot** inputs, int input_count, MathBlockSlot* output, int thread, int threads, int scratch_capacity, int phase) => throw new NotSupportedException();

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

    [CudaDevice]
    private static void mathblocks_operation_dispatch(
        int family,
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(family, opcode, inputs, input_count, output))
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

    [CudaGlobal]
    private static void mathblocks_scalar(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(6, opcode, inputs, input_count, output))
            return;
        mathblocks_scalar_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    [CudaGlobal]
    private static void mathblocks_vector(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(10, opcode, inputs, input_count, output))
            return;
        mathblocks_vector_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    // A vector operation split into graph nodes: phase 1 (head, one block), phase 2 (rows, a grid sized from the rows,
    // striping the rows over the whole grid) and phase 3 (tail, one block). See mathblocks_vector_phase for the ordering.
    [CudaGlobal]
    private static void mathblocks_vector_split(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output,
        int phase)
    {
        // The rows phase strides the whole grid; the head and tail run no row loop (a start past every count).
        int row_start = phase == 2
            ? (int)Cuda.BlockIdx.X * (int)Cuda.BlockDim.X + (int)Cuda.ThreadIdx.X
            : 2147483647;
        int row_stride = phase == 2
            ? (int)Cuda.GridDim.X * (int)Cuda.BlockDim.X
            : (int)Cuda.BlockDim.X;
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(10, opcode, inputs, input_count, output))
            return;
        mathblocks_vector_phase(opcode, mathblocks_dispatch_inputs(inputs), input_count, output, phase, row_start, row_stride);
    }

    [CudaGlobal]
    private static void mathblocks_complex(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(1, opcode, inputs, input_count, output))
            return;
        mathblocks_complex_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    [CudaGlobal]
    private static void mathblocks_matrix(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(4, opcode, inputs, input_count, output))
            return;
        mathblocks_matrix_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    [CudaGlobal]
    private static void mathblocks_probability(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(5, opcode, inputs, input_count, output))
            return;
        mathblocks_probability_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    [CudaGlobal]
    private static void mathblocks_sequence_path(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(7, opcode, inputs, input_count, output))
            return;
        if (opcode == 5 || opcode == 7)
            mathblocks_window_rolling_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
        else
            mathblocks_sequence_path_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    [CudaGlobal]
    private static void mathblocks_statistics(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(8, opcode, inputs, input_count, output))
            return;
        mathblocks_statistics_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    [CudaGlobal]
    private static void mathblocks_geometry(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(2, opcode, inputs, input_count, output))
            return;
        mathblocks_geometry_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    [CudaGlobal]
    private static void mathblocks_graph(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(3, opcode, inputs, input_count, output))
            return;
        mathblocks_graph_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    [CudaGlobal]
    private static void mathblocks_advanced(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(0, opcode, inputs, input_count, output))
            return;
        mathblocks_advanced_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    [CudaGlobal]
    private static void mathblocks_transport(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(9, opcode, inputs, input_count, output))
            return;
        mathblocks_transport_dispatch(opcode, mathblocks_dispatch_inputs(inputs), input_count, output);
    }

    // The rows of a window operation stripe across the whole grid; scratch_capacity is the planned scratch doubles
    // per thread. This is phase 2 of mathblocks_window_run: the grid never writes the header and only clears validity,
    // after the head node (mathblocks_window_head) has completed.
    [CudaGlobal]
    private static void mathblocks_window(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output,
        int scratch_capacity)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(11, opcode, inputs, input_count, output))
            return;
        mathblocks_window_run(
            opcode,
            mathblocks_dispatch_inputs(inputs),
            input_count,
            output,
            (int)Cuda.BlockIdx.X * (int)Cuda.BlockDim.X + (int)Cuda.ThreadIdx.X,
            (int)Cuda.GridDim.X * (int)Cuda.BlockDim.X,
            scratch_capacity,
            2);
    }

    // The head of a window operation, one block (phase 1 of mathblocks_window_run): the header, including valid, is
    // written once, before the node of the rows starts.
    [CudaGlobal]
    private static void mathblocks_window_head(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output,
        int scratch_capacity)
    {
        mathblocks_clear_reserved(output);
        mathblocks_window_run(
            opcode,
            mathblocks_dispatch_inputs(inputs),
            input_count,
            output,
            (int)Cuda.ThreadIdx.X,
            (int)Cuda.BlockDim.X,
            scratch_capacity,
            1);
    }

    // The elementwise kernel stripes rows across the whole grid.
    [CudaGlobal]
    private static void mathblocks_elementwise(
        int opcode,
        [CudaReadOnly] MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_clear_reserved(output);
        if (!mathblocks_scalar_inputs_finite(12, opcode, inputs, input_count, output))
            return;
        mathblocks_elementwise_run(
            opcode,
            mathblocks_dispatch_inputs(inputs),
            input_count,
            output,
            (int)Cuda.BlockIdx.X * (int)Cuda.BlockDim.X + (int)Cuda.ThreadIdx.X,
            (int)Cuda.GridDim.X * (int)Cuda.BlockDim.X);
    }
}
