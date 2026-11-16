namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The consumer-owned kernels of the twin proof, compiled after the device module the way the module is. The setup kernel builds the operand, fill and output slots in device memory
/// so that the module's own grid-striped <c>mathblocks_elementwise</c> kernel can run with a contract opcode. The reference kernel runs the scalar operation of the same source
/// through the scalar family's dispatch, one row per thread, as the 0.6.1-era route evaluated a row.
/// </summary>
internal static class TwinKernels
{
    // NVRTC ignores source line endings; the kernel text is not a fingerprinted fixture.
#pragma warning disable MA0136
    /// <summary>The source of the consumer kernels.</summary>
    internal const string Source = """
        __device__ void twin_slot(MathBlockSlot* slot, const double* data, int rows, double scalar, int valid)
        {
            slot->scalar_value = scalar;
            slot->data_pointer = (unsigned long long)data;
            slot->scratch_pointer = 0ull;
            slot->boolean_value = 0;
            slot->valid = valid;
            slot->rows = data ? rows : 0;
            slot->columns = 0;
            slot->count = data ? rows : 0;
            slot->capacity = rows;
        }

        extern "C" __global__ void twin_setup(
            MathBlockSlot* operands, MathBlockSlot** pointers, MathBlockSlot* output_slot, int rows, int arity, int sibling,
            int first_vector, int second_vector, double first_scalar, double second_scalar, double fill,
            const double* a, const double* b, unsigned long long output_data)
        {
            if (threadIdx.x != 0 || blockIdx.x != 0)
                return;
            int used = 0;
            twin_slot(&operands[0], first_vector ? a : 0, rows, first_scalar, 1);
            pointers[used++] = &operands[0];
            if (arity == 2)
            {
                twin_slot(&operands[1], second_vector ? b : 0, rows, second_scalar, 1);
                pointers[used++] = &operands[1];
            }
            if (!sibling)
            {
                twin_slot(&operands[2], 0, rows, fill, 1);
                pointers[used++] = &operands[2];
            }
            twin_slot(output_slot, (const double*)output_data, rows, 0.0, 1);
        }

        extern "C" __global__ void twin_scalar_reference(
            int family, int opcode, int arity, int rows, const double* a, const double* b, double* values, int* valid)
        {
            for (int row = blockIdx.x * blockDim.x + threadIdx.x; row < rows; row += gridDim.x * blockDim.x)
            {
                MathBlockSlot first;
                MathBlockSlot second;
                MathBlockSlot output;
                twin_slot(&first, 0, 0, a[row], isfinite(a[row]) ? 1 : 0);
                twin_slot(&second, 0, 0, arity == 2 ? b[row] : 0.0, arity == 2 ? (isfinite(b[row]) ? 1 : 0) : 1);
                twin_slot(&output, 0, 0, 0.0, 1);
                const MathBlockSlot* inputs[2] = { &first, &second };
                mathblocks_operation_dispatch(family, opcode, inputs, arity, &output);
                values[row] = output.valid ? output.scalar_value : 0.0;
                valid[row] = output.valid ? 1 : 0;
            }
        }
        """;
#pragma warning restore MA0136
}
