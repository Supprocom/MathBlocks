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

    /// <summary>Verifies the message for a formula that is not inside the math element.</summary>
    [Fact]
    public void BareApplyIsRefusedWithAMessageThatShowsTheMathElement()
    {
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal) { ["x"] = MathBlockType.Scalar(), ["y"] = MathBlockType.Scalar() };
        var failure = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            "<apply><plus/><ci>x</ci><ci>y</ci></apply>",
            MathBlockFormulaFormat.ContentMathMl,
            bindings,
            "result"));
        Assert.Contains("inside a <math> element", failure.Message, StringComparison.Ordinal);
        Assert.Contains("<math xmlns=\"http://www.w3.org/1998/Math/MathML\">", failure.Message, StringComparison.Ordinal);
        Assert.Contains("<apply>", failure.Message, StringComparison.Ordinal);
        var openMath = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            $"<OMA xmlns=\"{OpenMath}\"><OMS cd=\"arith1\" name=\"plus\"/><OMV name=\"x\"/><OMV name=\"y\"/></OMA>",
            MathBlockFormulaFormat.OpenMath,
            bindings,
            "result"));
        Assert.Contains("<OMOBJ", openMath.Message, StringComparison.Ordinal);
        Assert.Contains("<OMA>", openMath.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies that a vector variable under a scalar operator is refused with the operator, the variable and both types.</summary>
    [Theory]
    [InlineData("<plus/>", "arith1:plus", "scalar.add")]
    [InlineData("<times/>", "arith1:times", "scalar.multiply")]
    [InlineData("<divide/>", "arith1:divide", "scalar.divide")]
    [InlineData("<csymbol cd=\"arith1\">power</csymbol>", "arith1:power", "scalar.power")]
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
            ["v"] = MathBlockType.Vector()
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
