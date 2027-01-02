namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that an operator element whose definitionURL names another meaning is refused, and that its own meaning still imports.</summary>
public sealed class MathBlockFormulaImportOperatorDefinitionTests
{
    private const string MathMlNamespace = "http://www.w3.org/1998/Math/MathML";

    private static float ImportBinary(string head)
    {
        var source = $"<math xmlns=\"{MathMlNamespace}\"><apply>{head}<ci>x</ci><ci>y</ci></apply></math>";
        var imported = MathBlockFormulaInterchange.Import(
            source,
            new MathBlockFormulaInterchangeOptions
            {
                InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
                {
                    ["x"] = MathBlockType.Scalar(),
                    ["y"] = MathBlockType.Scalar()
                },
                OutputName = "result"
            });
        return imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Scalar(3f),
            ["y"] = MathBlockValue.Scalar(5f)
        })["result"].AsScalar();
    }

    private static float ImportUnary(string head)
    {
        var source = $"<math xmlns=\"{MathMlNamespace}\"><apply>{head}<ci>x</ci></apply></math>";
        var imported = MathBlockFormulaInterchange.Import(
            source,
            new MathBlockFormulaInterchangeOptions
            {
                InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal) { ["x"] = MathBlockType.Scalar() },
                OutputName = "result"
            });
        return imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Scalar(3f)
        })["result"].AsScalar();
    }

    /// <summary>Verifies that every form that names the element's own meaning, an absent value and an empty value import as before.</summary>
    [Theory]
    [InlineData("<plus/>")]
    [InlineData("<plus definitionURL=\"\"/>")]
    [InlineData("<plus definitionURL=\"  \"/>")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/arith1#plus\"/>")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/arith1#plus\" encoding=\"OpenMath\"/>")]
    [InlineData("<plus definitionURL=\"https://www.openmath.org/cd/arith1#plus\"/>")]
    [InlineData("<plus definitionURL=\"http://openmath.org/cd/arith1#plus\"/>")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/arith1.ocd#plus\"/>")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/arith1.xhtml#plus\"/>")]
    [InlineData("<plus definitionURL=\" http://www.openmath.org/cd/arith1#plus \"/>")]
    [InlineData("<plus definitionURL=\"http://www.w3.org/TR/MathML2/appendixc.html#cedef.plus\"/>")]
    [InlineData("<plus encoding=\"MathML-Content\"/>")]
    [InlineData("<csymbol cd=\"arith1\">plus</csymbol>")]
    [InlineData("<csymbol cd=\"arith1\" definitionURL=\"http://www.openmath.org/cd/arith1#times\">plus</csymbol>")]
    [InlineData("<plus definitionURL=\"arith1#plus\"/>")]
    public void OperatorWithItsOwnMeaningImportsAsAddition(string head)
    {
        Assert.Equal(8f, ImportBinary(head));
    }

    /// <summary>Verifies the redefinitions: another symbol, another site, text that is not a URL, another arity.</summary>
    [Theory]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/arith1#times\"/>", "arith1#times")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/arith1#times\" encoding=\"OpenMath\"/>", "arith1#times")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/arith1#minus\"/>", "arith1#minus")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/transc1#plus\"/>", "transc1#plus")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/transc1#sin\"/>", "transc1#sin")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/arith1#Plus\"/>", "arith1#Plus")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/cd/arith1#\"/>", "arith1#")]
    [InlineData("<plus definitionURL=\"http://www.openmath.org/arith1#plus\"/>", "openmath.org/arith1#plus")]
    [InlineData("<plus definitionURL=\"http://example.org/cd/arith1#plus\"/>", "example.org")]
    [InlineData("<plus definitionURL=\"http://www.example.com/VectorCalculus.htm\" encoding=\"text\"/>", "VectorCalculus.htm")]
    [InlineData("<plus definitionURL=\"not a url\"/>", "not a url")]
    [InlineData("<plus definitionURL=\"http://www.w3.org/TR/MathML2/appendixc.html#cedef.times\"/>", "cedef.times")]
    public void OperatorWithAnotherDefinitionIsRefusedWithBothNames(string head, string expectedFragment)
    {
        var failure = Assert.Throws<FormatException>(() => ImportBinary(head));
        Assert.Contains(expectedFragment, failure.Message, StringComparison.Ordinal);
        Assert.Contains("http://www.openmath.org/cd/arith1#plus", failure.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the unary and binary forms of minus and a function element.</summary>
    [Fact]
    public void MinusAndFunctionsFollowTheSameRule()
    {
        Assert.Equal(-3f, ImportUnary("<minus definitionURL=\"http://www.openmath.org/cd/arith1#unary_minus\"/>"));
        Assert.Equal(-3f, ImportUnary("<minus definitionURL=\"http://www.openmath.org/cd/arith1#minus\"/>"));
        Assert.Equal(-2f, ImportBinary("<minus definitionURL=\"http://www.openmath.org/cd/arith1#minus\"/>"));
        Assert.Equal(MathF.Sin(3f), ImportUnary("<sin definitionURL=\"http://www.openmath.org/cd/transc1#sin\"/>"), 5);
        var failure = Assert.Throws<FormatException>(() => ImportUnary("<sin definitionURL=\"http://www.openmath.org/cd/transc1#cos\"/>"));
        Assert.Contains("transc1#cos", failure.Message, StringComparison.Ordinal);
        Assert.Contains("transc1#sin", failure.Message, StringComparison.Ordinal);
    }
}
