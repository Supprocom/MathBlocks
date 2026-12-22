namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that pi, e, the Euler constant and the imaginary unit import as constants rounded once to a 32-bit float.</summary>
public sealed class MathBlockFormulaImportStandardConstantTests
{
    private const string MathMl = "http://www.w3.org/1998/Math/MathML";
    private const string OpenMath = "http://www.openmath.org/OpenMath";

    private static MathBlockValue Run(MathBlockFormulaFormat format, string source, params float[] values)
    {
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal) { ["x"] = MathBlockType.Scalar() };
        var imported = MathBlockFormulaInterchange.Import(source, format, bindings, "result");
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        if (values.Length > 0 && imported.Program.Inputs.ContainsKey("x"))
            inputs["x"] = MathBlockValue.Scalar(values[0]);
        return imported.Program.Evaluate(inputs)["result"];
    }

    private static MathBlockValue Element(string body, params float[] values) =>
        Run(MathBlockFormulaFormat.ContentMathMl, $"<math xmlns=\"{MathMl}\">{body}</math>", values);

    private static MathBlockValue Om(string body, params float[] values) =>
        Run(MathBlockFormulaFormat.OpenMath, $"<OMOBJ xmlns=\"{OpenMath}\" version=\"2.0\">{body}</OMOBJ>", values);

    /// <summary>Verifies that each constant is the exact value rounded once, alone and as the Strict and OpenMath symbol.</summary>
    [Theory]
    [InlineData("pi", "pi", 0x40490FDB)]
    [InlineData("exponentiale", "e", 0x402DF854)]
    [InlineData("eulergamma", "gamma", 0x3F13C468)]
    public void RealConstantsAreTheExactValueRoundedOnce(string element, string symbol, int bits)
    {
        ArgumentNullException.ThrowIfNull(element);
        Assert.Equal(bits, BitConverter.SingleToInt32Bits(Element($"<{element}/>").AsScalar()));
        Assert.Equal(bits, BitConverter.SingleToInt32Bits(Element($"<csymbol cd=\"nums1\">{symbol}</csymbol>").AsScalar()));
        Assert.Equal(bits, BitConverter.SingleToInt32Bits(Om($"<OMS cd=\"nums1\" name=\"{symbol}\"/>").AsScalar()));
        var product = Element($"<apply><times/><{element}/><ci>x</ci></apply>", 2f).AsScalar();
        Assert.Equal(BitConverter.SingleToInt32Bits(BitConverter.Int32BitsToSingle(bits) * 2f), BitConverter.SingleToInt32Bits(product));
        Assert.Equal(
            BitConverter.SingleToInt32Bits(BitConverter.Int32BitsToSingle(bits) * 2f),
            BitConverter.SingleToInt32Bits(Om($"<OMA><OMS cd=\"arith1\" name=\"times\"/><OMS cd=\"nums1\" name=\"{symbol}\"/><OMV name=\"x\"/></OMA>", 2f).AsScalar()));
    }

    /// <summary>Verifies the imaginary unit as a complex constant and its use by the complex operations.</summary>
    [Fact]
    public void ImaginaryUnitIsTheComplexNumberZeroPlusOneI()
    {
        foreach (var value in new[]
        {
            Element("<imaginaryi/>"),
            Element("<csymbol cd=\"nums1\">i</csymbol>"),
            Om("<OMS cd=\"nums1\" name=\"i\"/>")
        })
        {
            var complex = value.AsComplex();
            Assert.Equal(0f, complex.Real);
            Assert.Equal(1f, complex.Imaginary);
        }
        Assert.Equal(MathF.PI / 2f, Element("<apply><arg/><imaginaryi/></apply>").AsScalar(), 6);
    }

    /// <summary>Verifies that a constant element naming another meaning, or the wrong symbol, is refused.</summary>
    [Fact]
    public void ConstantWithAnotherDefinitionOrSymbolIsRefused()
    {
        Assert.Equal(
            0x40490FDB,
            BitConverter.SingleToInt32Bits(Element("<pi definitionURL=\"http://www.openmath.org/cd/nums1#pi\"/>").AsScalar()));
        var failure = Assert.Throws<FormatException>(() => Element("<pi definitionURL=\"http://www.openmath.org/cd/nums1#e\"/>"));
        Assert.Contains("nums1#e", failure.Message, StringComparison.Ordinal);
        Assert.Throws<FormatException>(() => Element("<csymbol cd=\"nums1\">infinity</csymbol>"));
        Assert.Throws<FormatException>(() => Element("<csymbol cd=\"nums2\">pi</csymbol>"));
        Assert.Throws<FormatException>(() => Element("<csymbol cd=\"nums1\" cdbase=\"http://example.org/cd\">pi</csymbol>"));
    }

    /// <summary>Verifies that every constant exports and imports again with the same program and bits in both formats.</summary>
    [Theory]
    [InlineData("<pi/>")]
    [InlineData("<exponentiale/>")]
    [InlineData("<eulergamma/>")]
    [InlineData("<imaginaryi/>")]
    [InlineData("<apply><times/><pi/><ci>x</ci></apply>")]
    public void ExportAndImportAgainKeepsProgramAndBits(string body)
    {
        ArgumentNullException.ThrowIfNull(body);
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal) { ["x"] = MathBlockType.Scalar() };
        var original = MathBlockFormulaInterchange.Import($"<math xmlns=\"{MathMl}\">{body}</math>", MathBlockFormulaFormat.ContentMathMl, bindings, "result");
        foreach (var format in new[] { MathBlockFormulaFormat.OpenMath, MathBlockFormulaFormat.ContentMathMl })
        {
            var exported = MathBlockFormulaInterchange.Export(original.Program, "result", format);
            var again = MathBlockFormulaInterchange.Import(exported, format);
            Assert.Equal(original.Program.Fingerprint, again.Program.Fingerprint);
        }
    }
}
