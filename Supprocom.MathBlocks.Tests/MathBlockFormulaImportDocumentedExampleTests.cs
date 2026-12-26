namespace Supprocom.MathBlocks.Tests;

/// <summary>Runs a vector formula example using the mean of a scaled sum.</summary>
public sealed class MathBlockFormulaImportDocumentedExampleTests
{
    /// <summary>Verifies the mean of s times x plus y: 2 * (1, 2, 3) + (1, 1, 1) has the mean 5.</summary>
    [Fact]
    public void TheDocumentedVectorExampleRuns()
    {
        var types = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockType.Vector(),
            ["y"] = MathBlockType.Vector(),
            ["s"] = MathBlockType.Scalar()
        };
        var imported = MathBlockFormulaInterchange.Import(
            "<apply><mean/><apply><plus/><apply><times/><ci>s</ci><ci>x</ci></apply><ci>y</ci></apply></apply>",
            MathBlockFormulaFormat.ContentMathMl,
            types,
            "result");
        var values = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Vector([1f, 2f, 3f]),
            ["y"] = MathBlockValue.Vector([1f, 1f, 1f]),
            ["s"] = MathBlockValue.Scalar(2f)
        };
        Assert.Equal(5f, imported.Program.Evaluate(values)["result"].AsScalar());
    }
}
