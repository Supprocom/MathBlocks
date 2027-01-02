using System.Diagnostics;

namespace Supprocom.MathBlocks;

/// <summary>Describes one standard operation in an OpenMath profile.</summary>
[DebuggerDisplay("{Operation.Identity}: {Symbol.Dictionary}:{Symbol.Name}")]
internal sealed class MathBlockOpenMathOperationDefinition
{
    internal MathBlockOpenMathOperationDefinition(
        MathBlockOperation operation,
        MathBlockOpenMathOperationSymbol symbol)
    {
        Operation = operation;
        Symbol = symbol;
    }

    /// <summary>Gets the exact standard operation instance.</summary>
    public MathBlockOperation Operation { get; }

    /// <summary>Gets the operation identity.</summary>
    public string Identity => Operation.Identity;

    /// <summary>Gets the operation arity.</summary>
    public int Arity => Operation.Arity;

    /// <summary>Gets the profile symbol.</summary>
    public MathBlockOpenMathOperationSymbol Symbol { get; }
}
