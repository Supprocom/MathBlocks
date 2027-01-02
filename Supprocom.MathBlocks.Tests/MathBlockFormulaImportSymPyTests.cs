namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The content MathML that SymPy 1.14.0 printed for fifteen expressions, imported unchanged. The expected values are calculated by hand
/// with x = 6 and y = 8, or for vectors x = (6, 8), y = (8, 6).
/// </summary>
public sealed class MathBlockFormulaImportSymPyTests
{
    /// <summary>Verifies each SymPy formula imports unchanged for scalar inputs.</summary>
    [Theory]
    [InlineData("<apply><plus/><ci>x</ci><ci>y</ci></apply>", 14f)]
    [InlineData("<apply><plus/><apply><times/><ci>x</ci><ci>y</ci></apply><ci>x</ci></apply>", 54f)]
    [InlineData("<apply><plus/><ci>x</ci><ci>y</ci><ci>z</ci></apply>", 16f)]
    [InlineData("<apply><times/><ci>x</ci><ci>y</ci><ci>z</ci></apply>", 96f)]
    [InlineData("<apply><root/><apply><plus/><apply><power/><ci>x</ci><cn>2</cn></apply><apply><power/><ci>y</ci><cn>2</cn></apply></apply></apply>", 10f)]
    [InlineData("<apply><divide/><ci>x</ci><ci>y</ci></apply>", 0.75f)]
    [InlineData("<apply><power/><ci>x</ci><cn>3</cn></apply>", 216f)]
    [InlineData("<apply><divide/><apply><sin/><ci>x</ci></apply><apply><exp/><ci>y</ci></apply></apply>", -9.3730e-5f)]
    [InlineData("<apply><ln/><ci>x</ci></apply>", 1.7917595f)]
    [InlineData("<apply><abs/><ci>x</ci></apply>", 6f)]
    [InlineData("<apply><min/><ci>x</ci><ci>y</ci></apply>", 6f)]
    [InlineData("<apply><max/><ci>x</ci><ci>y</ci><ci>z</ci></apply>", 8f)]
    [InlineData("<apply><times/><cn>0.10000000000000000002</cn><ci>x</ci></apply>", 0.6f)]
    [InlineData("<apply><divide/><ci>x</ci><cn>3</cn></apply>", 2f)]
    [InlineData("<apply><times/><pi/><ci>x</ci></apply>", 18.849556f)]
    public void ImportsUnchangedWithNumbers(string source, float expected) =>
        Close([expected], [Evaluate(source, MathBlockValue.Scalar(6f), MathBlockValue.Scalar(8f), MathBlockValue.Scalar(2f)).AsScalar()]);

    /// <summary>Verifies each SymPy formula imports unchanged for vector inputs.</summary>
    [Theory]
    [InlineData("<apply><plus/><ci>x</ci><ci>y</ci></apply>", 14f, 14f)]
    [InlineData("<apply><plus/><ci>x</ci><ci>y</ci><ci>z</ci></apply>", 16f, 15f)]
    [InlineData("<apply><plus/><apply><times/><ci>x</ci><ci>y</ci></apply><ci>x</ci></apply>", 54f, 56f)]
    [InlineData("<apply><times/><ci>x</ci><ci>y</ci><ci>z</ci></apply>", 96f, 48f)]
    [InlineData("<apply><divide/><ci>x</ci><ci>y</ci></apply>", 0.75f, 1.3333334f)]
    [InlineData("<apply><divide/><apply><sin/><ci>x</ci></apply><apply><exp/><ci>y</ci></apply></apply>", -9.3730e-5f, 0.00245237f)]
    [InlineData("<apply><root/><apply><plus/><apply><power/><ci>x</ci><cn>2</cn></apply><apply><power/><ci>y</ci><cn>2</cn></apply></apply></apply>", 10f, 10f)]
    [InlineData("<apply><power/><ci>x</ci><cn>3</cn></apply>", 216f, 512f)]
    [InlineData("<apply><ln/><ci>x</ci></apply>", 1.7917595f, 2.0794415f)]
    [InlineData("<apply><abs/><ci>x</ci></apply>", 6f, 8f)]
    [InlineData("<apply><min/><ci>x</ci><ci>y</ci></apply>", 6f, 6f)]
    [InlineData("<apply><max/><ci>x</ci><ci>y</ci><ci>z</ci></apply>", 8f, 8f)]
    [InlineData("<apply><times/><cn>0.10000000000000000002</cn><ci>x</ci></apply>", 0.6f, 0.8f)]
    [InlineData("<apply><divide/><ci>x</ci><cn>3</cn></apply>", 2f, 2.6666667f)]
    [InlineData("<apply><times/><pi/><ci>x</ci></apply>", 18.849556f, 25.132742f)]
    public void ImportsUnchangedWithVectors(string source, float first, float second) =>
        Close(
            [first, second],
            Evaluate(source, MathBlockValue.Vector([6f, 8f]), MathBlockValue.Vector([8f, 6f]), MathBlockValue.Vector([2f, 1f])).AsVector().ToArray());

    private static MathBlockValue Evaluate(string source, MathBlockValue x, MathBlockValue y, MathBlockValue z)
    {
        var values = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = x, ["y"] = y, ["z"] = z };
        var types = values.ToDictionary(item => item.Key, item => item.Value.Type with { Rows = 0 }, StringComparer.Ordinal);
        var imported = MathBlockFormulaInterchange.Import(source, new MathBlockFormulaInterchangeOptions { InputTypes = types, OutputName = "result" });
        var result = imported.Evaluate(values)["result"];
        Assert.True(result.IsValid, result.InvalidReason);
        return result;
    }

    private static void Close(float[] expected, float[] actual)
    {
        Assert.Equal(expected.Length, actual.Length);
        for (var index = 0; index < expected.Length; index++)
            Assert.InRange(actual[index], expected[index] - (Math.Abs(expected[index]) * 1e-4f), expected[index] + (Math.Abs(expected[index]) * 1e-4f));
    }
}
