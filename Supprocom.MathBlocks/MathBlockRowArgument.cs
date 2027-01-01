namespace Supprocom.MathBlocks;

// One argument of a row kernel: a column of numbers, a column of flags, or one number for all rows.
internal readonly ref struct MathBlockRowArgument
{
    internal MathBlockRowArgument(ReadOnlySpan<float> numbers) => Numbers = numbers;

    internal MathBlockRowArgument(ReadOnlySpan<bool> flags) => Flags = flags;

    internal MathBlockRowArgument(float number) => Number = number;

    internal ReadOnlySpan<float> Numbers { get; }

    internal ReadOnlySpan<bool> Flags { get; }

    internal float Number { get; }

    // Whether the numbers differ by row. A column of no rows reads as a number, and no loop reads it.
    internal bool IsColumn => !Numbers.IsEmpty;

    internal float this[int row] => Numbers.IsEmpty ? Number : Numbers[row];

    // The argument that a vector, Boolean vector or scalar value is.
    internal static MathBlockRowArgument Of(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Vector => new(value.AsVector().Span),
        MathBlockValueKind.BooleanVector => new(value.AsBooleanVector().Span),
        _ => new(value.AsScalar())
    };

    // The same argument for a part of the rows.
    internal MathBlockRowArgument Slice(int start, int length)
    {
        if (!Flags.IsEmpty)
            return new(Flags.Slice(start, length));
        return Numbers.IsEmpty ? this : new(Numbers.Slice(start, length));
    }
}
