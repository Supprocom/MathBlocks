namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that a bare application with the operation's own name is a complete formula in both formats.</summary>
public sealed class MathBlockFormulaImportNamedOperationTests
{
    private static readonly Dictionary<string, MathBlockType> Series = new(StringComparer.Ordinal)
    {
        ["prediction"] = MathBlockType.Vector(),
        ["target"] = MathBlockType.Vector()
    };

    private static float Run(MathBlockFormulaFormat format, string source)
    {
        var imported = MathBlockFormulaInterchange.Import(source, format, Series, "correlation");
        var result = imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["prediction"] = MathBlockValue.Vector([1f, 2f, 3f, 4f]),
            ["target"] = MathBlockValue.Vector([2f, 4f, 5f, 9f])
        })["correlation"];
        Assert.True(result.IsValid);
        return result.AsScalar();
    }

    // By hand: sums of the centred products 11, of the centred squares 5 and 26.
    private static readonly float Expected = 11f / MathF.Sqrt(5f * 26f);

    /// <summary>Verifies the shortest form, the forms with a version and the exported name, in MathML and OpenMath.</summary>
    [Theory]
    [InlineData("statistics.pearson-correlation", "")]
    [InlineData("statistics.pearson-correlation@1", "")]
    [InlineData("op.statistics.pearson-correlation.v1", "")]
    [InlineData("op.statistics.pearson-correlation.v1", "cd=\"mathblocks_formula_operations1\"")]
    public void PearsonCorrelationImportsFromABareApplication(string name, string dictionary)
    {
        var mathMl = $"<apply><csymbol {dictionary}>{name}</csymbol><ci>prediction</ci><ci>target</ci></apply>";
        var openMath = $"<OMA><OMS {dictionary} name=\"{name}\"/><OMV name=\"prediction\"/><OMV name=\"target\"/></OMA>";
        Assert.InRange(Run(MathBlockFormulaFormat.ContentMathMl, mathMl), Expected - 1e-6f, Expected + 1e-6f);
        Assert.InRange(Run(MathBlockFormulaFormat.OpenMath, openMath), Expected - 1e-6f, Expected + 1e-6f);
    }

    /// <summary>Verifies that a piece can name an operation, and that the operation is calculated whichever piece is chosen.</summary>
    [Fact]
    public void AnOperationByNameIsImportedInsideAPiecewise()
    {
        static string Piecewise(string value) =>
            $"<piecewise><piece>{value}<apply><gt/><ci>s</ci><cn>0</cn></apply></piece><otherwise><cn>7</cn></otherwise></piecewise>";
        var types = new Dictionary<string, MathBlockType>(Series, StringComparer.Ordinal) { ["s"] = MathBlockType.Scalar() };
        MathBlockValue Evaluate(string value, float s) =>
            MathBlockFormulaInterchange.Import(Piecewise(value), MathBlockFormulaFormat.ContentMathMl, types, "result").Program
                .Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
                {
                    ["prediction"] = MathBlockValue.Vector([1f, 2f, 3f, 4f]),
                    ["target"] = MathBlockValue.Vector([2f, 4f, 5f, 9f]),
                    ["s"] = MathBlockValue.Scalar(s)
                })["result"];

        const string correlation = "<apply><csymbol>statistics.pearson-correlation</csymbol><ci>prediction</ci><ci>target</ci></apply>";
        Assert.InRange(Evaluate(correlation, 1f).AsScalar(), Expected - 1e-6f, Expected + 1e-6f);
        Assert.Equal(7f, Evaluate(correlation, -1f).AsScalar());

        // The logarithm by name of a negative number is invalid, and every piece is calculated.
        const string logarithm = "<apply><csymbol>scalar.natural-logarithm</csymbol><ci>s</ci></apply>";
        Assert.True(Evaluate(logarithm, 1f).IsValid);
        Assert.False(Evaluate(logarithm, -1f).IsValid);
    }
}
