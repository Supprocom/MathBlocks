using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Cuda;

// Writes the CUDA source of a fused expression: a per-row __device__ function and a grid-stride kernel around it.
// Registers are named after program nodes: n<i> holds a number or scalar, b<i> a Boolean (0 or 1), c<i> a complex
// value, and r<i> the row validity of a node that a vector input reaches.
internal static class MathBlockFusedCudaSource
{
    public static string Create(MathBlockFusedExpression expression)
    {
        var program = expression.Program;
        var nodes = program.Nodes;
        var builder = new StringBuilder();
        builder.Append(MathBlockCudaFlushToZeroGuard.Text.ReplaceLineEndings("\n"));
        AppendHeader(builder, expression);

        builder.Append("__device__ void ").Append(expression.CudaFunctionName).Append("(\n")
            .Append("    const void* const* inputs,\n")
            .Append("    const float* scalars,\n")
            .Append("    const int* const* validity,\n")
            .Append("    long long row,\n")
            .Append("    float* outputs,\n")
            .Append("    int* output_validity,\n")
            .Append("    unsigned long long* invalid_accumulator)\n")
            .Append("{\n")
            .Append("    unsigned long long invalid = 0ULL;\n");

        var scalarOrdinal = 0;
        foreach (var node in expression.ScalarNodes)
        {
            builder.Append("    const float n").Append(Number(node)).Append(" = ");
            if (nodes[node].Kind == MathBlockProgramBuilder.NodeKind.Input)
                builder.Append("scalars[").Append(Number(scalarOrdinal++)).Append("];\n");
            else
                builder.Append(FormatSingle(nodes[node].Value.AsScalar())).Append(";\n");
        }

        for (var ordinal = 0; ordinal < expression.VectorInputNodes.Length; ordinal++)
        {
            var node = expression.VectorInputNodes[ordinal];
            var index = Number(ordinal);
            if (expression.Kinds[node] == MathBlockFusedKind.Number)
                builder.Append("    const float n").Append(Number(node))
                    .Append(" = ((const float*)inputs[").Append(index).Append("])[row];\n");
            else
                builder.Append("    const int b").Append(Number(node))
                    .Append(" = ((const int*)inputs[").Append(index).Append("])[row] != 0;\n");
            builder.Append("    const int r").Append(Number(node))
                .Append(" = validity == 0 || validity[").Append(index).Append("] == 0 || validity[")
                .Append(index).Append("][row] != 0;\n");
        }

        foreach (var step in expression.Steps)
            AppendStep(builder, expression, step);

        for (var index = 0; index < expression.OutputNodes.Length; index++)
        {
            var node = expression.OutputNodes[index];
            // A number output that is not finite (a NaN of any payload, or an infinity) is written as the quiet NaN 0x7fc00000: the row is invalid, and its bits no longer depend on how the device propagates a payload.
            builder.Append("    outputs[").Append(Number(index)).Append("] = ")
                .Append(expression.Kinds[node] == MathBlockFusedKind.Number
                    ? "isfinite(n" + Number(node) + ") ? n" + Number(node) + " : mathblocks_quiet_nan()"
                    : "b" + Number(node) + " ? 1.0f : 0.0f")
                .Append(";\n");
            builder.Append("    output_validity[").Append(Number(index)).Append("] = ")
                .Append(RowValidity(expression, node)).Append(";\n");
        }

        // The row's bits join the calling thread's accumulator; no atomic is issued per row.
        builder.Append("    *invalid_accumulator |= invalid;\n")
            .Append("}\n\n");

        AppendKernel(builder, expression);
        return builder.ToString();
    }

    private static void AppendHeader(StringBuilder builder, MathBlockFusedExpression expression)
    {
        var program = expression.Program;
        var nodes = program.Nodes;
        builder.Append("// MathBlocks fused expression ").Append(expression.Fingerprint).Append(".\n")
            .Append("// Program fingerprint ").Append(program.Fingerprint).Append(".\n")
            .Append("// MathBlocks CUDA source fingerprint ").Append(MathBlockCudaDeviceModule.SourceFingerprint)
            .Append(".\n")
            .Append("// Compile after the MathBlocks CUDA source (MathBlockCudaDeviceModule.Source).\n")
            .Append("// inputs[i]: const float* (Vector) or const int* of 0 and 1 (BooleanVector), one per vector\n")
            .Append("// input; pass a readable buffer for an invalid input. validity[i]: const int* of 0 and 1, or\n")
            .Append("// null when input i is valid in every row; validity itself may be null.\n");
        for (var ordinal = 0; ordinal < expression.VectorInputNodes.Length; ordinal++)
        {
            var node = expression.VectorInputNodes[ordinal];
            builder.Append("//   inputs[").Append(Number(ordinal)).Append("] '").Append(nodes[node].Name)
                .Append("' ").Append(nodes[node].Type.Kind.ToString()).Append('\n');
        }
        builder.Append("// scalars[i]: one per scalar input.\n");
        for (var ordinal = 0; ordinal < expression.ScalarInputNames.Count; ordinal++)
            builder.Append("//   scalars[").Append(Number(ordinal)).Append("] '")
                .Append(expression.ScalarInputNames[ordinal]).Append("'\n");
        builder.Append("// outputs[k] (1.0f or 0.0f for a BooleanVector output) and output_validity[k], per row:\n");
        for (var index = 0; index < expression.OutputNodes.Length; index++)
        {
            var node = expression.OutputNodes[index];
            builder.Append("//   outputs[").Append(Number(index)).Append("] '").Append(expression.OutputNames[index])
                .Append("' ").Append(nodes[node].Type.Kind.ToString()).Append('\n');
        }
        builder.Append("// invalid_mask: bit k is set when operation node k produces a nonfinite row:\n");
        for (var bit = 0; bit < expression.Steps.Length; bit++)
        {
            var step = expression.Steps[bit];
            builder.Append("//   bit ").Append(Number(bit)).Append(" node ").Append(Number(step.Node)).Append(' ')
                .Append(step.Operation.Identity).Append('\n');
        }
    }

    private static void AppendStep(StringBuilder builder, MathBlockFusedExpression expression, MathBlockFusedExpression.Step step)
    {
        var node = Number(step.Node);
        var arguments = new string[step.Arguments.Length];
        for (var index = 0; index < arguments.Length; index++)
            arguments[index] = Register(expression, step.Arguments[index]);
        builder.Append("    // node ").Append(node).Append(' ').Append(step.Operation.Identity).Append('\n');
        var bit = "0x" + (1ul << expression.MaskBit(step.Node)).ToString("x", CultureInfo.InvariantCulture) + "ULL";
        AppendScalarInputChecks(builder, expression, step, bit);
        if (step.Operation.IsElementwise)
        {
            AppendElementwiseStep(builder, expression, step, arguments);
            return;
        }
        var expressionText = MathBlockFusedOperations.CudaExpression(step.Operation.Opcode, arguments);
        switch (step.Operation.Result)
        {
            case MathBlockFusedKind.Number:
                builder.Append("    const float n").Append(node).Append(" = ").Append(expressionText).Append(";\n")
                    .Append("    if (!isfinite(n").Append(node).Append(")) invalid |= ").Append(bit).Append(";\n");
                break;
            case MathBlockFusedKind.Flag:
                builder.Append("    const int b").Append(node).Append(" = ").Append(expressionText).Append(";\n");
                break;
            default:
                builder.Append("    const MathBlockComplexValue c").Append(node).Append(" = ").Append(expressionText)
                    .Append(";\n")
                    .Append("    if (!isfinite(c").Append(node).Append(".real) || !isfinite(c").Append(node)
                    .Append(".imaginary)) invalid |= ").Append(bit).Append(";\n");
                break;
        }
        if (expression.ContributingInputs(step.Node) != 0)
            AppendRowValidity(builder, expression, step, null);
    }

    // A scalar input that is not finite is invalid on CoreCLR, and so is every node that takes it. Arithmetic with it gives a value that is not
    // finite, which sets the node's mask bit; vector.power's exponent (0.5 to +infinity is 0) and the scalars of an elementwise node (its fill,
    // and the arguments its isfinite test reads) can leave no such value, so they set the bit themselves.
    private static void AppendScalarInputChecks(
        StringBuilder builder,
        MathBlockFusedExpression expression,
        MathBlockFusedExpression.Step step,
        string bit)
    {
        int[] arguments = step.Operation.IsElementwise ? step.Arguments
            : step.Operation.Opcode == MathBlockFusedOpcode.VectorPower ? [step.Arguments[1]]
            : [];
        for (var index = 0; index < arguments.Length; index++)
        {
            var argument = arguments[index];
            var repeated = false;
            for (var earlier = 0; earlier < index; earlier++)
                repeated |= arguments[earlier] == argument;
            if (!repeated && expression.Kinds[argument] == MathBlockFusedKind.Scalar &&
                expression.Program.Nodes[argument].Kind == MathBlockProgramBuilder.NodeKind.Input)
                builder.Append("    if (!isfinite(n").Append(Number(argument)).Append(")) invalid |= ").Append(bit).Append(";\n");
        }
    }

    // An elementwise row: k<i> is whether the source's per-row device function (the one the elementwise kernel
    // calls) computed the row, v<i> its value. A form selects the fill where k<i> is 0 and is valid only where it is
    // 1; its values stay finite, so only a scalar input that is not finite sets its mask bit. The sibling's row is k<i> itself.
    private static void AppendElementwiseStep(
        StringBuilder builder,
        MathBlockFusedExpression expression,
        MathBlockFusedExpression.Step step,
        string[] arguments)
    {
        var node = Number(step.Node);
        var sourceArity = step.ElementwiseLift.Source.Arity;
        var sourceArguments = new string[MathBlockFusedOperations.CudaRowSourceSlots];
        for (var index = 0; index < sourceArguments.Length; index++)
            sourceArguments[index] = index < sourceArity ? arguments[index] : "0.0f";
        // The converged flag is the kernel's: a row that does not converge is recorded under the form's contract opcode (2 * source +
        // sibling), as mathblocks_elementwise_run records it, so the module's counters hold the same counts as CoreCLR's.
        var sibling = step.Operation.Opcode == MathBlockFusedOpcode.ElementwiseValidity;
        var form = 2 * step.Operation.ElementwiseSource + (sibling ? 1 : 0);
        builder.Append("    float v").Append(node).Append(" = 0.0f;\n")
            .Append("    bool g").Append(node).Append(" = true;\n")
            .Append("    const int k").Append(node).Append(" = ")
            .Append(MathBlockFusedOperations.CudaElementwiseRow(
                step.Operation.ElementwiseSource,
                arguments.AsSpan(0, sourceArity),
                sourceArguments,
                "&v" + node,
                "&g" + node))
            .Append(";\n")
            .Append("    if (!g").Append(node).Append(") mathblocks_nonconvergence_record_elementwise(")
            .Append(Number(form)).Append(");\n");
        if (sibling)
        {
            builder.Append("    const int b").Append(node).Append(" = k").Append(node).Append(";\n");
            AppendRowValidity(builder, expression, step, null);
        }
        else
        {
            builder.Append("    const float n").Append(node).Append(" = ")
                .Append(MathBlockFusedOperations.CudaFillSelect("k" + node, "v" + node, arguments[^1]))
                .Append(";\n");
            AppendRowValidity(builder, expression, step, "k" + node);
        }
    }

    // r<i>: the AND of the row validity of the arguments that a vector input reaches, and of the computed flag of
    // an elementwise form.
    private static void AppendRowValidity(
        StringBuilder builder,
        MathBlockFusedExpression expression,
        MathBlockFusedExpression.Step step,
        string? computed)
    {
        builder.Append("    const int r").Append(Number(step.Node)).Append(" = ");
        var first = true;
        foreach (var argument in step.Arguments)
        {
            if (expression.ContributingInputs(argument) == 0)
                continue;
            if (!first)
                builder.Append(" & ");
            builder.Append('r').Append(Number(argument));
            first = false;
        }
        if (computed is not null)
            builder.Append(first ? "" : " & ").Append(computed);
        builder.Append(";\n");
    }

    private static void AppendKernel(StringBuilder builder, MathBlockFusedExpression expression)
    {
        var outputCount = Number(expression.OutputNodes.Length);
        builder.Append("extern \"C\" __global__ void ").Append(expression.CudaKernelName).Append("(\n")
            .Append("    const void* const* inputs,\n")
            .Append("    const float* scalars,\n")
            .Append("    const int* const* validity,\n")
            .Append("    long long rows,\n")
            .Append("    void* const* outputs,\n")
            .Append("    int* const* output_validity,\n")
            .Append("    unsigned long long* invalid_mask)\n")
            .Append("{\n")
            .Append("    unsigned long long invalid_bits = 0ULL;\n")
            .Append("    for (long long row = (long long)blockIdx.x * blockDim.x + threadIdx.x; row < rows;\n")
            .Append("         row += (long long)gridDim.x * blockDim.x)\n")
            .Append("    {\n")
            .Append("        float values[").Append(outputCount).Append("];\n")
            .Append("        int row_validity[").Append(outputCount).Append("];\n")
            .Append("        ").Append(expression.CudaFunctionName)
            .Append("(inputs, scalars, validity, row, values, row_validity, &invalid_bits);\n");
        for (var index = 0; index < expression.OutputNodes.Length; index++)
        {
            var output = Number(index);
            builder.Append(expression.Kinds[expression.OutputNodes[index]] == MathBlockFusedKind.Number
                    ? "        ((float*)outputs[" + output + "])[row] = values[" + output + "];\n"
                    : "        ((int*)outputs[" + output + "])[row] = values[" + output + "] != 0.0f;\n")
                .Append("        output_validity[").Append(output).Append("][row] = row_validity[")
                .Append(output).Append("];\n");
        }
        // The loop has no early exit, so every thread reaches the OR-tree. A whole warp ORs its 64-bit value with a
        // shuffle tree and lane 0 issues the only atomic. The last warp of a block whose size is not a multiple of 32
        // has lanes that do not exist, so the full mask is not valid there: each of its threads issues its own atomic
        // (at most 31 per block, whatever the data).
        builder.Append("    }\n")
            .Append("    const unsigned int warp_start = threadIdx.x & ~31u;\n")
            .Append("    if (warp_start + 32u <= blockDim.x)\n")
            .Append("    {\n")
            .Append("        for (int offset = 16; offset > 0; offset >>= 1)\n")
            .Append("            invalid_bits |= __shfl_xor_sync(0xffffffffu, invalid_bits, offset);\n")
            .Append("        if ((threadIdx.x & 31u) == 0u && invalid_bits != 0ULL)\n")
            .Append("            atomicOr(invalid_mask, invalid_bits);\n")
            .Append("    }\n")
            .Append("    else if (invalid_bits != 0ULL)\n")
            .Append("        atomicOr(invalid_mask, invalid_bits);\n")
            .Append("}\n");
    }

    private static string Register(MathBlockFusedExpression expression, int node) =>
        expression.Kinds[node] switch
        {
            MathBlockFusedKind.Number or MathBlockFusedKind.Scalar => "n" + Number(node),
            MathBlockFusedKind.Flag => "b" + Number(node),
            _ => "c" + Number(node)
        };

    // A node reached by no vector input has no row validity register and is valid in every row.
    private static string RowValidity(MathBlockFusedExpression expression, int node) =>
        expression.ContributingInputs(node) != 0 ? "r" + Number(node) : "1";

    private static string FormatSingle(float value) =>
        "__int_as_float((int)0x" +
        Math.ToBits(value).ToString("x8", CultureInfo.InvariantCulture) + "U)";

    private static string Number(int value) => value.ToString(CultureInfo.InvariantCulture);
}
