namespace Supprocom.MathBlocks;

// The rows of one call of a row kernel.
internal readonly ref struct MathBlockRowBlock
{
    internal MathBlockRowArgument First { get; init; }
    internal MathBlockRowArgument Second { get; init; }
    internal MathBlockRowArgument Third { get; init; }

    // An elementwise form: takes the fill where a row isn't computed. A vector operation keeps its raw result.
    internal bool IsForm { get; init; }

    // Written where a form's row isn't computed.
    internal float Fill { get; init; }

    // An argument comes from a step that failed in this block, so it can hold infinities and NaN.
    internal bool ArgumentsMayFail { get; init; }

    // The result; empty if only the flags are wanted.
    internal Span<float> Numbers { get; init; }

    // The result of a comparison or logic; else whether each row is computed, or empty.
    internal Span<bool> Flags { get; init; }

    internal MathBlockDomainContext Domain { get; init; }

    internal int Rows => Numbers.IsEmpty ? Flags.Length : Numbers.Length;
}
