using System.Diagnostics.CodeAnalysis;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks;

// The pointwise operations a fused expression evaluates per row. Each CoreCLR row function is the per-element
// function the operation's own evaluator maps over its vector, and each CUDA expression is the per-element code of
// the operation's case in its family dispatcher, with the same device functions and rounding intrinsics.
internal static class MathBlockFusedOperations
{
    private const MathBlockFusedKind Number = MathBlockFusedKind.Number;
    private const MathBlockFusedKind Scalar = MathBlockFusedKind.Scalar;
    private const MathBlockFusedKind Flag = MathBlockFusedKind.Flag;
    private const MathBlockFusedKind Complex = MathBlockFusedKind.Complex;

    private static readonly MathBlockFusedOperation[] operations = [.. CreatePointwiseOperations(), .. CreateElementwiseOperations()];

    private static MathBlockFusedOperation[] CreatePointwiseOperations() =>
    [
        new("vector.absolute@1", "scalar.absolute@1", MathBlockFusedOpcode.VectorAbsolute, Number, Number),
        new("vector.add-scalar@1", "scalar.add@1", MathBlockFusedOpcode.VectorAddScalar, Number, Number, Scalar),
        new("vector.add@1", "scalar.add@1", MathBlockFusedOpcode.VectorAdd, Number, Number, Number),
        new("vector.subtract@1", "scalar.subtract@1", MathBlockFusedOpcode.VectorSubtract, Number, Number, Number),
        new("vector.multiply@1", "scalar.multiply@1", MathBlockFusedOpcode.VectorMultiply, Number, Number, Number),
        new("vector.divide@1", "scalar.divide@1", MathBlockFusedOpcode.VectorDivide, Number, Number, Number),
        new("vector.scale@1", "scalar.multiply@1", MathBlockFusedOpcode.VectorScale, Number, Number, Scalar),
        new("vector.sign@1", "scalar.sign@1", MathBlockFusedOpcode.VectorSign, Number, Number),
        new("vector.positive-part@1", "scalar.positive-part@1", MathBlockFusedOpcode.VectorPositivePart, Number, Number),
        new("vector.square@1", "scalar.square@1", MathBlockFusedOpcode.VectorSquare, Number, Number),
        new("vector.square-root@1", "scalar.square-root@1", MathBlockFusedOpcode.VectorSquareRoot, Number, Number),
        new("vector.exponential@1", "scalar.exponential@1", MathBlockFusedOpcode.VectorExponential, Number, Number),
        new("vector.natural-logarithm@1", "scalar.natural-logarithm@1", MathBlockFusedOpcode.VectorNaturalLogarithm, Number, Number),
        new("vector.power@1", "scalar.power@1", MathBlockFusedOpcode.VectorPower, Number, Number, Scalar),
        new("vector.equal@1", "scalar.equal@1", MathBlockFusedOpcode.VectorEqual, Flag, Number, Number),
        new("vector.less-than@1", "scalar.less-than@1", MathBlockFusedOpcode.VectorLessThan, Flag, Number, Number),
        new("vector.greater-than@1", "scalar.greater-than@1", MathBlockFusedOpcode.VectorGreaterThan, Flag, Number, Number),
        new("vector.select@1", "scalar.select@1", MathBlockFusedOpcode.VectorSelect, Number, Flag, Number, Number),
        new("boolean-vector.and@1", "boolean.and@1", MathBlockFusedOpcode.BooleanVectorAnd, Flag, Flag, Flag),
        new("boolean-vector.or@1", "boolean.or@1", MathBlockFusedOpcode.BooleanVectorOr, Flag, Flag, Flag),
        new("boolean-vector.xor@1", "boolean.xor@1", MathBlockFusedOpcode.BooleanVectorXor, Flag, Flag, Flag),
        new("boolean-vector.not@1", "boolean.not@1", MathBlockFusedOpcode.BooleanVectorNot, Flag, Flag),
        new("complex-vector.create@1", null, MathBlockFusedOpcode.ComplexVectorCreate, Complex, Number, Number),
        new("complex-vector.real@1", null, MathBlockFusedOpcode.ComplexVectorReal, Number, Complex),
        new("complex-vector.imaginary@1", null, MathBlockFusedOpcode.ComplexVectorImaginary, Number, Complex),
        new("complex-vector.magnitude@1", "complex.magnitude@1", MathBlockFusedOpcode.ComplexVectorMagnitude, Number, Complex)
    ];

    // The elementwise.* forms and elementwise-valid.* siblings, from the CUDA elementwise catalog: contract opcode
    // 2 * source + sibling.
    private static MathBlockFusedOperation[] CreateElementwiseOperations() =>
        MathBlockCollectionPrimitives.Map(
            ElementwiseCudaBlockCatalog.Features,
            feature => new MathBlockFusedOperation(feature.Identity, feature.Opcode / 2, feature.Opcode % 2 != 0));

    private static readonly Dictionary<string, MathBlockFusedOperation> byIdentity = CreateIndex();

    // Pointwise operations whose output row count differs from their input row count, so row t of the output is
    // not a function of row t of the inputs.
    private static readonly Dictionary<string, string> excluded = new(StringComparer.Ordinal)
    {
        ["vector.append@1"] = "its output has one more row than its input",
        ["polynomial.derivative@1"] = "its output has one row fewer than its input"
    };

    public static IReadOnlyList<MathBlockFusedOperation> All => operations;

    public static Dictionary<string, string> Excluded => excluded;

    public static bool TryResolve(string identity, [NotNullWhen(true)] out MathBlockFusedOperation? operation) =>
        byIdentity.TryGetValue(identity, out operation);

    public static float EvaluateNumber(MathBlockFusedOpcode opcode, float first, float second) => opcode switch
    {
        // Each case is the function the operation's CoreCLR evaluator applies to every element.
        MathBlockFusedOpcode.VectorAbsolute => Math.Abs(first),
        MathBlockFusedOpcode.VectorAddScalar => first + second,
        MathBlockFusedOpcode.VectorAdd => MathBlockScalar.Add(first, second),
        MathBlockFusedOpcode.VectorSubtract => MathBlockScalar.Subtract(first, second),
        MathBlockFusedOpcode.VectorMultiply => MathBlockScalar.Multiply(first, second),
        MathBlockFusedOpcode.VectorDivide => MathBlockScalar.Divide(first, second),
        MathBlockFusedOpcode.VectorScale => first * second,
        MathBlockFusedOpcode.VectorSign => Math.Sign(first),
        MathBlockFusedOpcode.VectorPositivePart => Math.Max(first, 0f),
        MathBlockFusedOpcode.VectorSquare => first * first,
        MathBlockFusedOpcode.VectorSquareRoot => Math.Sqrt(first),
        MathBlockFusedOpcode.VectorExponential => MathBlockScalar.Exponential(first),
        MathBlockFusedOpcode.VectorNaturalLogarithm => MathBlockScalar.NaturalLogarithm(first),
        MathBlockFusedOpcode.VectorPower => MathBlockScalar.Power(first, second),
        _ => throw new InvalidOperationException($"Fused opcode '{opcode}' does not produce a number.")
    };

    public static bool EvaluateFlag(MathBlockFusedOpcode opcode, float first, float second) => opcode switch
    {
        MathBlockFusedOpcode.VectorEqual => first == second,
        MathBlockFusedOpcode.VectorLessThan => first < second,
        MathBlockFusedOpcode.VectorGreaterThan => first > second,
        _ => throw new InvalidOperationException($"Fused opcode '{opcode}' does not compare numbers.")
    };

    public static bool EvaluateLogic(MathBlockFusedOpcode opcode, bool first, bool second) => opcode switch
    {
        MathBlockFusedOpcode.BooleanVectorAnd => first && second,
        MathBlockFusedOpcode.BooleanVectorOr => first || second,
        MathBlockFusedOpcode.BooleanVectorXor => first ^ second,
        MathBlockFusedOpcode.BooleanVectorNot => !first,
        _ => throw new InvalidOperationException($"Fused opcode '{opcode}' is not a Boolean operation.")
    };

    public static float EvaluateProjection(MathBlockFusedOpcode opcode, Complex value) => opcode switch
    {
        MathBlockFusedOpcode.ComplexVectorReal => value.Real,
        MathBlockFusedOpcode.ComplexVectorImaginary => value.Imaginary,
        MathBlockFusedOpcode.ComplexVectorMagnitude => MathBlockComplex.Magnitude(value),
        _ => throw new InvalidOperationException($"Fused opcode '{opcode}' is not a complex projection.")
    };

    // The CUDA expression for one row. Arguments are register names; the expressions mirror the per-element code
    // of the operation's dispatcher case (Vector cases 0-57, Complex cases 14-17).
    public static string CudaExpression(MathBlockFusedOpcode opcode, string[] arguments) => opcode switch
    {
        MathBlockFusedOpcode.VectorAbsolute => $"fabsf({arguments[0]})",
        MathBlockFusedOpcode.VectorAddScalar => $"__fadd_rn({arguments[0]}, {arguments[1]})",
        MathBlockFusedOpcode.VectorAdd => $"__fadd_rn({arguments[0]}, {arguments[1]})",
        MathBlockFusedOpcode.VectorSubtract => $"__fsub_rn({arguments[0]}, {arguments[1]})",
        MathBlockFusedOpcode.VectorMultiply => $"__fmul_rn({arguments[0]}, {arguments[1]})",
        MathBlockFusedOpcode.VectorDivide => $"__fdiv_rn({arguments[0]}, {arguments[1]})",
        MathBlockFusedOpcode.VectorScale => $"__fmul_rn({arguments[0]}, {arguments[1]})",
        MathBlockFusedOpcode.VectorSign => $"{arguments[0]} > 0.0f ? 1.0f : {arguments[0]} < 0.0f ? -1.0f : 0.0f",
        MathBlockFusedOpcode.VectorPositivePart => $"mathblocks_maximum({arguments[0]}, 0.0f)",
        MathBlockFusedOpcode.VectorSquare => $"__fmul_rn({arguments[0]}, {arguments[0]})",
        MathBlockFusedOpcode.VectorSquareRoot => $"mathblocks_square_root({arguments[0]})",
        MathBlockFusedOpcode.VectorExponential => $"mathblocks_exponential({arguments[0]})",
        MathBlockFusedOpcode.VectorNaturalLogarithm => $"mathblocks_natural_logarithm({arguments[0]})",
        MathBlockFusedOpcode.VectorPower => $"mathblocks_power({arguments[0]}, {arguments[1]})",
        MathBlockFusedOpcode.VectorEqual => $"{arguments[0]} == {arguments[1]}",
        MathBlockFusedOpcode.VectorLessThan => $"{arguments[0]} < {arguments[1]}",
        MathBlockFusedOpcode.VectorGreaterThan => $"{arguments[0]} > {arguments[1]}",
        MathBlockFusedOpcode.VectorSelect => $"{arguments[0]} ? {arguments[1]} : {arguments[2]}",
        MathBlockFusedOpcode.BooleanVectorAnd => $"{arguments[0]} && {arguments[1]}",
        MathBlockFusedOpcode.BooleanVectorOr => $"{arguments[0]} || {arguments[1]}",
        MathBlockFusedOpcode.BooleanVectorXor => $"{arguments[0]} != {arguments[1]}",
        MathBlockFusedOpcode.BooleanVectorNot => $"!{arguments[0]}",
        MathBlockFusedOpcode.ComplexVectorCreate => $"mathblocks_complex_make({arguments[0]}, {arguments[1]})",
        MathBlockFusedOpcode.ComplexVectorReal => $"{arguments[0]}.real",
        MathBlockFusedOpcode.ComplexVectorImaginary => $"{arguments[0]}.imaginary",
        MathBlockFusedOpcode.ComplexVectorMagnitude => $"mathblocks_complex_magnitude({arguments[0]})",
        _ => throw new InvalidOperationException($"Fused opcode '{opcode}' has no CUDA expression.")
    };

    // UGG override: UGG7001
    // Why: the source argument slots of mathblocks_elementwise_row_value in the device row function.
    internal const int CudaRowSourceSlots = 3;

    // The CUDA test of one elementwise row: every argument is finite and the source's per-row function computes it.
    // mathblocks_elementwise_row_value and mathblocks_elementwise_source_opcode are the functions the elementwise
    // kernel calls, so the row's value, computed flag and converged flag are the kernel's. A nonfinite argument (a row
    // of a node that is invalid as a whole) is not computed, as on CoreCLR, where it is not a valid scalar.
    public static string CudaElementwiseRow(
        int source,
        ReadOnlySpan<string> arguments,
        string[] sourceArguments,
        string value,
        string converged)
    {
        var text = new System.Text.StringBuilder();
        foreach (ref readonly var argument in arguments)
            text.Append("isfinite(").Append(argument).Append(") && ");
        text.Append("mathblocks_elementwise_row_value(mathblocks_elementwise_source_opcode(")
            .Append(source.ToString(System.Globalization.CultureInfo.InvariantCulture)).Append("), ")
            .Append(sourceArguments[0]).Append(", ").Append(sourceArguments[1]).Append(", ")
            .Append(sourceArguments[2]).Append(", ").Append(value).Append(", ").Append(converged).Append(')');
        return text.ToString();
    }

    // The fill select of an elementwise form row: the source value where the row is computed, the fill otherwise.
    public static string CudaFillSelect(string computed, string value, string fill) =>
        $"{computed} ? {value} : {fill}";

    private static Dictionary<string, MathBlockFusedOperation> CreateIndex()
    {
        var index = new Dictionary<string, MathBlockFusedOperation>(operations.Length, StringComparer.Ordinal);
        foreach (var operation in operations)
            index.Add(operation.Identity, operation);
        return index;
    }
}
