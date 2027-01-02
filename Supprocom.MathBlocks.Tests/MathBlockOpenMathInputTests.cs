namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for OpenMath input options, limits, diagnostics, and DTD handling via MathBlockFormulaInterchange.</summary>
public sealed class MathBlockOpenMathInputTests
{
    /// <summary>Verifies input options enforce each resource limit.</summary>
    [Fact]
    public void InputOptionsEnforceEachResourceLimit()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Scalar());
        var vector = builder.Constant(MathBlockValue.Vector([1f, 2f, 3f]));
        var sum = builder.Apply("scalar.add", inputs: [x, builder.Constant(MathBlockValue.Scalar(1f))]);
        var program = builder.Output("sum", sum).Output("vec", vector).Build();
        var text = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            text,
            new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = text.Length - 1 }));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            text,
            new MathBlockFormulaInterchangeOptions { MaximumNodes = 3 }));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            text,
            new MathBlockFormulaInterchangeOptions { MaximumOutputs = 1 }));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            text,
            new MathBlockFormulaInterchangeOptions { MaximumValueElements = 2 }));

        Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockFormulaInterchange.Import(
            text,
            new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = 0 }));
        Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockFormulaInterchange.Import(
            text,
            new MathBlockFormulaInterchangeOptions { MaximumNodes = 0 }));
        Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockFormulaInterchange.Import(
            text,
            new MathBlockFormulaInterchangeOptions { MaximumOutputs = 0 }));
        Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockFormulaInterchange.Import(
            text,
            new MathBlockFormulaInterchangeOptions { MaximumValueElements = 0 }));
    }

    /// <summary>Verifies canonical source options reject valid noncanonical input.</summary>
    [Fact]
    public void CanonicalSourceOptionsRejectValidNoncanonicalInput()
    {
        var canonical = MathBlockFormulaInterchange.Export(CreateSampleProgram("left"), MathBlockFormulaFormat.OpenMath);
        var noncanonical = string.Concat(canonical, "\n");
        var options = new MathBlockFormulaInterchangeOptions { RequireCanonicalSource = true };

        var imported = MathBlockFormulaInterchange.Import(canonical, options);
        Assert.Equal(canonical, MathBlockFormulaInterchange.Export(imported, MathBlockFormulaFormat.OpenMath));

        Assert.False(MathBlockFormulaInterchange.TryImport(noncanonical, out var failed, out var diagnostic, options));
        Assert.Null(failed);
        Assert.Equal(MathBlockFormulaDiagnosticCode.NoncanonicalSource, diagnostic.Code);
    }

    /// <summary>Verifies nonthrowing imports return stable diagnostics with line and column when available.</summary>
    [Fact]
    public void NonthrowingInputsReturnOneStableDiagnostic()
    {
        Assert.False(MathBlockFormulaInterchange.TryImport(null, out var nullProgram, out var nullDiagnostic));
        Assert.Null(nullProgram);
        Assert.Equal(MathBlockFormulaDiagnosticCode.SourceNull, nullDiagnostic.Code);

        Assert.False(MathBlockFormulaInterchange.TryImport(string.Empty, out var emptyProgram, out var emptyDiagnostic));
        Assert.Null(emptyProgram);
        Assert.Equal(MathBlockFormulaDiagnosticCode.SourceEmpty, emptyDiagnostic.Code);

        Assert.False(MathBlockFormulaInterchange.TryImport("<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\">\n<broken", out var xmlProgram, out var xmlDiagnostic));
        Assert.Null(xmlProgram);
        Assert.Equal(MathBlockFormulaDiagnosticCode.InvalidXml, xmlDiagnostic.Code);
        Assert.Equal(2, xmlDiagnostic.Line);
        Assert.NotNull(xmlDiagnostic.Column);
    }

    /// <summary>Verifies DTD inputs return the exact unsupported content diagnostic.</summary>
    [Fact]
    public void DTDInputsReturnTheExactUnsupportedContentDiagnostic()
    {
        var text = string.Concat(
            "<!DOCTYPE OMOBJ [<!ENTITY external SYSTEM \"file:///not-read\">]>",
            MathBlockFormulaInterchange.Export(CreateSampleProgram("left"), MathBlockFormulaFormat.OpenMath));

        AssertUnsupportedDocumentContent(text);
    }

    /// <summary>Verifies DTD text inside CDATA remains valid.</summary>
    [Fact]
    public void DTDTextInsideCDATARemainsValid()
    {
        var expected = MathBlockFormulaInterchange.Export(CreateSampleProgram("<!DOCTYPE"), MathBlockFormulaFormat.OpenMath);
        var source = expected.Replace(
            "<OMSTR>&lt;!DOCTYPE</OMSTR>",
            "<OMSTR><![CDATA[<!DOCTYPE]]></OMSTR>",
            StringComparison.Ordinal);

        Assert.NotEqual(expected, source, StringComparer.Ordinal);
        Assert.Equal(expected, MathBlockFormulaInterchange.Export(MathBlockFormulaInterchange.Import(source), MathBlockFormulaFormat.OpenMath));
    }

    /// <summary>Verifies lexical context markers do not hide DTD diagnostics.</summary>
    [Theory]
    [InlineData("<!-- <![CDATA[ --><!DOCTYPE OMOBJ>")]
    [InlineData("<?probe <![CDATA[ ?><!DOCTYPE OMOBJ>")]
    public void LexicalContextMarkersDoNotHideDTDDiagnostics(string prefix)
    {
        var text = string.Concat(prefix, MathBlockFormulaInterchange.Export(CreateSampleProgram("left"), MathBlockFormulaFormat.OpenMath));
        AssertUnsupportedDocumentContent(text);
    }

    /// <summary>Verifies every operation round trips through full-program OpenMath.</summary>
    [Fact]
    public void EveryOperationRoundTripsThroughFullProgramOpenMath()
    {
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            var regressionCase = operation.RegressionCases[0];
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var inputs = new int[regressionCase.Inputs.Count];
            for (var index = 0; index < inputs.Length; index++)
                inputs[index] = builder.Constant(regressionCase.Inputs[index]);
            var result = builder.Apply(operation.Identifier, operation.Version, inputs);
            var program = builder.Output("result", result).Build();

            var xml = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
            Assert.True(MathBlockFormulaInterchange.TryImport(xml, out var imported, out var diagnostic));
            Assert.Null(diagnostic);
            Assert.Equal(program.Fingerprint, imported.Fingerprint);
        }
    }

    private static void AssertUnsupportedDocumentContent(string text)
    {
        Assert.False(MathBlockFormulaInterchange.TryImport(text, out var program, out var diagnostic));
        Assert.Null(program);
        Assert.Equal(MathBlockFormulaDiagnosticCode.UnsupportedDocumentContent, diagnostic.Code);
    }

    private static MathBlockProgram CreateSampleProgram(string inputName)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input(inputName, MathBlockType.Scalar());
        var right = builder.Constant(MathBlockValue.Scalar(2f));
        var sum = builder.Apply("scalar.add", inputs: [left, right]);
        return builder.Output("sum", sum).Build();
    }
}
