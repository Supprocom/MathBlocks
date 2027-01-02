namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies canonicality, normalization via re-export, and diagnostics on MathBlockFormulaInterchange.</summary>
public sealed class MathBlockOpenMathValidationTests
{
    /// <summary>Verifies canonical and noncanonical documents behave consistently under RequireCanonicalSource.</summary>
    [Fact]
    public void CanonicalAndNoncanonicalDocumentsRespectRequireCanonicalSource()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Scalar());
        var one = builder.Constant(MathBlockValue.Scalar(1f));
        var program = builder.Output("sum", builder.Apply("scalar.add", inputs: [x, one])).Build();

        var canonical = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
        var noncanonical = string.Concat(" ", canonical);

        Assert.True(MathBlockFormulaInterchange.TryImport(
            canonical,
            out var canonicalProgram,
            out var canonicalDiagnostic,
            new MathBlockFormulaInterchangeOptions { RequireCanonicalSource = true }));
        Assert.Null(canonicalDiagnostic);
        Assert.Equal(program.Fingerprint, canonicalProgram.Fingerprint);

        Assert.False(MathBlockFormulaInterchange.TryImport(
            noncanonical,
            out var rejectedProgram,
            out var rejectedDiagnostic,
            new MathBlockFormulaInterchangeOptions { RequireCanonicalSource = true }));
        Assert.Null(rejectedProgram);
        Assert.Equal(MathBlockFormulaDiagnosticCode.NoncanonicalSource, rejectedDiagnostic.Code);

        var normalized = MathBlockFormulaInterchange.Export(
            MathBlockFormulaInterchange.Import(noncanonical),
            MathBlockFormulaFormat.OpenMath);
        Assert.Equal(canonical, normalized);
    }

    /// <summary>Verifies null source and invalid XML report structured diagnostics.</summary>
    [Fact]
    public void NullAndInvalidSourcesReportStructuredDiagnostics()
    {
        Assert.False(MathBlockFormulaInterchange.TryImport(null, out var nullProgram, out var nullDiagnostic));
        Assert.Null(nullProgram);
        Assert.Equal(MathBlockFormulaDiagnosticCode.SourceNull, nullDiagnostic.Code);
        Assert.Null(nullDiagnostic.Line);
        Assert.Null(nullDiagnostic.Column);

        Assert.False(MathBlockFormulaInterchange.TryImport("<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\">\n<broken", out var brokenProgram, out var brokenDiagnostic));
        Assert.Null(brokenProgram);
        Assert.Equal(MathBlockFormulaDiagnosticCode.InvalidXml, brokenDiagnostic.Code);
        Assert.Equal(2, brokenDiagnostic.Line);
        Assert.NotNull(brokenDiagnostic.Column);
    }

    /// <summary>Verifies export rejects null and custom-operation programs.</summary>
    [Fact]
    public void ExportRejectsNullAndOutsideProfilePrograms()
    {
        Assert.Throws<ArgumentNullException>(() => MathBlockFormulaInterchange.Export(null!, MathBlockFormulaFormat.OpenMath));

        var custom = new MathBlockOperation(
            "custom.only",
            1,
            1,
            types => types[0],
            inputs => inputs[0],
            [new MathBlockRegressionCase("one", [MathBlockValue.Scalar(1f)], MathBlockValue.Scalar(1f))],
            new MathBlockPerformanceCase([MathBlockValue.Scalar(1f)]));
        var registry = new MathBlockRegistry([custom]);
        var builder = new MathBlockProgramBuilder(registry);
        var x = builder.Input("x", MathBlockType.Scalar());
        var program = builder.Output("y", builder.Apply("custom.only", inputs: [x])).Build();

        Assert.Throws<InvalidOperationException>(() => MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath));
        Assert.Throws<InvalidOperationException>(() => MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.ContentMathMl));
    }
}
