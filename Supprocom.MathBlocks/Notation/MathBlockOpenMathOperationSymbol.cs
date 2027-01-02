using System.Diagnostics;

namespace Supprocom.MathBlocks;

/// <summary>Identifies one operation symbol in the MathBlocks OpenMath profile.</summary>
[DebuggerDisplay("{Dictionary}:{Name}")]
internal readonly record struct MathBlockOpenMathOperationSymbol(
    string Dictionary,
    string Name);
