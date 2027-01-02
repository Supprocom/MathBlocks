namespace Supprocom.MathBlocks;

/// <summary>Selects which side of a scalar cutoff fires a row bit.</summary>
public enum MathBlockBatchComparisonSide
{
    /// <summary>Fires when the row value is greater than or equal to the cutoff.</summary>
    GreaterOrEqual = 0,

    /// <summary>Fires when the row value is strictly greater than the cutoff.</summary>
    GreaterThan = 1,

    /// <summary>Fires when the row value is less than or equal to the cutoff.</summary>
    LessOrEqual = 2,

    /// <summary>Fires when the row value is strictly less than the cutoff.</summary>
    LessThan = 3
}
