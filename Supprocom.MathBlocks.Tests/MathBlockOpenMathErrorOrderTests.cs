namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the diagnostic code of each OpenMath full-program document error through the unified exchange API.</summary>
public sealed class MathBlockOpenMathErrorOrderTests
{
    private const string NodeIdentifierError = "id=\"n0\">|id=\"m0\">";
    private const string LastNodeIdentifierError = "id=\"n3\">|id=\"m3\">";
    private const string RootText = "</OMA></OMOBJ>|</OMA>text</OMOBJ>";
    private const string ExtraRootChild = "</OMA></OMOBJ>|</OMA><OMS></OMS></OMOBJ>";
    private const string TrailingComment = "</OMOBJ>|</OMOBJ><!--late-->";
    private const string LeadingComment = "<OMOBJ |<!--early--><OMOBJ ";
    private const string Version = "version=\"2.0\"|version=\"9.0\"";
    private const string ProgramHead = "name=\"program\"|name=\"programme\"";
    private const string NodesHead = "name=\"nodes\"|name=\"node\"";
    private const string OutputsHead = "name=\"outputs\"|name=\"results\"";
    private const string OutputReference = "<OMSTR>sum</OMSTR><OMR href=\"#n3\">|<OMSTR>sum</OMSTR><OMR href=\"#n99\">";
    private const string Truncated = "</OMOBJ>|</OMOBJ";

    /// <summary>Verifies each document error gives its diagnostic code.</summary>
    [Theory]
    [InlineData(LeadingComment, MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("<OMOBJ |<x></x><OMOBJ ", MathBlockFormulaDiagnosticCode.InvalidXml)]
    [InlineData("version=\"2.0\"|", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<OMOBJ |<OMOBJ extra=\"1\" ", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<OMOBJ |<OMOBJ xmlns:a=\"urn:a\" a:b=\"1\" ", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(Version, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("cdbase=\"|cdbase=\"x", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("cdgroup=\"|cdgroup=\"x", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(ExtraRootChild, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(NodeIdentifierError, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<OMSTR>x</OMSTR>|<OMSTR>x</OMSTR><OMSTR>y</OMSTR>", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<OMF hex=\"3FF0000000000000\">|<OMF hex=\"3FF0000000000000\"></OMF><OMF hex=\"3FF0000000000000\">", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("name=\"op.scalar.add.v1\"|name=\"plus\"", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<OMR href=\"#n1\"></OMR>|<OMR href=\"#n1\"></OMR><OMR href=\"#n1\"></OMR>", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("href=\"#n0\"|href=\"#x0\"", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("href=\"#n0\"|href=\"#n9\"", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("name=\"scalar\"|name=\"boolean\"", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<OMSTR>sum</OMSTR>|<OMSTR>sum</OMSTR><OMSTR>sum</OMSTR>", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<OMI>0</OMI><OMI>0</OMI>|<OMI>1</OMI><OMI>0</OMI>", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("name=\"unit\"></OMS>|name=\"unit\"></OMS><OMI>0</OMI>", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<OMI>0</OMI><OMI>1</OMI>|<OMI>0</OMI><OMI>0</OMI>", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("name=\"scalar\"|name=\"other\"", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<OMI>0</OMI><OMI>1</OMI>|<OMI>00</OMI><OMI>1</OMI>", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("hex=\"3FF0000000000000\"|hex=\"3ff0000000000000\"", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("hex=\"3FF0000000000000\"|hex=\"7FF0000000000000\"", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("hex=\"3FF0000000000000\"|hex=\"7FEFFFFFFFFFFFFF\"", MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(Truncated, MathBlockFormulaDiagnosticCode.InvalidXml)]
    [InlineData("<!DOCTYPE OMOBJ>", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("<OMSTR>x|\r\n<!DOCTYPE a><OMSTR>x", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("</OMOBJ>|</OMOBJ><!DOCTYPE a>", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("<OMOBJ |<!-- <!D --><OMOBJ ", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent)]
    public void ADocumentErrorGivesItsCode(string change, MathBlockFormulaDiagnosticCode code)
    {
        ArgumentNullException.ThrowIfNull(change);
        AssertCode(Change(CreateDocument(), change), code);
    }

    /// <summary>Verifies which of an early and a late error a document reports.</summary>
    [Theory]
    [InlineData(NodeIdentifierError, Truncated, MathBlockFormulaDiagnosticCode.InvalidXml)]
    [InlineData(Version, Truncated, MathBlockFormulaDiagnosticCode.InvalidXml)]
    [InlineData(LeadingComment, Version, MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData(NodeIdentifierError, TrailingComment, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(Version, NodeIdentifierError, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(NodeIdentifierError, RootText, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(NodeIdentifierError, ExtraRootChild, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(NodeIdentifierError, ProgramHead, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(NodeIdentifierError, NodesHead, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(NodeIdentifierError, OutputsHead, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(NodeIdentifierError, OutputReference, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(NodeIdentifierError, LastNodeIdentifierError, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData(OutputsHead, OutputReference, MathBlockFormulaDiagnosticCode.InvalidProgram)]
    [InlineData("<!DOCTYPE OMOBJ>", Truncated, MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("cdgroup=\"|cdgroup=<", "</OMA></OMOBJ>|<!DOCTYPE a></OMA></OMOBJ>", MathBlockFormulaDiagnosticCode.InvalidXml)]
    public void TwoErrorsReportOneCode(string first, string second, MathBlockFormulaDiagnosticCode code)
    {
        ArgumentNullException.ThrowIfNull(first);
        ArgumentNullException.ThrowIfNull(second);
        AssertCode(Change(Change(CreateDocument(), first), second), code);
    }

    /// <summary>Verifies each size and count limit and canonicality requirement.</summary>
    [Fact]
    public void LimitsGiveTheirCodes()
    {
        var text = CreateDocument();
        AssertCode(text, MathBlockFormulaDiagnosticCode.DocumentCharacterLimitExceeded, new() { MaximumDocumentCharacters = text.Length - 1 });
        AssertCode(text, MathBlockFormulaDiagnosticCode.InvalidProgram, new() { MaximumNodes = 1 });
        AssertCode(text, MathBlockFormulaDiagnosticCode.InvalidProgram, new() { MaximumOutputs = 1 });
        AssertCode(text, MathBlockFormulaDiagnosticCode.InvalidProgram, new() { MaximumValueElements = 1 });
        AssertCode(Change(text, "\n"), MathBlockFormulaDiagnosticCode.NoncanonicalSource, new() { RequireCanonicalSource = true });
    }

    /// <summary>Verifies empty, null, unexpected root, and shape errors.</summary>
    [Fact]
    public void SourcesAndShapesGiveTheirCodes()
    {
        var text = CreateDocument();

        AssertCode(string.Empty, MathBlockFormulaDiagnosticCode.SourceEmpty);
        Assert.False(MathBlockFormulaInterchange.TryImport(null, out _, out var nullDiagnostic));
        Assert.Equal(MathBlockFormulaDiagnosticCode.SourceNull, nullDiagnostic.Code);
        AssertCode("<x></x>", MathBlockFormulaDiagnosticCode.InvalidXml);

        var nodesEnd = text.LastIndexOf("<OMA>", text.IndexOf("name=\"outputs\"", StringComparison.Ordinal), StringComparison.Ordinal) - "</OMA>".Length;
        AssertCode(text.Insert(nodesEnd, "<OMA id=\"n4\"></OMA>"), MathBlockFormulaDiagnosticCode.InvalidProgram);

        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var matrix = builder.Constant(MathBlockValue.Matrix(new MathBlockMatrix(1, 2, [1f, 2f])));
        var matrixText = MathBlockFormulaInterchange.Export(builder.Output("result", matrix).Build(), MathBlockFormulaFormat.OpenMath);
        AssertCode(Change(matrixText, "<OMI>1</OMI><OMI>2</OMI>|<OMI>2</OMI><OMI>2</OMI>"), MathBlockFormulaDiagnosticCode.InvalidProgram);
    }

    private static string CreateDocument()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Scalar());
        var one = builder.Constant(MathBlockValue.Scalar(1f));
        var two = builder.Constant(MathBlockValue.Scalar(2f));
        var sum = builder.Apply("scalar.add", inputs: [x, one]);
        return MathBlockFormulaInterchange.Export(builder.Output("sum", sum).Output("two", two).Build(), MathBlockFormulaFormat.OpenMath);
    }

    // A change is the text to find and, after the bar, what replaces its first occurrence. Without a bar the text goes in front.
    private static string Change(string document, string change)
    {
        var parts = change.Split('|');
        if (parts.Length == 1)
            return change + document;
        var index = document.IndexOf(parts[0], StringComparison.Ordinal);
        Assert.True(index >= 0, parts[0]);
        return string.Concat(document.AsSpan(0, index), parts[1], document.AsSpan(index + parts[0].Length));
    }

    private static void AssertCode(
        string document,
        MathBlockFormulaDiagnosticCode code,
        MathBlockFormulaInterchangeOptions? options = null)
    {
        Assert.False(MathBlockFormulaInterchange.TryImport(document, out var program, out var diagnostic, options));
        Assert.Null(program);
        Assert.Equal(code, diagnostic.Code);
    }
}
