using System.Diagnostics;

namespace Supprocom.MathBlocks;

/// <summary>Describes one formula-interchange failure.</summary>
[DebuggerDisplay("{Code}: {Message}")]
public sealed class MathBlockFormulaDiagnostic
{
    internal MathBlockFormulaDiagnostic(
        MathBlockFormulaDiagnosticCode code,
        string message,
        int? line = null,
        int? column = null)
    {
        Code = code;
        Message = message;
        Line = line;
        Column = column;
    }

    /// <summary>Gets the stable machine-readable code.</summary>
    public MathBlockFormulaDiagnosticCode Code { get; }

    /// <summary>Gets the invariant English message.</summary>
    public string Message { get; }

    /// <summary>Gets the one-based source line when it is available.</summary>
    public int? Line { get; }

    /// <summary>Gets the one-based source column when it is available.</summary>
    public int? Column { get; }

    /// <inheritdoc />
    public override string ToString() => string.Concat(Code, ": ", Message);
}
