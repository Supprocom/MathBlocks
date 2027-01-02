namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies automatic oldest-profile selection and multi-profile import through MathBlockFormulaInterchange.</summary>
public sealed class MathBlockOpenMathProfileTests
{
    /// <summary>Verifies Profile 1 operations export with Profile 1 and round-trip cleanly.</summary>
    [Fact]
    public void Profile1OperationsSelectProfile1()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Scalar());
        var y = builder.Input("y", MathBlockType.Scalar());
        var program = builder.Output("sum", builder.Apply("scalar.add", inputs: [x, y])).Build();

        var fullOpenMath = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
        Assert.Contains("mathblocks_profile1.cdg", fullOpenMath, StringComparison.Ordinal);
        Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(fullOpenMath).Fingerprint);

        var formulaOpenMath = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath, "sum");
        Assert.Contains("mathblocks_formula_profile1.cdg", formulaOpenMath, StringComparison.Ordinal);
        Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(formulaOpenMath).Fingerprint);

        var formulaMathMl = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.ContentMathMl, "sum");
        Assert.Contains("mathblocks_formula_profile1.cdg", formulaMathMl, StringComparison.Ordinal);
        Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(formulaMathMl).Fingerprint);
    }

    /// <summary>Verifies every operation in the standard catalog exports and imports cleanly across formats.</summary>
    [Fact]
    public void StandardCatalogOperationsSelectAnAcceptedProfileAndRoundTrip()
    {
        var sawProfile1 = false;
        var sawProfile2 = false;
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            var regression = operation.RegressionCases[0];
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var inputs = new int[regression.Inputs.Count];
            for (var index = 0; index < inputs.Length; index++)
                inputs[index] = builder.Constant(regression.Inputs[index]);
            var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, inputs)).Build();

            var xml = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
            if (xml.Contains("mathblocks_profile1.cdg", StringComparison.Ordinal))
                sawProfile1 = true;
            else if (xml.Contains("mathblocks_profile2.cdg", StringComparison.Ordinal))
                sawProfile2 = true;
            else
                Assert.Fail($"Unexpected profile in export for '{operation.Identity}'.");

            Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(xml).Fingerprint);
        }

        Assert.True(sawProfile1);
        Assert.True(sawProfile2);
    }
}
