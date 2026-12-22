namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that the integer zero has no sign, while negative zero written as a float keeps its bits.</summary>
public sealed class MathBlockFormulaImportIntegerZeroTests
{
    private const string MathMlNamespace = "http://www.w3.org/1998/Math/MathML";
    private const string OpenMathNamespace = "http://www.openmath.org/OpenMath";

    private static int Bits(MathBlockFormulaFormat format, string source)
    {
        var imported = MathBlockFormulaInterchange.Import(
            source,
            format,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result");
        var value = imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar();
        return BitConverter.SingleToInt32Bits(value);
    }

    private static int MathMlBits(string cn) =>
        Bits(MathBlockFormulaFormat.ContentMathMl, $"<math xmlns=\"{MathMlNamespace}\">{cn}</math>");

    private static int OpenMathBits(string element) =>
        Bits(MathBlockFormulaFormat.OpenMath, $"<OMOBJ xmlns=\"{OpenMathNamespace}\" version=\"2.0\">{element}</OMOBJ>");

    /// <summary>Verifies that an integer written with a minus sign and no value is the integer 0.</summary>
    [Theory]
    [InlineData("<cn type=\"integer\">-0</cn>")]
    [InlineData("<cn type=\"integer\">-000</cn>")]
    [InlineData("<cn type=\"integer\">+0</cn>")]
    [InlineData("<cn type=\"integer\">0</cn>")]
    [InlineData("<cn type=\"integer\" base=\"10\">-0</cn>")]
    [InlineData("<cn type=\"integer\" base=\"16\">-0</cn>")]
    public void IntegerZeroIsPositiveInContentMathMl(string cn)
    {
        Assert.Equal(0, MathMlBits(cn));
    }

    /// <summary>Verifies the same for OpenMath integers.</summary>
    [Theory]
    [InlineData("<OMI>-0</OMI>")]
    [InlineData("<OMI>-000</OMI>")]
    [InlineData("<OMI>0</OMI>")]
    public void IntegerZeroIsPositiveInOpenMath(string element)
    {
        Assert.Equal(0, OpenMathBits(element));
    }

    /// <summary>Verifies that negative zero written as a float, a hexdouble or an OpenMath float keeps its sign.</summary>
    [Fact]
    public void NegativeZeroWrittenAsAFloatKeepsItsBits()
    {
        Assert.Equal(unchecked((int)0x80000000), MathMlBits("<cn type=\"real\">-0</cn>"));
        Assert.Equal(unchecked((int)0x80000000), MathMlBits("<cn>-0.0</cn>"));
        Assert.Equal(unchecked((int)0x80000000), MathMlBits("<cn type=\"double\">-0</cn>"));
        Assert.Equal(unchecked((int)0x80000000), MathMlBits("<cn type=\"hexdouble\">8000000000000000</cn>"));
        Assert.Equal(unchecked((int)0x80000000), OpenMathBits("<OMF hex=\"8000000000000000\"/>"));
        Assert.Equal(unchecked((int)0x80000000), OpenMathBits("<OMF dec=\"-0\"/>"));
    }

    /// <summary>Verifies where the sign shows: the sine of the integer zero is +0, the sine of the float -0 is -0 (visible in the bits only).</summary>
    [Fact]
    public void SineShowsTheSignInTheBitsOnly()
    {
        Assert.Equal(0, MathMlBits("<apply><sin/><cn type=\"integer\">-0</cn></apply>"));
        Assert.Equal(unchecked((int)0x80000000), MathMlBits("<apply><sin/><cn type=\"real\">-0</cn></apply>"));
    }

    /// <summary>Verifies that the library's own export of negative zero round trips in both formats with the same program and the same bits.</summary>
    [Fact]
    public void ExportedNegativeZeroRoundTripsInBothFormats()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var constant = builder.Constant(MathBlockValue.Scalar(-0f));
        var program = builder.Output("result", constant).Build();
        foreach (var format in new[] { MathBlockFormulaFormat.OpenMath, MathBlockFormulaFormat.ContentMathMl })
        {
            var source = MathBlockFormulaInterchange.Export(program, "result", format);
            var imported = MathBlockFormulaInterchange.Import(source, format);
            var value = imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar();
            Assert.Equal(unchecked((int)0x80000000), BitConverter.SingleToInt32Bits(value));
            Assert.Equal(program.Fingerprint, imported.Program.Fingerprint);
        }
    }
}
