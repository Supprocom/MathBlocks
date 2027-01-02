namespace Supprocom.MathBlocks;

/// <summary>Identifies a binary row operation evaluated across shared-child pairs directly into packed fire bitsets.</summary>
public enum MathBlockSharedPairOperation
{
    /// <summary>Elementwise sum <c>a + b</c>.</summary>
    Add = 0,

    /// <summary>Elementwise difference <c>a - b</c>.</summary>
    Subtract = 1,

    /// <summary>Elementwise product <c>a * b</c>.</summary>
    Multiply = 2,

    /// <summary>Elementwise quotient <c>a / b</c>.</summary>
    Divide = 3,

    /// <summary>Elementwise minimum matching IEEE 754 total-zero semantics.</summary>
    Minimum = 4,

    /// <summary>Elementwise maximum matching IEEE 754 total-zero semantics.</summary>
    Maximum = 5,

    /// <summary>Elementwise comparison <c>a &gt; b</c> producing <c>1</c> or <c>0</c>.</summary>
    GreaterThan = 6,

    /// <summary>Elementwise comparison <c>a &lt; b</c> producing <c>1</c> or <c>0</c>.</summary>
    LessThan = 7,

    /// <summary>Elementwise comparison <c>a == b</c> producing <c>1</c> or <c>0</c>.</summary>
    Equal = 8
}
