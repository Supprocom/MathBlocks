using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the diagnostic code and message of each formula error, in both formats, and which of two errors a document reports.
/// </summary>
public sealed class MathBlockFormulaErrorOrderTests
{
    private const string Empty = "The formula source is empty.";
    private const string NotXml = "The formula source is not valid XML.";
    private const string OtherRoot = "The formula document root does not match its format.";
    private const string Unsupported = "The formula document contains unsupported content.";
    private const string Missing = "The formula exact annotation is missing.";
    private const string Duplicate = "The formula has duplicate exact annotations.";
    private const string Invalid = "The formula exact annotation is invalid.";
    private const string UnknownVersion =
        "The formula exact annotation is invalid: OpenMath operation 'scalar.add@9' is not registered; available version(s): 1.";
    private const string TwoOutputs = "A formula annotation must contain exactly one output.";
    private const string Mismatch = "The formula expression does not match its exact annotation or canonical form.";

    /// <summary>Verifies each document error gives its diagnostic code and message.</summary>
    [Theory]
    [InlineData("empty", MathBlockFormulaDiagnosticCode.SourceEmpty, Empty)]
    [InlineData("truncated", MathBlockFormulaDiagnosticCode.InvalidXml, NotXml)]
    [InlineData("other root", MathBlockFormulaDiagnosticCode.InvalidXml, OtherRoot)]
    [InlineData("leading comment", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent, Unsupported)]
    [InlineData("no annotation", MathBlockFormulaDiagnosticCode.MissingExactAnnotation, Missing)]
    [InlineData("annotation twice", MathBlockFormulaDiagnosticCode.DuplicateExactAnnotation, Duplicate)]
    [InlineData("bad annotation", MathBlockFormulaDiagnosticCode.InvalidExactAnnotation, Invalid)]
    [InlineData("unknown version", MathBlockFormulaDiagnosticCode.InvalidExactAnnotation, UnknownVersion)]
    [InlineData("two outputs", MathBlockFormulaDiagnosticCode.InvalidExactAnnotation, TwoOutputs)]
    [InlineData("other operator", MathBlockFormulaDiagnosticCode.VisibleExpressionMismatch, Mismatch)]
    public void ADocumentErrorGivesItsCodeAndMessage(string fault, MathBlockFormulaDiagnosticCode code, string message)
    {
        foreach (var format in Enum.GetValues<MathBlockFormulaFormat>())
            AssertDiagnostic(code, message, MathBlockFormulaInterchange.TryImport(Change(format, CreateDocument(format), fault), format).Diagnostic);
    }

    /// <summary>Verifies that of two errors the one that stands first in the document is reported.</summary>
    [Theory]
    [InlineData("leading comment", "truncated", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent, Unsupported)]
    [InlineData("annotation twice", "leading comment", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent, Unsupported)]
    [InlineData("annotation twice", "truncated", MathBlockFormulaDiagnosticCode.DuplicateExactAnnotation, Duplicate)]
    [InlineData("no annotation", "truncated", MathBlockFormulaDiagnosticCode.InvalidXml, NotXml)]
    [InlineData("bad annotation", "trailing comment", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent, Unsupported)]
    public void TwoErrorsReportTheFirst(string first, string second, MathBlockFormulaDiagnosticCode code, string message)
    {
        foreach (var format in Enum.GetValues<MathBlockFormulaFormat>())
        {
            var document = Change(format, Change(format, CreateDocument(format), first), second);
            AssertDiagnostic(code, message, MathBlockFormulaInterchange.TryImport(document, format).Diagnostic);
        }
    }

    /// <summary>Verifies that every node directly behind the exact annotation is seen.</summary>
    [Theory]
    [InlineData("annotation twice", MathBlockFormulaDiagnosticCode.DuplicateExactAnnotation, Duplicate)]
    [InlineData("comment behind annotation", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent, Unsupported)]
    [InlineData("instruction behind annotation", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent, Unsupported)]
    [InlineData("annotation twice and comment", MathBlockFormulaDiagnosticCode.DuplicateExactAnnotation, Duplicate)]
    [InlineData("comment and annotation twice", MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent, Unsupported)]
    public void WhatStandsBehindTheAnnotationIsSeen(string fault, MathBlockFormulaDiagnosticCode code, string message)
    {
        foreach (var format in Enum.GetValues<MathBlockFormulaFormat>())
            AssertDiagnostic(code, message, MathBlockFormulaInterchange.TryImport(Change(format, CreateDocument(format), fault), format).Diagnostic);
    }

    /// <summary>Verifies the codes and messages of missing, oversized and wrongly encoded sources.</summary>
    [Fact]
    public void SourcesGiveTheirCodesAndMessages()
    {
        foreach (var format in Enum.GetValues<MathBlockFormulaFormat>())
        {
            var text = CreateDocument(format);
            var bytes = Encoding.UTF8.GetBytes(text);
            var malformed = bytes.ToArray();
            malformed[10] = 0xFF;

            AssertDiagnostic(
                MathBlockFormulaDiagnosticCode.SourceNull,
                "The formula source is null.",
                MathBlockFormulaInterchange.TryImport(null, format).Diagnostic);
            AssertDiagnostic(
                MathBlockFormulaDiagnosticCode.DocumentCharacterLimitExceeded,
                "The formula source exceeds the character limit.",
                MathBlockFormulaInterchange.TryImport(text, format, new() { MaximumDocumentCharacters = text.Length - 1 }).Diagnostic);
            AssertDiagnostic(
                MathBlockFormulaDiagnosticCode.DocumentByteLimitExceeded,
                "The formula source exceeds the byte limit.",
                MathBlockFormulaInterchange.TryImportUtf8(bytes, format, new() { MaximumDocumentUtf8Bytes = bytes.Length - 1 }).Diagnostic);
            AssertDiagnostic(
                MathBlockFormulaDiagnosticCode.InvalidUtf8,
                "The formula UTF-8 source is invalid.",
                MathBlockFormulaInterchange.TryImportUtf8(malformed, format).Diagnostic);
        }
    }

    /// <summary>Verifies the codes and messages of a missing program and of an unusable output name.</summary>
    [Fact]
    public void ProgramsGiveTheirCodesAndMessages()
    {
        const MathBlockFormulaFormat format = MathBlockFormulaFormat.OpenMath;
        var program = CreateBuilder().Build();
        AssertDiagnostic(
            MathBlockFormulaDiagnosticCode.ProgramNull,
            "The MathBlocks program is null.",
            MathBlockFormulaInterchange.ValidateProgram(null, "sum", format).Diagnostic);
        AssertDiagnostic(
            MathBlockFormulaDiagnosticCode.InvalidOutputName,
            "A canonical output name is required. (Parameter 'outputName')",
            MathBlockFormulaInterchange.ValidateProgram(program, " sum", format).Diagnostic);
        AssertDiagnostic(
            MathBlockFormulaDiagnosticCode.MissingOutput,
            "Program output 'none' is missing.",
            MathBlockFormulaInterchange.ValidateProgram(program, "none", format).Diagnostic);
    }

    // The program x + 1 with the output "sum"; "two" gives a second output.
    private static MathBlockProgramBuilder CreateBuilder()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Scalar());
        var one = builder.Constant(MathBlockValue.Scalar(1f));
        return builder.Output("sum", builder.Apply("scalar.add", inputs: [x, one]));
    }

    private static string CreateDocument(MathBlockFormulaFormat format) =>
        MathBlockFormulaInterchange.Export(CreateBuilder().Build(), "sum", format);

    private static string Change(MathBlockFormulaFormat format, string document, string fault)
    {
        var openMath = format == MathBlockFormulaFormat.OpenMath;
        var closing = openMath ? "</OMSTR>" : "</annotation>";
        // The annotation with its symbol, as it stands in the document.
        var start = document.IndexOf(openMath ? "<OMATP>" : "<annotation", StringComparison.Ordinal) + (openMath ? "<OMATP>".Length : 0);
        var end = document.IndexOf(closing, StringComparison.Ordinal) + closing.Length;
        var annotation = document[start..end];
        return fault switch
        {
            "empty" => string.Empty,
            "truncated" => document[..^1],
            "other root" => "<x></x>",
            "leading comment" => "<!--early-->" + document,
            "trailing comment" => document + "<!--late-->",
            "no annotation" => openMath
                ? Replace(document, "<OMATP><OMS cd=\"", "<OMATP><OMS cd=\"x")
                : Replace(document, "encoding=\"", "encoding=\"x"),
            "annotation twice" => document.Insert(end, annotation),
            "comment behind annotation" => document.Insert(end, "<!--late-->"),
            "instruction behind annotation" => document.Insert(end, "<?late?>"),
            "annotation twice and comment" => document.Insert(end, annotation + "<!--late-->"),
            "comment and annotation twice" => document.Insert(end, "<!--late-->" + annotation),
            "bad annotation" => Replace(document, "&lt;OMOBJ ", "&lt;OMOBJ extra=\"1\" "),
            "unknown version" => Replace(document, "op.scalar.add.v1", "op.scalar.add.v9"),
            "two outputs" => Replace(document, annotation, ReplaceAnnotationText(annotation, openMath, closing)),
            "other operator" => openMath
                ? Replace(document, "name=\"plus\"", "name=\"times\"")
                : Replace(document, ">plus</csymbol>", ">times</csymbol>"),
            _ => throw new ArgumentOutOfRangeException(nameof(fault))
        };
    }

    // The annotation with the exact text of a program that has two outputs.
    private static string ReplaceAnnotationText(string annotation, bool openMath, string closing)
    {
        var builder = CreateBuilder();
        var exact = MathBlockOpenMath.Export(builder.Output("two", builder.Constant(MathBlockValue.Scalar(2f))).Build());
        var escaped = exact
            .Replace("&", "&amp;", StringComparison.Ordinal)
            .Replace("<", "&lt;", StringComparison.Ordinal)
            .Replace(">", "&gt;", StringComparison.Ordinal);
        var opening = openMath ? "<OMSTR>" : ">";
        var start = annotation.IndexOf(opening, openMath ? 0 : "<annotation".Length, StringComparison.Ordinal) + opening.Length;
        return string.Concat(annotation.AsSpan(0, start), escaped, closing);
    }

    private static string Replace(string document, string text, string replacement)
    {
        var index = document.IndexOf(text, StringComparison.Ordinal);
        Assert.True(index >= 0, text);
        return string.Concat(document.AsSpan(0, index), replacement, document.AsSpan(index + text.Length));
    }

    private static void AssertDiagnostic(
        MathBlockFormulaDiagnosticCode code,
        string message,
        MathBlockFormulaDiagnostic? diagnostic)
    {
        Assert.NotNull(diagnostic);
        Assert.Equal((code, message), (diagnostic.Code, diagnostic.Message));
    }
}
