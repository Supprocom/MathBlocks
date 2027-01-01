namespace Supprocom.MathBlocks;

// What a step of a row program reads or writes: one number for all rows, a column that is read where it lies, a whole
// result with its own array, or else a register that holds the rows of one block.
internal sealed class MathBlockRowValue
{
    internal MathBlockRowValue()
    {
    }

    internal MathBlockRowValue(float number) => Number = number;

    internal MathBlockRowValue(ReadOnlyMemory<float> column) => NumberColumn = column;

    internal MathBlockRowValue(ReadOnlyMemory<bool> column)
    {
        FlagColumn = column;
        IsFlag = true;
    }

    internal float Number { get; }

    internal ReadOnlyMemory<float> NumberColumn { get; }

    internal ReadOnlyMemory<bool> FlagColumn { get; }

    // The arrays of a result that is needed whole.
    internal float[]? NumberArray { get; set; }

    internal bool[]? FlagArray { get; set; }

    internal bool IsFlag { get; set; }

    // The step that writes the value, or -1 for a number or a column.
    internal int Step { get; set; } = -1;

    internal int Register { get; set; } = -1;

    internal int LastReader { get; set; } = -1;
}
