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
            () => MathBlockFormulaInterchange.Import(source, MathBlockFormulaFormat.ContentMathMl, Types, "result"));
        Assert.Contains(element, failure.Message, StringComparison.Ordinal);
        Assert.Contains(place, failure.Message, StringComparison.Ordinal);
        Assert.Contains(accepted, failure.Message, StringComparison.Ordinal);
    }
}
