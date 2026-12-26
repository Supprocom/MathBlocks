namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the messages for a missing math element and for a vector under a scalar operator.</summary>
public sealed class MathBlockFormulaImportMessageTests
{
    private const string MathMl = "http://www.w3.org/1998/Math/MathML";
    private const string OpenMath = "http://www.openmath.org/OpenMath";

    private static float Binary(string head, MathBlockType? type = null)
    {
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
        {
            ["x"] = type ?? MathBlockType.Scalar(),
            ["y"] = type ?? MathBlockType.Scalar()
        };
        var imported = MathBlockFormulaInterchange.Import(
            $"<math xmlns=\"{MathMl}\"><apply>{head}<ci>x</ci><ci>y</ci></apply></math>",
            MathBlockFormulaFormat.ContentMathMl,
            bindings,
            "result");
        return imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Scalar(3f),
            ["y"] = MathBlockValue.Scalar(5f)
        })["result"].AsScalar();
    }

    /// <summary>Verifies that bare applications import, and that a wrong root element is refused with the expected wrapper and location.</summary>
    [Fact]
    public void BareApplyImportsAndWrongRootShowsTheExpectedWrapper()
    {
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal) { ["x"] = MathBlockType.Scalar(), ["y"] = MathBlockType.Scalar() };
        var values = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = MathBlockValue.Scalar(3f), ["y"] = MathBlockValue.Scalar(5f) };
        var mathMl = MathBlockFormulaInterchange.Import(
            "<apply><plus/><ci>x</ci><ci>y</ci></apply>",
            MathBlockFormulaFormat.ContentMathMl,
            bindings,
            "result");
        Assert.Equal(8f, mathMl.Program.Evaluate(values)["result"].AsScalar());
        var openMath = MathBlockFormulaInterchange.Import(
            $"<OMA xmlns=\"{OpenMath}\"><OMS cd=\"arith1\" name=\"plus\"/><OMV name=\"x\"/><OMV name=\"y\"/></OMA>",
            MathBlockFormulaFormat.OpenMath,
            bindings,
            "result");
        Assert.Equal(8f, openMath.Program.Evaluate(values)["result"].AsScalar());

        var wrongMathMl = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            "<mrow><ci>x</ci></mrow>",
            MathBlockFormulaFormat.ContentMathMl,
            bindings,
            "result"));
        Assert.Contains("inside a <math> element", wrongMathMl.Message, StringComparison.Ordinal);
        Assert.Contains("<math xmlns=\"http://www.w3.org/1998/Math/MathML\">", wrongMathMl.Message, StringComparison.Ordinal);
        Assert.Contains("<mrow>", wrongMathMl.Message, StringComparison.Ordinal);
        Assert.Contains("At <mrow>, line 1, column 2.", wrongMathMl.Message, StringComparison.Ordinal);

        var wrongOpenMath = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            $"<mrow xmlns=\"{OpenMath}\"/>",
            MathBlockFormulaFormat.OpenMath,
            bindings,
            "result"));
        Assert.Contains("<OMOBJ", wrongOpenMath.Message, StringComparison.Ordinal);
        Assert.Contains("<mrow>", wrongOpenMath.Message, StringComparison.Ordinal);
        Assert.Contains("At <mrow>, line 1, column 2.", wrongOpenMath.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies that a vector variable under a scalar operator is refused with the operator, the variable and both types.</summary>
    [Theory]
    [InlineData("<rem/>", "integer1:remainder", "scalar.modulo")]
    [InlineData("<and/>", "logic1:and", "boolean.and")]
    [InlineData("<csymbol cd=\"logic1\">or</csymbol>", "logic1:or", "boolean.or")]
    public void VectorVariableUnderAScalarOperatorNamesOperatorVariableAndTypes(string head, string operatorName, string operation)
    {
        var failure = Assert.Throws<FormatException>(() => Binary(head, MathBlockType.Vector()));
        Assert.Contains(operatorName, failure.Message, StringComparison.Ordinal);
        Assert.Contains(operation, failure.Message, StringComparison.Ordinal);
        Assert.Contains("'x'", failure.Message, StringComparison.Ordinal);
        Assert.Contains("Vector", failure.Message, StringComparison.Ordinal);
        Assert.Contains("Scalar", failure.Message, StringComparison.Ordinal);
        Assert.DoesNotContain("The visible formula expression is invalid", failure.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the same for the folded n-ary operators, a nested expression and a one-argument function.</summary>
    [Fact]
    public void MessageNamesTheOperandOfFoldedAndNestedOperators()
    {
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockType.Scalar(),
            ["y"] = MathBlockType.Scalar(),
            ["v"] = MathBlockType.Matrix()
        };
        var folded = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            $"<math xmlns=\"{MathMl}\"><apply><plus/><ci>x</ci><ci>y</ci><ci>v</ci></apply></math>",
            MathBlockFormulaFormat.ContentMathMl,
            bindings,
            "result"));
        Assert.Contains("'v'", folded.Message, StringComparison.Ordinal);
        Assert.Contains("arith1:plus", folded.Message, StringComparison.Ordinal);
        var function = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            $"<math xmlns=\"{MathMl}\"><apply><sin/><ci>v</ci></apply></math>",
            MathBlockFormulaFormat.ContentMathMl,
            bindings,
            "result"));
        Assert.Contains("transc1:sin", function.Message, StringComparison.Ordinal);
        Assert.Contains("'v'", function.Message, StringComparison.Ordinal);
        var nested = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            $"<math xmlns=\"{MathMl}\"><apply><times/><ci>x</ci><apply><plus/><ci>v</ci><ci>y</ci></apply></apply></math>",
            MathBlockFormulaFormat.ContentMathMl,
            bindings,
            "result"));
        Assert.Contains("arith1:plus", nested.Message, StringComparison.Ordinal);
    }
}
