namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that legacy OpenMath types are internalized and full-program OpenMath works via MathBlockFormulaInterchange.</summary>
public sealed class MathBlockOpenMathApiTests
{
    /// <summary>Verifies no public MathBlockOpenMath types remain exported.</summary>
    [Fact]
    public void PublicOpenMathTypesAreInternalized()
    {
        var names = typeof(MathBlockFormulaInterchange).Assembly
            .GetExportedTypes()
            .Where(type => string.Equals(type.Namespace, typeof(MathBlockFormulaInterchange).Namespace, StringComparison.Ordinal))
            .Select(type => type.Name)
            .Where(name => name.StartsWith("MathBlockOpenMath", StringComparison.Ordinal))
            .Order(StringComparer.Ordinal)
            .ToArray();

        Assert.Empty(names);
    }

    /// <summary>Verifies full-program OpenMath export and import work through the unified API.</summary>
    [Fact]
    public void FullProgramOpenMathRoundTripsThroughUnifiedApi()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Scalar());
        var one = builder.Constant(MathBlockValue.Scalar(1f));
        var two = builder.Constant(MathBlockValue.Scalar(2f));
        var program = builder
            .Output("plusOne", builder.Apply("scalar.add", inputs: [x, one]))
            .Output("plusTwo", builder.Apply("scalar.add", inputs: [x, two]))
            .Build();

        var xml = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
        var imported = MathBlockFormulaInterchange.Import(xml);
        Assert.Equal(program.Fingerprint, imported.Fingerprint);
        Assert.True(MathBlockFormulaInterchange.TryImport(xml, out var tried, out var diagnostic));
        Assert.Null(diagnostic);
        Assert.Equal(program.Fingerprint, tried.Fingerprint);
    }
}
