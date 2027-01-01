namespace Supprocom.MathBlocks;

/// <summary>The parts of one input form that a constant value is read from.</summary>
internal interface IMathBlockValueSource<TItem>
{
    /// <summary>The start of an error message about this form.</summary>
    string Subject { get; }

    /// <summary>The error for a part of this form that is invalid.</summary>
    FormatException Invalid(string noun) => new($"{Subject} {noun} is invalid.");

    /// <summary>Reads a float.</summary>
    float Number(TItem item);

    /// <summary>Reads an integer.</summary>
    int Integer(TItem item);

    /// <summary>Reads a Boolean.</summary>
    bool Boolean(TItem item);

    /// <summary>The children of an item that has to be the named value application with this many children.</summary>
    TItem[] Application(TItem item, string symbol, string noun, int length);

    /// <summary>The shape of a matrix and the index of the child that holds its first element.</summary>
    (int Rows, int Columns, int First) MatrixShape(TItem[] children, string noun);
}
