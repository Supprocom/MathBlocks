namespace Supprocom.MathBlocks;

/// <summary>Identifies the role of one step inside a <see cref="MathBlockBatchFormula"/>.</summary>
public enum MathBlockBatchStepKind
{
    /// <summary>Reads an input column with an optional non-negative row lag.</summary>
    Column = 0,

    /// <summary>Broadcasts a finite scalar constant across every evaluated row.</summary>
    Constant = 1,

    /// <summary>Applies a standard MathBlocks row or trailing-window operation to earlier step outputs.</summary>
    Operation = 2
}
