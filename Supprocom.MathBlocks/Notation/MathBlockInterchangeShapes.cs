namespace Supprocom.MathBlocks;

/// <summary>The counts that the interchange forms fix, shared by the OpenMath and formula readers.</summary>
internal static class MathBlockInterchangeShapes
{
    /// <summary>The objects a document root holds.</summary>
    internal static readonly string[] RootChildren = ["object"];

    /// <summary>OMATTR: the attribute pairs and the attributed object.</summary>
    internal static readonly string[] AttributionChildren = ["attribute pairs", "attributed object"];

    /// <summary>A share reference that holds only its number sign.</summary>
    internal const string ReferencePrefix = "#";

    /// <summary>A complex value: the symbol, the real part and the imaginary part.</summary>
    internal static readonly string[] ComplexChildren = ["symbol", "real part", "imaginary part"];

    /// <summary>A point: the symbol and the two coordinates.</summary>
    internal static readonly string[] PointChildren = ["symbol", "x", "y"];

    /// <summary>A graph edge: the symbol, the source, the target and the weight.</summary>
    internal static readonly string[] EdgeChildren = ["symbol", "source", "target", "weight"];

    /// <summary>A run: the symbol and its three values.</summary>
    internal static readonly string[] RunChildren = ["symbol", "start", "length", "value"];

    /// <summary>An input node, a constant node and an output: the symbol and two items.</summary>
    internal static readonly string[] NodeChildren = ["symbol", "first item", "second item"];

    /// <summary>A type: the symbol and four items.</summary>
    internal static readonly string[] TypeChildren = ["symbol", "kind", "unit", "rows", "columns"];

    /// <summary>A unit: the symbol and four exponents.</summary>
    internal static readonly string[] UnitChildren = ["symbol", "first exponent", "second exponent", "third exponent", "fourth exponent"];

    /// <summary>A rational: the symbol, the numerator and the denominator.</summary>
    internal static readonly string[] RationalChildren = ["symbol", "numerator", "denominator"];

    /// <summary>The program application: the symbol, the nodes and the outputs.</summary>
    internal const int ProgramChildCount = 3;

    /// <summary>The position of the nodes and of the outputs in the program application.</summary>
    internal const int ProgramNodesPosition = 1, ProgramOutputsPosition = 2;

    /// <summary>The operands of a unary and of a binary minus.</summary>
    // UGG override: UGG7001
    // Why: the operand counts of unary and binary minus in the notation.
    internal const int UnaryArity = 1, BinaryArity = 2;

    /// <summary>The outputs of a formula annotation.</summary>
    internal const int AnnotationOutputCount = 1;

    /// <summary>The hexadecimal digits of an IEEE double.</summary>
    internal const int HexDoubleDigits = sizeof(ulong) * 2;

    // UGG override: UGG7001
    // Why: the fewest items each form has; the format fixes them, and fewer items are not that form.
    internal const int
        MatrixHeadCount = 3, // the symbol, the rows and the columns
        GraphHeadCount = 2, // the symbol and the vertex count
        ProgramPrefixCount = 2; // the symbol and at least one more item
}
