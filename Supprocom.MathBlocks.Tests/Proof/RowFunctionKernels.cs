using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The consumer-owned kernels of the L2 proof, assembled per row function from one template. The parity kernel runs the row function and the elementwise row function for the
/// same source in both opcode encodings. The timing kernel runs the row function and the baseline kernel runs the same arithmetic inline; both write the value and a validity
/// flag per row with a grid-stride loop, so they move the same bytes.
/// </summary>
internal static class RowFunctionKernels
{
    /// <summary>The number of values that each row of the row-sum kernels adds.</summary>
    internal const int SumCount = 8;

    /// <summary>Gets the source of every kernel, to be compiled after the device module.</summary>
    internal static string Source()
    {
        var text = new StringBuilder();
        for (var index = 0; index < RowFunctionOp.All.Length; index++)
        {
            var function = RowFunctionOp.All[index];
            var arguments = function.Arity == 1 ? "a[row], fill, &value" : "a[row], b[row], fill, &value";
            AppendTiming(text, function.Name, arguments, function.Baseline);
        }

        AppendUnifiedParity(text);
        AppendSum(text);
        return text.ToString();
    }

    // NVRTC ignores source line endings; the kernel text is not a fingerprinted fixture.
#pragma warning disable MA0136
    // One parity kernel dispatches the requested row function and compares both opcode encodings via a non-unrolled loop so NVRTC compiles mathblocks_elementwise_row once.
    private static void AppendUnifiedParity(StringBuilder text)
    {
        text.Append("""
            extern "C" __global__ void proof_parity(
                int op_index, int rows, float fill, int source, const float* a, const float* b,
                float* row_values, int* row_valid, float* narrow_values, int* narrow_valid, float* wide_values, int* wide_valid)
            {
                for (int row = blockIdx.x * blockDim.x + threadIdx.x; row < rows; row += gridDim.x * blockDim.x)
                {
                    float value = 0.0f;
                    bool ok = false;
                    switch (op_index)
                    {
                        case 0: ok = mathblocks_row_absolute(a[row], fill, &value); break;
                        case 1: ok = mathblocks_row_add(a[row], b[row], fill, &value); break;
                        case 2: ok = mathblocks_row_subtract(a[row], b[row], fill, &value); break;
                        case 3: ok = mathblocks_row_multiply(a[row], b[row], fill, &value); break;
                        case 4: ok = mathblocks_row_divide(a[row], b[row], fill, &value); break;
                        case 5: ok = mathblocks_row_square_root(a[row], fill, &value); break;
                        default: break;
                    }
                    row_values[row] = value;
                    row_valid[row] = ok ? 1 : 0;

                    #pragma unroll 1
                    for (int pass = 0; pass < 4; ++pass)
                    {
                        int opcode = (pass < 2 ? 0 : 1024) + 2 * source + (pass & 1);
                        float out_value = 0.0f;
                        bool pass_ok = mathblocks_elementwise_row(opcode, a[row], b[row], 0.0f, fill, &out_value);
                        if (pass == 0)
                            narrow_values[row] = out_value;
                        else if (pass == 1)
                            narrow_valid[row] = pass_ok ? 1 : 0;
                        else if (pass == 2)
                            wide_values[row] = out_value;
                        else
                            wide_valid[row] = pass_ok ? 1 : 0;
                    }
                }
            }

            """);
    }

    // The row kernel calls the function; the baseline kernel computes the plain arithmetic and flags a finite result.
    private static void AppendTiming(StringBuilder text, string name, string arguments, string baseline)
    {
        text.Append(CultureInfo.InvariantCulture, $$"""
            extern "C" __global__ void proof_row_{{name}}(int rows, float fill, const float* a, const float* b, float* values, int* valid)
            {
                for (int row = blockIdx.x * blockDim.x + threadIdx.x; row < rows; row += gridDim.x * blockDim.x)
                {
                    float value = 0.0f;
                    bool ok = mathblocks_row_{{name}}({{arguments}});
                    values[row] = value;
                    valid[row] = ok ? 1 : 0;
                }
            }

            extern "C" __global__ void proof_base_{{name}}(int rows, float fill, const float* a, const float* b, float* values, int* valid)
            {
                for (int row = blockIdx.x * blockDim.x + threadIdx.x; row < rows; row += gridDim.x * blockDim.x)
                {
                    float value = {{baseline}};
                    values[row] = value;
                    valid[row] = isfinite(value) ? 1 : 0;
                }
            }

            """);
    }

    // The row sum adds SumCount consecutive values per row; the parity run uses the count that its caller passes, and the timing run uses SumCount.
    private static void AppendSum(StringBuilder text)
    {
        text.Append(CultureInfo.InvariantCulture, $$"""
            extern "C" __global__ void proof_row_sum(int rows, int count, float fill, const float* v, float* values, int* valid)
            {
                for (int row = blockIdx.x * blockDim.x + threadIdx.x; row < rows; row += gridDim.x * blockDim.x)
                {
                    float value = 0.0f;
                    bool ok = mathblocks_row_sum(v + (long long)row * count, count, fill, &value);
                    values[row] = value;
                    valid[row] = ok ? 1 : 0;
                }
            }

            extern "C" __global__ void proof_base_sum(int rows, int count, float fill, const float* v, float* values, int* valid)
            {
                for (int row = blockIdx.x * blockDim.x + threadIdx.x; row < rows; row += gridDim.x * blockDim.x)
                {
                    float sum = 0.0f;
                    for (int index = 0; index < count; ++index)
                        sum += v[(long long)row * count + index];
                    values[row] = sum;
                    valid[row] = isfinite(sum) ? 1 : 0;
                }
            }

            """);
    }
#pragma warning restore MA0136
}
