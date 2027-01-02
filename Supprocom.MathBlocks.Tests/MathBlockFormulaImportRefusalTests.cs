namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that a refusal says which element, where it stands and what is accepted instead.</summary>
public sealed class MathBlockFormulaImportRefusalTests
{
    private static readonly Dictionary<string, MathBlockType> Types = new(StringComparer.Ordinal)
    {
        ["x"] = MathBlockType.Vector(),
        ["y"] = MathBlockType.Vector()
    };

    /// <summary>Verifies the place and the accepted alternative of each kind of refusal.</summary>
    [Theory]
    [InlineData("<apply><determinant/>\n<ci>x</ci></apply>", "linalg1:determinant", "At <apply>, line 1, column 2.", "scalarproduct")]
    [InlineData("<apply><plus/><ci>x</ci>\n  <ci>z</ci></apply>", "'z' has no type binding", "At <ci>, line 2, column 4.", "which name: x, y")]
    [InlineData("<apply><plus/><ci>x</ci>\n<interval/></apply>", "<interval>", "At <interval>, line 2, column 2.", "Accepted are <apply>")]
    [InlineData("<apply><csymbol>statistics.no-such-thing</csymbol><ci>x</ci></apply>", "statistics.no-such-thing", "At <apply>, line 1, column 2.", "by name")]
    [InlineData("<apply><csymbol>statistics.pearson-correlation</csymbol><ci>x</ci></apply>", "statistics.pearson-correlation", "At <apply>, line 1, column 2.", "takes 2 argument")]
    public void ARefusalNamesTheElementItsPlaceAndWhatIsAccepted(string source, string element, string place, string accepted)
    {
        var failure = Assert.Throws<FormatException>(
            () => MathBlockFormulaInterchange.Import(source, new MathBlockFormulaInterchangeOptions { InputTypes = Types, OutputName = "result" }));
        Assert.Contains(element, failure.Message, StringComparison.Ordinal);
        Assert.Contains(place, failure.Message, StringComparison.Ordinal);
        Assert.Contains(accepted, failure.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies that the refusals of the XML, the root, the vocabulary and the semantics give their place too.</summary>
    [Theory]
    [InlineData("<apply><plus/><ci>x</ci>\n<ci>y</apply>", "not valid XML", "At line 2, column ")]
    [InlineData("\n<mrow><ci>x</ci></mrow>", "root does not match", "At <mrow>, line 2, column 2.")]
    [InlineData("<apply><plus/><ci>x</ci>\n<ci xmlns=\"urn:other\">y</ci></apply>", "mixes XML vocabularies", "At <ci>, line 2, column 2.")]
    [InlineData("<math xmlns=\"http://www.w3.org/1998/Math/MathML\">\n<semantics/></math>", "semantics element is empty", "At <semantics>, line 2, column 2.")]
    [InlineData("<apply><plus/><ci>x</ci>\n<!-- note --><ci>y</ci></apply>", "unsupported content", "At line 2, column ")]
    public void ARefusalOfTheDocumentGivesItsPlace(string source, string reason, string place)
    {
        var failure = Assert.Throws<FormatException>(
            () => MathBlockFormulaInterchange.Import(source, new MathBlockFormulaInterchangeOptions { InputTypes = Types, OutputName = "result" }));
        Assert.Contains(reason, failure.Message, StringComparison.Ordinal);
        Assert.Contains(place, failure.Message, StringComparison.Ordinal);
    }
}
