namespace Supprocom.MathBlocks;

/// <summary>The counts that the interchange forms fix, shared by the OpenMath and formula readers.</summary>
internal static class MathBlockInterchangeShapes
{
    /// <summary>The objects a document root holds.</summary>
    internal const int RootChildCount = 1;

    /// <summary>OMATTR: the attribute pairs and the attributed object.</summary>
    internal const int AttributionChildCount = 2;

    /// <summary>A share reference that holds only its number sign.</summary>
    internal const int ReferencePrefixLength = 1;

    /// <summary>A complex value: the symbol, the real part and the imaginary part.</summary>
    internal const int ComplexChildCount = 3;

    /// <summary>A point: the symbol and the two coordinates.</summary>
    internal const int PointChildCount = 3;

    /// <summary>A graph edge: the symbol, the source, the target and the weight.</summary>
    internal const int EdgeChildCount = 4;

    /// <summary>A run: the symbol and its three values.</summary>
    internal const int RunChildCount = 4;

    /// <summary>An input node, a constant node and an output: the symbol and two items.</summary>
    internal const int NodeChildCount = 3;

    /// <summary>A type: the symbol and four items.</summary>
    internal const int TypeChildCount = 5;

    /// <summary>A unit: the symbol and four exponents.</summary>
    internal const int UnitChildCount = 5;

    /// <summary>A rational: the symbol, the numerator and the denominator.</summary>
    internal const int RationalChildCount = 3;

    /// <summary>The program application: the symbol, the nodes and the outputs.</summary>
    internal const int ProgramChildCount = 3;

    /// <summary>The position of the nodes and of the outputs in the program application.</summary>
    internal const int ProgramNodesPosition = 1, ProgramOutputsPosition = 2;

    /// <summary>The operands of a unary and of a binary minus.</summary>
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
