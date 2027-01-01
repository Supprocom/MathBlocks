using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the diagnostic code of each document error and which of two errors a document reports.</summary>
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
    [InlineData(LeadingComment, MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("<OMOBJ |<x></x><OMOBJ ", MathBlockOpenMathDiagnosticCode.InvalidXml)]
    [InlineData("version=\"2.0\"|", MathBlockOpenMathDiagnosticCode.MissingAttribute)]
    [InlineData("<OMOBJ |<OMOBJ extra=\"1\" ", MathBlockOpenMathDiagnosticCode.UnsupportedAttribute)]
    [InlineData("<OMOBJ |<OMOBJ xmlns:a=\"urn:a\" a:b=\"1\" ", MathBlockOpenMathDiagnosticCode.UnsupportedAttributeNamespace)]
    [InlineData(Version, MathBlockOpenMathDiagnosticCode.UnsupportedOpenMathVersion)]
    [InlineData("cdbase=\"|cdbase=\"x", MathBlockOpenMathDiagnosticCode.UnsupportedContentDictionaryBase)]
    [InlineData("cdgroup=\"|cdgroup=\"x", MathBlockOpenMathDiagnosticCode.UnsupportedContentDictionaryGroup)]
    [InlineData(ExtraRootChild, MathBlockOpenMathDiagnosticCode.InvalidProgramEnvelope)]
    [InlineData(NodeIdentifierError, MathBlockOpenMathDiagnosticCode.InvalidNodeIdentifier)]
    [InlineData("<OMSTR>x</OMSTR>|<OMSTR>x</OMSTR><OMSTR>y</OMSTR>", MathBlockOpenMathDiagnosticCode.InvalidInputNode)]
    [InlineData("<OMF hex=\"3FF0000000000000\">|<OMF hex=\"3FF0000000000000\"></OMF><OMF hex=\"3FF0000000000000\">", MathBlockOpenMathDiagnosticCode.InvalidConstantNode)]
    [InlineData("name=\"op.scalar.add.v1\"|name=\"plus\"", MathBlockOpenMathDiagnosticCode.UnsupportedOperationSymbol)]
    [InlineData("<OMR href=\"#n1\"></OMR>|<OMR href=\"#n1\"></OMR><OMR href=\"#n1\"></OMR>", MathBlockOpenMathDiagnosticCode.OperationArityMismatch)]
    [InlineData("href=\"#n0\"|href=\"#x0\"", MathBlockOpenMathDiagnosticCode.InvalidReference)]
    [InlineData("href=\"#n0\"|href=\"#n9\"", MathBlockOpenMathDiagnosticCode.ForwardReference)]
    [InlineData("name=\"scalar\"|name=\"boolean\"", MathBlockOpenMathDiagnosticCode.IncompatibleNodeTypes)]
    [InlineData("<OMSTR>sum</OMSTR>|<OMSTR>sum</OMSTR><OMSTR>sum</OMSTR>", MathBlockOpenMathDiagnosticCode.InvalidOutput)]
    [InlineData("<OMI>0</OMI><OMI>0</OMI>|<OMI>1</OMI><OMI>0</OMI>", MathBlockOpenMathDiagnosticCode.UnsupportedType)]
    [InlineData("name=\"unit\"></OMS>|name=\"unit\"></OMS><OMI>0</OMI>", MathBlockOpenMathDiagnosticCode.InvalidUnit)]
    [InlineData("<OMI>0</OMI><OMI>1</OMI>|<OMI>0</OMI><OMI>0</OMI>", MathBlockOpenMathDiagnosticCode.InvalidRational)]
    [InlineData("name=\"scalar\"|name=\"other\"", MathBlockOpenMathDiagnosticCode.InvalidValueKind)]
    [InlineData("<OMI>0</OMI><OMI>1</OMI>|<OMI>00</OMI><OMI>1</OMI>", MathBlockOpenMathDiagnosticCode.InvalidValue)]
    [InlineData("hex=\"3FF0000000000000\"|hex=\"3ff0000000000000\"", MathBlockOpenMathDiagnosticCode.InvalidBinary64)]
    [InlineData("hex=\"3FF0000000000000\"|hex=\"7FF0000000000000\"", MathBlockOpenMathDiagnosticCode.NonfiniteBinary64)]
    [InlineData("hex=\"3FF0000000000000\"|hex=\"7FEFFFFFFFFFFFFF\"", MathBlockOpenMathDiagnosticCode.NonfiniteBinary64)]
    [InlineData(Truncated, MathBlockOpenMathDiagnosticCode.InvalidXml)]
    [InlineData("<!DOCTYPE OMOBJ>", MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("<OMSTR>x|\r\n<!DOCTYPE a><OMSTR>x", MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("</OMOBJ>|</OMOBJ><!DOCTYPE a>", MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("<OMOBJ |<!-- <!D --><OMOBJ ", MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)]
    public void ADocumentErrorGivesItsCode(string change, MathBlockOpenMathDiagnosticCode code)
    {
        ArgumentNullException.ThrowIfNull(change);
        AssertCode(Change(CreateDocument(), change), code);
    }

    /// <summary>Verifies which of an early and a late error a document reports.</summary>
    [Theory]
    [InlineData(NodeIdentifierError, Truncated, MathBlockOpenMathDiagnosticCode.InvalidXml)]
    [InlineData(Version, Truncated, MathBlockOpenMathDiagnosticCode.InvalidXml)]
    [InlineData(LeadingComment, Truncated, MathBlockOpenMathDiagnosticCode.InvalidXml)]
    [InlineData(LeadingComment, Version, MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData(NodeIdentifierError, TrailingComment, MathBlockOpenMathDiagnosticCode.InvalidNodeIdentifier)]
    [InlineData(Version, NodeIdentifierError, MathBlockOpenMathDiagnosticCode.UnsupportedOpenMathVersion)]
    [InlineData(NodeIdentifierError, RootText, MathBlockOpenMathDiagnosticCode.InvalidValue)]
    [InlineData(NodeIdentifierError, ExtraRootChild, MathBlockOpenMathDiagnosticCode.InvalidProgramEnvelope)]
    [InlineData(NodeIdentifierError, ProgramHead, MathBlockOpenMathDiagnosticCode.InvalidValue)]
    [InlineData(NodeIdentifierError, NodesHead, MathBlockOpenMathDiagnosticCode.InvalidValue)]
    [InlineData(NodeIdentifierError, OutputsHead, MathBlockOpenMathDiagnosticCode.InvalidNodeIdentifier)]
    [InlineData(NodeIdentifierError, OutputReference, MathBlockOpenMathDiagnosticCode.InvalidNodeIdentifier)]
    [InlineData(NodeIdentifierError, LastNodeIdentifierError, MathBlockOpenMathDiagnosticCode.InvalidNodeIdentifier)]
    [InlineData(OutputsHead, OutputReference, MathBlockOpenMathDiagnosticCode.InvalidValue)]
    [InlineData("<!DOCTYPE OMOBJ>", Truncated, MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)]
    [InlineData("cdgroup=\"|cdgroup=<", "</OMA></OMOBJ>|<!DOCTYPE a></OMA></OMOBJ>", MathBlockOpenMathDiagnosticCode.InvalidXml)]
    public void TwoErrorsReportOneCode(string first, string second, MathBlockOpenMathDiagnosticCode code)
    {
        ArgumentNullException.ThrowIfNull(first);
        ArgumentNullException.ThrowIfNull(second);
        AssertCode(Change(Change(CreateDocument(), first), second), code);
    }

    /// <summary>Verifies each size and count limit, and a count limit beside a node error.</summary>
    [Fact]
    public void LimitsGiveTheirCodes()
    {
        var text = CreateDocument();
        AssertCode(text, MathBlockOpenMathDiagnosticCode.DocumentCharacterLimitExceeded, new() { MaximumDocumentCharacters = text.Length - 1 });
        // An XML error in front of the place where a source is cut by its limit is reached first.
        using var cut = new StringReader(Change(text, "cdgroup=\"|cdgroup=<"));
        Assert.Equal(
            MathBlockOpenMathDiagnosticCode.InvalidXml,
            MathBlockOpenMath.TryRead(cut, new() { MaximumDocumentCharacters = text.Length - 1 }).Diagnostic?.Code);
        AssertCode(text, MathBlockOpenMathDiagnosticCode.NodeLimitExceeded, new() { MaximumNodes = 1 });
        AssertCode(text, MathBlockOpenMathDiagnosticCode.OutputLimitExceeded, new() { MaximumOutputs = 1 });
        AssertCode(text, MathBlockOpenMathDiagnosticCode.ValueElementLimitExceeded, new() { MaximumValueElements = 1 });
        AssertCode(Change(text, NodeIdentifierError), MathBlockOpenMathDiagnosticCode.InvalidNodeIdentifier, new() { MaximumNodes = 1 });
        AssertCode(Change(text, LastNodeIdentifierError), MathBlockOpenMathDiagnosticCode.NodeLimitExceeded, new() { MaximumNodes = 1 });
        AssertCode(Change(text, NodeIdentifierError), MathBlockOpenMathDiagnosticCode.InvalidNodeIdentifier, new() { MaximumOutputs = 1 });
        AssertCode(Change(text, "\n"), MathBlockOpenMathDiagnosticCode.NoncanonicalSourceRequired, new() { RequireCanonicalSource = true });
    }

    /// <summary>Verifies the codes of empty, missing, oversized and wrongly encoded sources and of the remaining shapes.</summary>
    [Fact]
    public void SourcesAndShapesGiveTheirCodes()
    {
        var text = CreateDocument();
        var bytes = Encoding.UTF8.GetBytes(text);
        var malformed = bytes.ToArray();
        malformed[10] = 0xFF;

        AssertCode(string.Empty, MathBlockOpenMathDiagnosticCode.SourceEmpty);
        Assert.Equal(MathBlockOpenMathDiagnosticCode.SourceNull, MathBlockOpenMath.TryImport(null).Diagnostic?.Code);
        Assert.Equal(
            MathBlockOpenMathDiagnosticCode.DocumentByteLimitExceeded,
            MathBlockOpenMath.TryImportUtf8(bytes, new() { MaximumDocumentBytes = bytes.Length - 1 }).Diagnostic?.Code);
        Assert.Equal(MathBlockOpenMathDiagnosticCode.InvalidUtf8, MathBlockOpenMath.TryImportUtf8(malformed).Diagnostic?.Code);
        Assert.Equal(
            MathBlockOpenMathDiagnosticCode.UnsupportedEncoding,
            MathBlockOpenMath.TryImportUtf8(Encoding.Unicode.GetBytes(text)).Diagnostic?.Code);
        AssertCode("<x></x>", MathBlockOpenMathDiagnosticCode.UnexpectedElement);

        var nodesEnd = text.LastIndexOf("<OMA>", text.IndexOf("name=\"outputs\"", StringComparison.Ordinal), StringComparison.Ordinal) - "</OMA>".Length;
        AssertCode(text.Insert(nodesEnd, "<OMA id=\"n4\"></OMA>"), MathBlockOpenMathDiagnosticCode.InvalidNodeCollection);

        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var matrix = builder.Constant(MathBlockValue.Matrix(new MathBlockMatrix(1, 2, [1f, 2f])));
        var matrixText = MathBlockOpenMath.Export(builder.Output("result", matrix).Build());
        AssertCode(Change(matrixText, "<OMI>1</OMI><OMI>2</OMI>|<OMI>2</OMI><OMI>2</OMI>"), MathBlockOpenMathDiagnosticCode.InvalidShape);
    }

    /// <summary>Verifies each reader reports the limit of a sound document that is one character or one byte longer than it.</summary>
    [Fact]
    public async Task ReadersReportTheLimitThatCutsASoundDocumentAsync()
    {
        var text = CreateDocument();
        var bytes = Encoding.UTF8.GetBytes(text);
        var characterLimit = new MathBlockOpenMathImportOptions { MaximumDocumentCharacters = text.Length - 1 };
        var byteLimit = new MathBlockOpenMathImportOptions { MaximumDocumentBytes = bytes.Length - 1 };

        using var reader = new StringReader(text);
        using var asyncReader = new StringReader(text);
        using var stream = new MemoryStream(bytes);
        using var asyncStream = new MemoryStream(bytes);

        Assert.Equal(
            MathBlockOpenMathDiagnosticCode.DocumentCharacterLimitExceeded,
            MathBlockOpenMath.TryRead(reader, characterLimit).Diagnostic?.Code);
        Assert.Equal(
            MathBlockOpenMathDiagnosticCode.DocumentCharacterLimitExceeded,
            (await MathBlockOpenMath.TryReadAsync(asyncReader, characterLimit)).Diagnostic?.Code);
        Assert.Equal(
            MathBlockOpenMathDiagnosticCode.DocumentByteLimitExceeded,
            MathBlockOpenMath.TryReadUtf8(stream, byteLimit).Diagnostic?.Code);
        Assert.Equal(
            MathBlockOpenMathDiagnosticCode.DocumentByteLimitExceeded,
            (await MathBlockOpenMath.TryReadUtf8Async(asyncStream, byteLimit)).Diagnostic?.Code);
    }

    private static string CreateDocument()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Scalar());
        var one = builder.Constant(MathBlockValue.Scalar(1f));
        var two = builder.Constant(MathBlockValue.Scalar(2f));
        var sum = builder.Apply("scalar.add", inputs: [x, one]);
        return MathBlockOpenMath.Export(builder.Output("sum", sum).Output("two", two).Build());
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
        MathBlockOpenMathDiagnosticCode code,
        MathBlockOpenMathImportOptions? options = null) =>
        Assert.Equal(code, MathBlockOpenMath.TryImport(document, options).Diagnostic?.Code);
}
