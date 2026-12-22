namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies relative definitionURL values and a csymbol named only by a definitionURL.</summary>
public sealed class MathBlockFormulaImportDefinitionTests
{
    private const string MathMl = "http://www.w3.org/1998/Math/MathML";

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

    /// <summary>Verifies that a relative definitionURL naming the operator's own symbol imports.</summary>
    [Theory]
    [InlineData("arith1#plus")]
    [InlineData("arith1.ocd#plus")]
    [InlineData("arith1.xhtml#plus")]
    [InlineData("./arith1#plus")]
    [InlineData("cd/arith1#plus")]
    [InlineData(" arith1#plus ")]
    public void RelativeDefinitionNamingTheOwnMeaningImports(string definition)
    {
        Assert.Equal(8f, Binary($"<plus definitionURL=\"{definition}\"/>"));
    }

    /// <summary>Verifies that a relative definitionURL naming anything else is refused with both names.</summary>
    [Theory]
    [InlineData("arith1#times")]
    [InlineData("arith2#plus")]
    [InlineData("#plus")]
    [InlineData("arith1#")]
    [InlineData("arith1")]
    [InlineData("../other/arith1#plus")]
    [InlineData("mine/arith1#plus")]
    public void RelativeDefinitionNamingAnotherMeaningIsRefused(string definition)
    {
        var failure = Assert.Throws<FormatException>(() => Binary($"<plus definitionURL=\"{definition}\"/>"));
        Assert.Contains(definition, failure.Message, StringComparison.Ordinal);
        Assert.Contains("arith1#plus", failure.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies a csymbol that has a definitionURL and no cd, in full and relative form, whatever its text.</summary>
    [Theory]
    [InlineData("<csymbol definitionURL=\"http://www.openmath.org/cd/arith1#plus\">plus</csymbol>")]
    [InlineData("<csymbol definitionURL=\"http://www.openmath.org/cd/arith1#plus\">+</csymbol>")]
    [InlineData("<csymbol definitionURL=\"https://www.openmath.org/cd/arith1.ocd#plus\" encoding=\"OpenMath\">plus</csymbol>")]
    [InlineData("<csymbol definitionURL=\"arith1#plus\">addition</csymbol>")]
    public void CsymbolNamedOnlyByItsDefinitionUrlImports(string head)
    {
        Assert.Equal(8f, Binary(head));
    }

    /// <summary>Verifies that the base of a logarithm written as exponentiale is read as e only with its own definition.</summary>
    [Fact]
    public void LogarithmBaseEKeepsItsOwnDefinition()
    {
        static string Logarithm(string definition) =>
            $"<log/><logbase><exponentiale definitionURL=\"{definition}\"/></logbase>";
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal) { ["x"] = MathBlockType.Scalar() };
        void Import(string definition) => _ = MathBlockFormulaInterchange.Import(
            $"<math xmlns=\"{MathMl}\"><apply>{Logarithm(definition)}<ci>x</ci></apply></math>",
            MathBlockFormulaFormat.ContentMathMl,
            bindings,
            "result");

        Import("http://www.openmath.org/cd/nums1#e");
        var failure = Assert.Throws<FormatException>(() => Import("http://www.openmath.org/cd/nums1#pi"));
        Assert.Contains("nums1#pi", failure.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies that the cd attribute still takes precedence, and that a definitionURL that names no OpenMath symbol is refused.</summary>
    [Fact]
    public void CsymbolWithoutCdNeedsAnOpenMathSymbolUrl()
    {
        Assert.Equal(8f, Binary("<csymbol cd=\"arith1\" definitionURL=\"http://www.openmath.org/cd/arith1#times\">plus</csymbol>"));
        Assert.Equal(15f, Binary("<csymbol definitionURL=\"http://www.openmath.org/cd/arith1#times\">plus</csymbol>"));
        foreach (var url in new[] { "http://example.org/cd/arith1#plus", "not a url", "http://www.openmath.org/cd/arith1", "#plus" })
        {
            var failure = Assert.Throws<FormatException>(() => Binary($"<csymbol definitionURL=\"{definition}\">plus</csymbol>"));
            Assert.Contains(definition, failure.Message, StringComparison.Ordinal);
        }
        var none = Assert.Throws<FormatException>(() => Binary("<csymbol>plus</csymbol>"));
        Assert.Contains("cd", none.Message, StringComparison.Ordinal);
    }
}
