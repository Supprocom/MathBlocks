namespace Supprocom.MathBlocks;

/// <summary>
/// The operations that have exactly the meaning of a standard operator, one row each. The import picks the operation from this table by the
/// operator and the operand kinds, and Formula Interchange Profile 3 writes the operator of the row. The formula profile generator compiles
/// this file too.
/// </summary>
internal static class MathBlockFormulaStandardOperators
{
    /// <summary>
    /// A row. <see cref="Operands"/> has one letter per argument in the order of the operation: S number, V vector, M matrix.
    /// <see cref="IsStructured"/> says that the standard form is more than the operator applied to the same arguments.
    /// </summary>
    internal readonly record struct Row(
        string Operation,
        string Dictionary,
        string Name,
        string Operands,
        bool IsStructured,
        string Why);

    private const string PerElement =
        "Both work element by element; vectors of different lengths and a result that is not finite are invalid in the operation and undefined in the standard.";

    private const string NumberForEach = "The number is used with each element of the vector.";

    private const string SameMatrix = "The standard's operation on matrices; shapes that do not fit are invalid.";

    private const string SameReduction = "The same definition over the elements of one vector.";

    internal static readonly Row[] Rows =
    [
        new("vector.add", "arith1", "plus", "VV", false, PerElement),
        new("matrix.add", "arith1", "plus", "MM", false, SameMatrix),
        new("vector.add-scalar", "arith1", "plus", "VS", false, NumberForEach),
        new("vector.subtract", "arith1", "minus", "VV", false, PerElement),
        new("matrix.subtract", "arith1", "minus", "MM", false, SameMatrix),
        new("vector.multiply", "arith1", "times", "VV", false, PerElement),
        new("vector.scale", "arith1", "times", "VS", false, NumberForEach),
        new("matrix.scale", "arith1", "times", "MS", false, "Every element of the matrix times the number."),
        new("matrix.multiply", "arith1", "times", "MM", false, SameMatrix),
        new("matrix.multiply-vector", "arith1", "times", "MV", false, "The matrix product with a column vector."),
        new("vector.divide", "arith1", "divide", "VV", false, PerElement),
        new("vector.power", "arith1", "power", "VS", false, NumberForEach),
        new("matrix.integer-power", "arith1", "power", "MS", false, "The repeated matrix product; the exponent is a whole number."),
        new("vector.absolute", "arith1", "abs", "V", false, PerElement),
        new("vector.square-root", "arith1", "root", "V", true, "The root of degree 2 of each element; a negative element is invalid."),
        new("vector.natural-logarithm", "transc1", "ln", "V", false, PerElement),
        new("vector.exponential", "transc1", "exp", "V", false, PerElement),
        new("vector.dot", "linalg1", "scalarproduct", "VV", false, SameReduction),
        new("matrix.outer-product", "linalg1", "outerproduct", "VV", false, "The matrix of all products, rows from the first vector."),
        new("matrix.determinant", "linalg1", "determinant", "M", false, SameMatrix),
        new("matrix.transpose", "linalg1", "transpose", "M", false, SameMatrix),
        new("vector.mean", "s_data1", "mean", "V", false, SameReduction),
        new("vector.median", "s_data1", "median", "V", false, SameReduction),
        new("statistics.population-standard-deviation", "s_data1", "sdev", "V", false, "Divides by the number of values."),
        new("statistics.population-variance", "s_data1", "variance", "V", false, "Divides by the number of values."),
        new("statistics.raw-moment", "s_data1", "moment", "VS", true, "The moment of the given degree about 0."),
        new("statistics.central-moment", "s_data1", "moment", "VS", true, "The moment of the given degree about the mean."),
        new("scalar.square-root", "arith1", "root", "S", true, "The root of degree 2."),
        new("scalar.binary-logarithm", "transc1", "log", "S", true, "The logarithm to base 2."),
        new("scalar.common-logarithm", "transc1", "log", "S", true, "The logarithm to base 10."),
        new("scalar.maximum", "minmax1", "max", "SS", true, "The maximum of the set of the two numbers."),
        new("scalar.minimum", "minmax1", "min", "SS", true, "The minimum of the set of the two numbers.")
    ];

    /// <summary>The row of an operator for operands of the given kinds, or null.</summary>
    internal static Row? Find(string dictionary, string name, string operands)
    {
        foreach (var row in Rows)
        {
            if (string.Equals(row.Dictionary, dictionary, StringComparison.Ordinal) &&
                string.Equals(row.Name, name, StringComparison.Ordinal) &&
                string.Equals(row.Operands, operands, StringComparison.Ordinal))
            {
                return row;
            }
        }
        return null;
    }

    /// <summary>The row of an operation, or null.</summary>
    internal static Row? Find(string operation)
    {
        foreach (var row in Rows)
        {
            if (string.Equals(row.Operation, operation, StringComparison.Ordinal))
                return row;
        }
        return null;
    }
}
