namespace Supprocom.MathBlocks;

// The precisions each operation supports, by operation identity, and the check that a program, fused expression or execution path only asks for
// a precision every one of its operations supports.
//
// Every operation supports Single. Double is enabled per operation by adding its identity to DoubleOperations once its
// Double implementation and verification are complete; until then Double is rejected for every operation. A rejected operation never runs in Single.
internal static class MathBlockPrecisionSupport
{
    // The operations that support Double, besides Single: none yet.
    private static readonly HashSet<string> DoubleOperations = new(StringComparer.Ordinal);

    // Whether the operation supports the precision.
    internal static bool Supports(string operationIdentity, MathBlockPrecision precision)
    {
        ArgumentNullException.ThrowIfNull(operationIdentity);
        return precision switch
        {
            MathBlockPrecision.Single => true,
            MathBlockPrecision.Double => DoubleOperations.Contains(operationIdentity),
            _ => false
        };
    }

    // Throws when the operation does not support the precision; the message names the operation and the precision. It does not allocate when it passes.
    internal static void Require(string operationIdentity, MathBlockPrecision precision)
    {
        if (!Supports(operationIdentity, precision))
            throw new NotSupportedException($"The operation '{operationIdentity}' does not support {precision} precision.");
    }

    // The same for a program: the precision must be supported by every operation node, and the constants of the program must have it.
    internal static void Require(MathBlockProgram program, MathBlockPrecision precision)
    {
        ArgumentNullException.ThrowIfNull(program);
        foreach (var node in program.PlanNodes)
        {
            if (node.OperationIdentity is { } identity)
                Require(identity, precision);
            if (node.Kind == MathBlockProgramNodeKind.Constant)
                RequireValue(node.Value, precision);
        }
    }

    // The values of one evaluation must all be of the precision the evaluation asks for.
    internal static void RequireValues(IEnumerable<MathBlockValue> values, MathBlockPrecision precision)
    {
        ArgumentNullException.ThrowIfNull(values);
        foreach (var value in values)
            RequireValue(value, precision);
    }

    // The same for a list, without an enumerator.
    internal static void RequireValues(IReadOnlyList<MathBlockValue> values, MathBlockPrecision precision)
    {
        ArgumentNullException.ThrowIfNull(values);
        for (var index = 0; index < values.Count; index++)
            RequireValue(values[index], precision);
    }

    // The same for a span, without allocating.
    internal static void RequireValues(ReadOnlySpan<MathBlockValue> values, MathBlockPrecision precision)
    {
        for (var index = 0; index < values.Length; index++)
            RequireValue(values[index], precision);
    }

    // A Boolean or a Boolean vector holds no numbers, so it belongs to an evaluation of either precision.
    internal static void RequireValue(MathBlockValue value, MathBlockPrecision precision)
    {
        if (value.Type.Kind is MathBlockValueKind.Boolean or MathBlockValueKind.BooleanVector)
            return;
        if (value.Precision != precision)
        {
            throw new ArgumentException(
                $"A {value.Precision} value was given to an evaluation in {precision} precision; one evaluation has one precision.");
        }
    }
}
