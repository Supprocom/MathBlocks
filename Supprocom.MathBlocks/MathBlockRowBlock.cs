namespace Supprocom.MathBlocks;

// The rows of one call of a row kernel.
internal readonly ref struct MathBlockRowBlock
{
    internal enum EvaluationMode
    {
        VectorOperation = 0,
        ElementwiseForm = 1
    }

    private readonly EvaluationMode mode;

    internal MathBlockRowArgument First { get; init; }
    internal MathBlockRowArgument Second { get; init; }
    internal MathBlockRowArgument Third { get; init; }

    internal EvaluationMode Mode
    {
        get => mode;
        init => mode = value;
    }

    // An elementwise form: takes the fill where a row isn't computed. A vector operation keeps its raw result.
    internal bool IsForm
    {
        get => mode == EvaluationMode.ElementwiseForm;
        init => mode = value ? EvaluationMode.ElementwiseForm : EvaluationMode.VectorOperation;
    }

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
