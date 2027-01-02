using System.Globalization;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies vectors, matrices, the statistics, the selector and the piecewise from other software in the element form, the Strict form and
/// OpenMath. Every expected value is calculated by hand from the standard's definition.
/// </summary>
public sealed class MathBlockFormulaImportArrayTests
{
    private static readonly HashSet<string> ContainerNames = new(StringComparer.Ordinal)
    {
        "piecewise",
        "piece",
        "otherwise",
        "vector",
        "matrix",
        "matrixrow",
        "degree",
        "momentabout"
    };

    // One formula that is written in all three forms. A node is a variable, a number or an application of a standard operator.
    private sealed record Node(string Name, string Dictionary, Node[] Items)
    {
        public bool IsContainer => ContainerNames.Contains(Name);
    }

    private static Node V(string name) => new(name, "variable", []);

    private static Node N(float value) => new(value.ToString("R", CultureInfo.InvariantCulture), "number", []);

    private static Node A(string dictionary, string name, params Node[] items) => new(name, dictionary, items);

    private static string Element(Node node) => node.Dictionary switch
    {
        "variable" => $"<ci>{node.Name}</ci>",
        "number" => $"<cn>{node.Name}</cn>",
        "symbol" => $"<{node.Name}/>",
        _ when node.IsContainer => $"<{node.Name}>{string.Concat(node.Items.Select(Element))}</{node.Name}>",
        _ when string.Equals(node.Name, "selector", StringComparison.Ordinal) =>
            $"<apply><selector/>{string.Concat(node.Items.Select(Element))}</apply>",
        _ => $"<apply><{(string.Equals(node.Name, "unary_minus", StringComparison.Ordinal) ? "minus" : node.Name)}/>{string.Concat(node.Items.Select(Element))}</apply>"
    };

    // The symbols of the selector take the indices before the object.
    private static (string Name, Node[] Items) Symbol(Node node) => node.Name switch
    {
        "selector" when node.Items.Length == 3 => ("matrix_selector", [node.Items[1], node.Items[2], node.Items[0]]),
        "selector" => ("vector_selector", [node.Items[1], node.Items[0]]),
        // The symbol of the moment takes the degree, the point (0 when the element form leaves it out) and the data.
        "moment" => ("moment", Moment(node.Items)),
        // The element <root/> without a degree is the square root; the symbol takes the degree.
        "root" => ("root", [node.Items[0], N(2f)]),
        // The minmax1 symbols take one set of the values.
        "max" or "min" => (node.Name, [new Node("set", "set1", node.Items)]),
        _ => (node.Name, node.Items)
    };

    private static Node[] Moment(Node[] items)
    {
        var about = items.Length > 1 && string.Equals(items[1].Name, "momentabout", StringComparison.Ordinal);
        return [items[0].Items[0], about ? items[1].Items[0] : N(0f), .. items[(about ? 2 : 1)..]];
    }

    private static string Strict(Node node)
    {
        if (string.Equals(node.Dictionary, "variable", StringComparison.Ordinal) ||
            string.Equals(node.Dictionary, "number", StringComparison.Ordinal))
            return Element(node);
        if (string.Equals(node.Dictionary, "symbol", StringComparison.Ordinal))
            return $"<csymbol cd=\"s_data1\">{node.Name}</csymbol>";
        var (name, items) = Symbol(node);
        return $"<apply><csymbol cd=\"{node.Dictionary}\">{name}</csymbol>{string.Concat(items.Select(Strict))}</apply>";
    }

    private static string OpenMath(Node node)
    {
        if (string.Equals(node.Dictionary, "variable", StringComparison.Ordinal))
            return $"<OMV name=\"{node.Name}\"/>";
        if (string.Equals(node.Dictionary, "number", StringComparison.Ordinal))
            return $"<OMF dec=\"{node.Name}\"/>";
        if (string.Equals(node.Dictionary, "symbol", StringComparison.Ordinal))
            return $"<OMS cd=\"s_data1\" name=\"{node.Name}\"/>";
        var (name, items) = Symbol(node);
        return $"<OMA><OMS cd=\"{node.Dictionary}\" name=\"{name}\"/>{string.Concat(items.Select(OpenMath))}</OMA>";
    }

    private static readonly (MathBlockFormulaFormat Format, Func<Node, string> Write)[] Forms =
    [
        (MathBlockFormulaFormat.ContentMathMl, Element),
        (MathBlockFormulaFormat.ContentMathMl, Strict),
        (MathBlockFormulaFormat.OpenMath, OpenMath)
    ];

    private static Dictionary<string, MathBlockValue> Values(params (string Name, MathBlockValue Value)[] values) =>
        values.ToDictionary(item => item.Name, item => item.Value, StringComparer.Ordinal);

    private static MathBlockValue Vector(params float[] values) => MathBlockValue.Vector(values);

    private static MathBlockValue Matrix(int rows, int columns, params float[] values) =>
        MathBlockValue.Matrix(new MathBlockMatrix(rows, columns, values));

    private static MathBlockValue Scalar(float value) => MathBlockValue.Scalar(value);

    // The type the caller gives for a variable: the kind, and for a matrix its shape.
    private static Dictionary<string, MathBlockType> Types(Dictionary<string, MathBlockValue> values) =>
        values.ToDictionary(
            item => item.Key,
            item => item.Value.Type.Kind == MathBlockValueKind.Matrix
                ? MathBlockType.Matrix(rows: item.Value.AsMatrix().Rows, columns: item.Value.AsMatrix().Columns)
                : item.Value.Type with { Rows = 0 },
            StringComparer.Ordinal);

    private static float[] Elements(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Scalar => [value.AsScalar()],
        MathBlockValueKind.Boolean => [value.AsBoolean() ? 1f : 0f],
        MathBlockValueKind.Vector => value.AsVector().ToArray(),
        MathBlockValueKind.Matrix => value.AsMatrix().ToArray(),
        MathBlockValueKind.BooleanVector => value.AsBooleanVector().ToArray().Select(item => item ? 1f : 0f).ToArray(),
        _ => throw new InvalidOperationException(value.Type.Kind.ToString())
    };

    private static int[] Bits(MathBlockValue value) => Elements(value).Select(BitConverter.SingleToInt32Bits).ToArray();

    // Imports each form, compares the result, and takes the export of the program through both formats and back.
    private static void Check(Node formula, Dictionary<string, MathBlockValue> inputs, MathBlockValueKind kind, params float[] expected)
    {
        foreach (var (_, write) in Forms)
        {
            var source = write(formula);
            var visibleOptions = new MathBlockFormulaInterchangeOptions { InputTypes = Types(inputs), OutputName = "result" };
            var program = MathBlockFormulaInterchange.Import(source, visibleOptions);
            var result = program.Evaluate(inputs)["result"];
            Assert.True(result.IsValid, source + " " + result.InvalidReason);
            Assert.Equal(kind, result.Type.Kind);
            var actual = Elements(result);
            Assert.Equal(expected.Length, actual.Length);
            for (var index = 0; index < expected.Length; index++)
                Assert.InRange(actual[index], expected[index] - (Math.Abs(expected[index]) * 1e-6f) - 1e-6f, expected[index] + (Math.Abs(expected[index]) * 1e-6f) + 1e-6f);
            foreach (var exportFormat in new[] { MathBlockFormulaFormat.ContentMathMl, MathBlockFormulaFormat.OpenMath })
            {
                var exported = MathBlockFormulaInterchange.Export(program, exportFormat, "result");
                var again = MathBlockFormulaInterchange.Import(exported);
                Assert.Equal(program.Fingerprint, again.Fingerprint);
                Assert.Equal(Bits(result), Bits(again.Evaluate(inputs)["result"]));
                var visible = MathBlockFormulaInterchange.Import(exported, visibleOptions);
                Assert.Equal(Bits(result), Bits(visible.Evaluate(inputs)["result"]));
            }
        }
    }

    private static void CheckInvalid(Node formula, Dictionary<string, MathBlockValue> inputs)
    {
        foreach (var (_, write) in Forms)
        {
            var program = MathBlockFormulaInterchange.Import(write(formula), new MathBlockFormulaInterchangeOptions { InputTypes = Types(inputs), OutputName = "result" });
            Assert.False(program.Evaluate(inputs)["result"].IsValid, write(formula));
        }
    }

    private static void CheckRowCountMismatch(Node formula, Dictionary<string, MathBlockValue> inputs)
    {
        foreach (var (_, write) in Forms)
        {
            var program = MathBlockFormulaInterchange.Import(write(formula), new MathBlockFormulaInterchangeOptions { InputTypes = Types(inputs), OutputName = "result" });
            var error = Assert.Throws<InvalidOperationException>(() => program.Evaluate(inputs));
            Assert.Equal("The input row counts must be equal.", error.Message);
        }
    }

    private static void CheckRefused(Node formula, Dictionary<string, MathBlockValue> inputs, params string[] texts)
    {
        foreach (var (_, write) in Forms)
        {
            var failure = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(write(formula), new MathBlockFormulaInterchangeOptions { InputTypes = Types(inputs), OutputName = "result" }));
            foreach (var text in texts)
                Assert.Contains(text, failure.Message, StringComparison.Ordinal);
        }
    }

    private static readonly Node X = V("x");
    private static readonly Node Y = V("y");
    private static readonly Node A2 = V("a");
    private static readonly Node B2 = V("b");
    private static readonly Node S = V("s");

    private static Dictionary<string, MathBlockValue> Vectors() =>
        Values(("x", Vector(1f, 4f, 9f)), ("y", Vector(2f, 2f, -3f)), ("s", Scalar(2f)));

    // a = [[1, 2], [3, 4]], b = [[0, 1], [1, 0]], row major.
    private static Dictionary<string, MathBlockValue> Matrices() =>
        Values(("a", Matrix(2, 2, 1f, 2f, 3f, 4f)), ("b", Matrix(2, 2, 0f, 1f, 1f, 0f)), ("x", Vector(5f, 6f)), ("s", Scalar(2f)));

    /// <summary>Verifies plus, minus and unary minus on vectors and matrices.</summary>
    [Fact]
    public void SumsAndDifferencesAreElementwise()
    {
        Check(A("arith1", "plus", X, Y), Vectors(), MathBlockValueKind.Vector, 3f, 6f, 6f);
        Check(A("arith1", "plus", X, Y, Y), Vectors(), MathBlockValueKind.Vector, 5f, 8f, 3f);
        Check(A("arith1", "minus", X, Y), Vectors(), MathBlockValueKind.Vector, -1f, 2f, 12f);
        Check(A("arith1", "unary_minus", X), Vectors(), MathBlockValueKind.Vector, -1f, -4f, -9f);
        Check(A("arith1", "plus", A2, B2), Matrices(), MathBlockValueKind.Matrix, 1f, 3f, 4f, 4f);
        Check(A("arith1", "minus", A2, B2), Matrices(), MathBlockValueKind.Matrix, 1f, 1f, 2f, 4f);
        Check(A("arith1", "unary_minus", A2), Matrices(), MathBlockValueKind.Matrix, -1f, -2f, -3f, -4f);
        Check(A("arith1", "plus", X, S), Vectors(), MathBlockValueKind.Vector, 3f, 6f, 11f);
        Check(A("arith1", "plus", S, X), Vectors(), MathBlockValueKind.Vector, 3f, 6f, 11f);
        Check(A("arith1", "minus", X, S), Vectors(), MathBlockValueKind.Vector, -1f, 2f, 7f);
        Check(A("arith1", "minus", S, X), Vectors(), MathBlockValueKind.Vector, 1f, -2f, -7f);
        CheckRefused(A("arith1", "plus", A2, S), Matrices(), "arith1:plus", "Matrix", "Scalar");
    }

    /// <summary>Verifies scaling in either order, the matrix products and the refusal of a product of two vectors.</summary>
    [Fact]
    public void ProductsFollowTheTypes()
    {
        Check(A("arith1", "times", S, X), Vectors(), MathBlockValueKind.Vector, 2f, 8f, 18f);
        Check(A("arith1", "times", X, S), Vectors(), MathBlockValueKind.Vector, 2f, 8f, 18f);
        Check(A("arith1", "times", S, A2), Matrices(), MathBlockValueKind.Matrix, 2f, 4f, 6f, 8f);
        Check(A("arith1", "times", A2, S), Matrices(), MathBlockValueKind.Matrix, 2f, 4f, 6f, 8f);
        Check(A("arith1", "times", A2, B2), Matrices(), MathBlockValueKind.Matrix, 2f, 1f, 4f, 3f);
        Check(A("arith1", "times", B2, A2), Matrices(), MathBlockValueKind.Matrix, 3f, 4f, 1f, 2f);
        Check(A("arith1", "times", A2, X), Matrices(), MathBlockValueKind.Vector, 17f, 39f);
        Check(A("arith1", "times", X, Y), Vectors(), MathBlockValueKind.Vector, 2f, 8f, -27f);
        // Vectors of different non-empty lengths are rejected by the shape type rule at evaluation time.
        CheckRowCountMismatch(A("arith1", "times", X, Y), Values(("x", Vector(1f, 2f)), ("y", Vector(1f, 2f, 3f))));
        CheckRefused(A("arith1", "times", X, A2), Matrices(), "arith1:times", "transpose");
    }

    /// <summary>Verifies division by a number, powers and the refusal of other divisors and bases.</summary>
    [Fact]
    public void DivisionAndPowers()
    {
        Check(A("arith1", "divide", X, S), Vectors(), MathBlockValueKind.Vector, 0.5f, 2f, 4.5f);
        Check(A("arith1", "divide", A2, S), Matrices(), MathBlockValueKind.Matrix, 0.5f, 1f, 1.5f, 2f);
        CheckInvalid(A("arith1", "divide", X, N(0f)), Vectors());
        Check(A("arith1", "power", X, N(2f)), Vectors(), MathBlockValueKind.Vector, 1f, 16f, 81f);
        Check(A("arith1", "power", A2, N(2f)), Matrices(), MathBlockValueKind.Matrix, 7f, 10f, 15f, 22f);
        Check(A("arith1", "power", A2, N(0f)), Matrices(), MathBlockValueKind.Matrix, 1f, 0f, 0f, 1f);
        Check(A("arith1", "divide", S, X), Vectors(), MathBlockValueKind.Vector, 2f, 0.5f, 0.22222222f);
        Check(A("arith1", "divide", X, Y), Vectors(), MathBlockValueKind.Vector, 0.5f, 2f, -3f);
        Check(A("arith1", "power", S, X), Vectors(), MathBlockValueKind.Vector, 2f, 16f, 512f);
        Check(A("arith1", "power", Y, Y), Vectors(), MathBlockValueKind.Vector, 4f, 4f, -0.037037037f);
        CheckRefused(A("arith1", "divide", S, A2), Matrices(), "arith1:divide", "matrix");
        CheckRefused(A("arith1", "power", A2, N(-1f)), Matrices(), "arith1:power", "whole number");
    }

    /// <summary>Verifies the elementary functions element by element; one element outside the domain makes the result invalid.</summary>
    [Fact]
    public void ElementaryFunctionsAreElementwise()
    {
        Check(A("arith1", "root", X), Vectors(), MathBlockValueKind.Vector, 1f, 2f, 3f);
        Check(A("arith1", "abs", Y), Vectors(), MathBlockValueKind.Vector, 2f, 2f, 3f);
        Check(A("transc1", "exp", Y), Vectors(), MathBlockValueKind.Vector, 7.389056f, 7.389056f, 0.049787067f);
        Check(A("transc1", "ln", X), Vectors(), MathBlockValueKind.Vector, 0f, 1.3862944f, 2.1972246f);
        Check(A("transc1", "sin", X), Vectors(), MathBlockValueKind.Vector, 0.84147096f, -0.7568025f, 0.4121185f);
        Check(A("rounding1", "floor", A("arith1", "divide", Y, S)), Vectors(), MathBlockValueKind.Vector, 1f, 1f, -2f);
        Check(A("arith1", "root", A2), Matrices(), MathBlockValueKind.Matrix, 1f, 1.4142135f, 1.7320508f, 2f);
        CheckInvalid(A("transc1", "ln", Y), Vectors());
        CheckInvalid(A("arith1", "root", Y), Vectors());
    }

    /// <summary>Verifies that a function of a matrix takes the same number of nodes for any number of rows, and gives each entry's value.</summary>
    [Fact]
    public void AFunctionOfAMatrixTakesTheSameNodesForAnyNumberOfRows()
    {
        var scalar = MathBlockFormulaInterchange.Import(
            Element(A("transc1", "sin", S)),
            new MathBlockFormulaInterchangeOptions { InputTypes = Types(Values(("s", Scalar(0f)))), OutputName = "result" });
        var nodes = new List<int>();
        foreach (var rows in new[] { 3, 300 })
        {
            var entries = Enumerable.Range(0, rows * 2).Select(index => (index * 0.37f) - 5f).ToArray();
            var inputs = Values(("a", Matrix(rows, 2, entries)));
            var program = MathBlockFormulaInterchange.Import(
                Element(A("transc1", "sin", A2)),
                new MathBlockFormulaInterchangeOptions { InputTypes = Types(inputs), OutputName = "result" });
            nodes.Add(program.PlanNodes.Count);
            var result = program.Evaluate(inputs)["result"];
            Assert.Equal(rows, result.AsMatrix().Rows);
            Assert.Equal(2, result.AsMatrix().Columns);
            Assert.Equal(entries.SelectMany(entry => Bits(scalar.Evaluate(Values(("s", Scalar(entry))))["result"])), Bits(result));
        }

        Assert.Equal(nodes[0], nodes[1]);
    }

    /// <summary>Verifies that one entry outside the domain makes the whole matrix invalid.</summary>
    [Fact]
    public void OneEntryOutsideTheDomainMakesTheMatrixInvalid() =>
        CheckInvalid(A("transc1", "ln", A2), Values(("a", Matrix(2, 2, 1f, 2f, -1f, 4f))));

    /// <summary>Verifies a function of a matrix whose type says neither the rows nor the columns.</summary>
    [Fact]
    public void AFunctionOfAMatrixOfUnknownShapeHasTheShapeOfTheMatrix()
    {
        var inputs = Values(("a", Matrix(3, 2, 1f, 4f, 9f, 16f, 25f, 36f)));
        var types = new Dictionary<string, MathBlockType>(StringComparer.Ordinal) { ["a"] = MathBlockType.Matrix() };
        foreach (var (_, write) in Forms)
        {
            var program = MathBlockFormulaInterchange.Import(write(A("arith1", "root", A2)), new MathBlockFormulaInterchangeOptions { InputTypes = types, OutputName = "result" });
            var result = program.Evaluate(inputs)["result"].AsMatrix();
            Assert.Equal(3, result.Rows);
            Assert.Equal(2, result.Columns);
            Assert.Equal([1f, 2f, 3f, 4f, 5f, 6f], result.ToArray());
        }
    }

    /// <summary>Verifies max and min of vectors element by element.</summary>
    [Fact]
    public void MaximumAndMinimumOfVectorsAreElementwise()
    {
        Check(A("minmax1", "max", X, Y), Vectors(), MathBlockValueKind.Vector, 2f, 4f, 9f);
        Check(A("minmax1", "min", X, Y), Vectors(), MathBlockValueKind.Vector, 1f, 2f, -3f);
    }

    /// <summary>Verifies the relations on two vectors, which give truth values element by element.</summary>
    [Fact]
    public void RelationsOfVectorsAreElementwise()
    {
        var inputs = Values(("x", Vector(1f, 2f, 3f)), ("y", Vector(2f, 2f, 2f)), ("s", Scalar(2f)));
        foreach (var (name, expected) in new (string, float[])[]
        {
            ("eq", [0f, 1f, 0f]), ("neq", [1f, 0f, 1f]), ("lt", [1f, 0f, 0f]),
            ("leq", [1f, 1f, 0f]), ("gt", [0f, 0f, 1f]), ("geq", [0f, 1f, 1f])
        })
        {
            Check(A("relation1", name, X, Y), inputs, MathBlockValueKind.BooleanVector, expected);
        }
        CheckRefused(A("relation1", "lt", X, S), inputs, "relation1:lt", "two vectors");
    }

    /// <summary>Verifies mean, median and the population forms of the standard deviation and the variance, of a vector and of numbers.</summary>
    [Fact]
    public void StatisticsDivideByTheNumberOfValues()
    {
        Check(A("s_data1", "mean", X), Vectors(), MathBlockValueKind.Scalar, 4.6666665f);
        Check(A("s_data1", "median", X), Vectors(), MathBlockValueKind.Scalar, 4f);
        Check(A("s_data1", "variance", X), Vectors(), MathBlockValueKind.Scalar, 10.888889f);
        Check(A("s_data1", "sdev", X), Vectors(), MathBlockValueKind.Scalar, 3.2998316f);
        Check(A("s_data1", "mean", S, N(4f), N(6f)), Vectors(), MathBlockValueKind.Scalar, 4f);
        Check(A("s_data1", "median", S, N(9f), N(6f)), Vectors(), MathBlockValueKind.Scalar, 6f);
        Check(A("s_data1", "variance", S, N(4f), N(6f)), Vectors(), MathBlockValueKind.Scalar, 2.6666667f);
        Check(A("s_data1", "sdev", S, N(4f)), Vectors(), MathBlockValueKind.Scalar, 1f);
        Check(A("s_data1", "variance", S), Vectors(), MathBlockValueKind.Scalar, 0f);
    }

    /// <summary>Verifies the moment about 0, about a point and about the mean.</summary>
    [Fact]
    public void MomentsReadTheDegreeAndThePoint()
    {
        var degree = A("", "degree", N(2f));
        Check(A("s_data1", "moment", degree, X), Vectors(), MathBlockValueKind.Scalar, 32.666668f);
        Check(A("s_data1", "moment", degree, A("", "momentabout", N(1f)), X), Vectors(), MathBlockValueKind.Scalar, 24.333334f);
        Check(A("s_data1", "moment", degree, A("", "momentabout", new Node("mean", "symbol", [])), X), Vectors(), MathBlockValueKind.Scalar, 10.888889f);
        Check(A("s_data1", "moment", degree, S, N(4f), N(6f)), Vectors(), MathBlockValueKind.Scalar, 18.666666f);
        CheckRefused(A("s_data1", "moment", A("", "degree", N(1.5f)), X), Vectors(), "s_data1:moment", "whole number");
    }

    /// <summary>Verifies determinant, transpose, scalar product and outer product.</summary>
    [Fact]
    public void LinearAlgebra()
    {
        Check(A("linalg1", "determinant", A2), Matrices(), MathBlockValueKind.Scalar, -2f);
        Check(A("linalg1", "transpose", A2), Matrices(), MathBlockValueKind.Matrix, 1f, 3f, 2f, 4f);
        Check(A("linalg1", "transpose", X), Matrices(), MathBlockValueKind.Matrix, 5f, 6f);
        Check(A("linalg1", "scalarproduct", X, Y), Vectors(), MathBlockValueKind.Scalar, -17f);
        Check(A("linalg1", "outerproduct", X, Y), Vectors(), MathBlockValueKind.Matrix, 2f, 2f, -3f, 8f, 8f, -12f, 18f, 18f, -27f);
        CheckRefused(A("linalg1", "determinant", X), Vectors(), "linalg1:determinant", "Vector");
        CheckRefused(A("linalg1", "scalarproduct", X, S), Vectors(), "linalg1:scalarproduct", "Scalar");
    }

    /// <summary>Verifies the selector, which counts from 1.</summary>
    [Fact]
    public void SelectorCountsFromOne()
    {
        Check(A("linalg1", "selector", X, N(2f)), Vectors(), MathBlockValueKind.Scalar, 4f);
        Check(A("linalg1", "selector", A2, N(2f)), Matrices(), MathBlockValueKind.Vector, 3f, 4f);
        Check(A("linalg1", "selector", A2, N(2f), N(1f)), Matrices(), MathBlockValueKind.Scalar, 3f);
        CheckInvalid(A("linalg1", "selector", X, N(0f)), Vectors());
        CheckInvalid(A("linalg1", "selector", X, N(4f)), Vectors());
        CheckRefused(A("linalg1", "selector", S, N(1f)), Vectors(), "selector", "Scalar");
    }

    /// <summary>Verifies vectors and matrices built from variables and numbers.</summary>
    [Fact]
    public void VectorsAndMatricesAreBuiltFromVariables()
    {
        Check(A("linalg2", "vector", S, N(5f), S), Vectors(), MathBlockValueKind.Vector, 2f, 5f, 2f);
        Check(A("linalg2", "vector", S), Vectors(), MathBlockValueKind.Vector, 2f);
        Check(A("linalg2", "vector", S, N(1f), N(2f), N(3f), N(4f)), Vectors(), MathBlockValueKind.Vector, 2f, 1f, 2f, 3f, 4f);
        Check(A("linalg2", "vector", N(1f), N(2f)), Vectors(), MathBlockValueKind.Vector, 1f, 2f);
        var two = A("linalg2", "matrix", A("linalg2", "matrixrow", S, N(1f)), A("linalg2", "matrixrow", N(0f), S));
        Check(two, Vectors(), MathBlockValueKind.Matrix, 2f, 1f, 0f, 2f);
        Check(A("linalg2", "matrix", A("linalg2", "matrixrow", S, N(1f))), Vectors(), MathBlockValueKind.Matrix, 2f, 1f);
        Check(A("linalg1", "determinant", two), Vectors(), MathBlockValueKind.Scalar, 4f);
        Check(A("arith1", "times", two, A("linalg2", "vector", N(1f), S)), Vectors(), MathBlockValueKind.Vector, 4f, 4f);
        CheckRefused(A("linalg2", "matrixrow", S, N(1f)), Vectors(), "linalg2:matrixrow");
        CheckRefused(A("linalg2", "vector", X, S), Vectors(), "linalg2:vector", "Vector");
    }

    /// <summary>Verifies the real and imaginary parts.</summary>
    [Fact]
    public void RealAndImaginaryParts()
    {
        Check(A("complex1", "real", S), Vectors(), MathBlockValueKind.Scalar, 2f);
        Check(A("complex1", "imaginary", S), Vectors(), MathBlockValueKind.Scalar, 0f);
        CheckRefused(A("complex1", "real", X), Vectors(), "complex1:real", "Vector");
    }

    /// <summary>Verifies that the first true piece counts and that a piece that is not chosen cannot make the result invalid.</summary>
    [Fact]
    public void PiecewiseTakesTheFirstTruePiece()
    {
        Dictionary<string, MathBlockValue> With(float value) => Values(("s", Scalar(value)), ("y", Vector(2f, -3f)));
        Node Piece(Node value, Node condition) => A("piece1", "piece", value, condition);
        var positive = A("relation1", "gt", S, N(0f));
        var logarithm = A("piece1", "piecewise", Piece(A("transc1", "ln", S), positive), A("piece1", "otherwise", N(7f)));
        Check(logarithm, With(2f), MathBlockValueKind.Scalar, 0.6931472f);
        Check(logarithm, With(-1f), MathBlockValueKind.Scalar, 7f);
        var first = A("piece1", "piecewise", Piece(N(1f), positive), Piece(N(2f), A("relation1", "gt", S, N(1f))), A("piece1", "otherwise", N(3f)));
        Check(first, With(5f), MathBlockValueKind.Scalar, 1f);
        Check(first, With(-5f), MathBlockValueKind.Scalar, 3f);
        var partial = A("piece1", "piecewise", Piece(A("arith1", "root", S), positive));
        Check(partial, With(4f), MathBlockValueKind.Scalar, 2f);
        CheckInvalid(partial, With(-4f));
        var arrays = A("piece1", "piecewise", Piece(A("s_data1", "mean", A("transc1", "ln", Y)), A("relation1", "gt", S, N(0f))),
            A("piece1", "otherwise", A("linalg1", "selector", Y, N(2f))));
        Check(arrays, With(-1f), MathBlockValueKind.Scalar, -3f);
        CheckInvalid(arrays, With(1f));
        var divided = A("piece1", "piecewise", Piece(A("arith1", "divide", N(1f), S), A("relation1", "neq", S, N(0f))), A("piece1", "otherwise", N(0f)));
        Check(divided, With(0f), MathBlockValueKind.Scalar, 0f);
        var truth = A("piece1", "piecewise", Piece(A("relation1", "gt", S, N(1f)), positive));
        Check(truth, With(2f), MathBlockValueKind.Boolean, 1f);
        Check(truth, With(0.5f), MathBlockValueKind.Boolean, 0f);
        CheckInvalid(truth, With(-1f));
    }

    /// <summary>Verifies that vectors of different non-empty lengths are rejected by the shape type rule also in a piece that is not chosen.</summary>
    [Fact]
    public void DifferentLengthsInAPieceThatIsNotChosenAreInvalid()
    {
        Dictionary<string, MathBlockValue> With(float value) => Values(("s", Scalar(value)), ("y", Vector(2f, -3f)), ("w", Vector(1f, 2f, 3f)));
        var piecewise = A("piece1", "piecewise",
            A("piece1", "piece", A("linalg1", "scalarproduct", Y, V("w")), A("relation1", "gt", S, N(0f))),
            A("piece1", "otherwise", N(7f)));
        CheckRowCountMismatch(piecewise, With(1f));
        CheckRowCountMismatch(piecewise, With(-1f));
    }
}
