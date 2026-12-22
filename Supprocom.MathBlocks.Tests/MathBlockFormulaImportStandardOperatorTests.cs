namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that max, min, root, log, rem and factorial from other software import in all three forms.</summary>
public sealed class MathBlockFormulaImportStandardOperatorTests
{
    private const string MathMl = "http://www.w3.org/1998/Math/MathML";
    private const string OpenMath = "http://www.openmath.org/OpenMath";

    private static MathBlockValue Run(MathBlockFormulaFormat format, string source, MathBlockType type, params float[] values)
    {
        var names = new[] { "x", "y", "z" };
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal);
        for (var index = 0; index < 3; index++)
            bindings[names[index]] = type;
        var imported = MathBlockFormulaInterchange.Import(source, format, bindings, "result");
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        for (var index = 0; index < values.Length; index++)
            inputs[names[index]] = MathBlockValue.Scalar(values[index]);
        return imported.Program.Evaluate(inputs)["result"];
    }

    private static MathBlockValue Element(string body, params float[] values) =>
        Run(MathBlockFormulaFormat.ContentMathMl, $"<math xmlns=\"{MathMl}\">{body}</math>", MathBlockType.Scalar(), values);

    private static MathBlockValue Om(string body, params float[] values) =>
        Run(MathBlockFormulaFormat.OpenMath, $"<OMOBJ xmlns=\"{OpenMath}\" version=\"2.0\">{body}</OMOBJ>", MathBlockType.Scalar(), values);

    private static string Cs(string cd, string name) => $"<csymbol cd=\"{cd}\">{name}</csymbol>";

    private static string Oms(string cd, string name) => $"<OMS cd=\"{cd}\" name=\"{name}\"/>";

    private static void AssertBits(float expected, MathBlockValue actual)
    {
        Assert.True(actual.IsValid);
        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(actual.AsScalar()));
    }

    /// <summary>Verifies max and min of two and more arguments in the element form, as the set rewriting in the Strict form, and in OpenMath.</summary>
    [Theory]
    [InlineData("max", 7f, 3f, 5f, 7f)]
    [InlineData("max", -7f, -3f, -5f, -3f)]
    [InlineData("min", 7f, 3f, 5f, 3f)]
    [InlineData("min", -7f, -3f, -5f, -7f)]
    public void ExtremumOfThreeValuesImportsInAllThreeForms(string name, float x, float y, float z, float expected)
    {
        ArgumentNullException.ThrowIfNull(name);
        var arguments = "<ci>x</ci><ci>y</ci><ci>z</ci>";
        AssertBits(expected, Element($"<apply><{name}/>{arguments}</apply>", x, y, z));
        AssertBits(expected, Element($"<apply>{Cs("minmax1", name)}<apply>{Cs("set1", "set")}{arguments}</apply></apply>", x, y, z));
        AssertBits(expected, Om($"<OMA>{Oms("minmax1", name)}<OMA>{Oms("set1", "set")}<OMV name=\"x\"/><OMV name=\"y\"/><OMV name=\"z\"/></OMA></OMA>", x, y, z));
        AssertBits(string.Equals(name, "max", StringComparison.Ordinal) ? Math.Max(x, y) : Math.Min(x, y), Element($"<apply><{name}/><ci>x</ci><ci>y</ci></apply>", x, y, z));
    }

    /// <summary>Verifies that one scalar argument is the singleton and that other shapes are refused with a message.</summary>
    [Fact]
    public void ExtremumOfOneValueIsTheValueAndOtherShapesAreRefused()
    {
        AssertBits(4f, Element("<apply><max/><ci>x</ci></apply>", 4f));
        AssertBits(4f, Element($"<apply>{Cs("minmax1", "min")}<apply>{Cs("set1", "set")}<ci>x</ci></apply></apply>", 4f));
        var direct = Assert.Throws<FormatException>(() => Element($"<apply>{Cs("minmax1", "max")}<ci>x</ci><ci>y</ci></apply>", 1f, 2f));
        Assert.Contains("set1:set", direct.Message, StringComparison.Ordinal);
        var empty = Assert.Throws<FormatException>(() => Element("<apply><max/></apply>"));
        Assert.Contains("max", empty.Message, StringComparison.Ordinal);
        var vector = Assert.Throws<FormatException>(() => Run(
            MathBlockFormulaFormat.ContentMathMl,
            $"<math xmlns=\"{MathMl}\"><apply><max/><ci>x</ci></apply></math>",
            MathBlockType.Vector()));
        Assert.Contains("Vector", vector.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the square root without a degree, with degree 2, and in the Strict and OpenMath forms.</summary>
    [Fact]
    public void SquareRootImportsInAllThreeForms()
    {
        AssertBits(4f, Element("<apply><root/><ci>x</ci></apply>", 16f));
        AssertBits(4f, Element("<apply><root/><degree><cn>2</cn></degree><ci>x</ci></apply>", 16f));
        AssertBits(4f, Element($"<apply>{Cs("arith1", "root")}<ci>x</ci><cn type=\"integer\">2</cn></apply>", 16f));
        AssertBits(4f, Om($"<OMA>{Oms("arith1", "root")}<OMV name=\"x\"/><OMI>2</OMI></OMA>", 16f));
        AssertBits(MathF.Sqrt(2f), Element("<apply><root/><ci>x</ci></apply>", 2f));
        Assert.False(Element("<apply><root/><ci>x</ci></apply>", -4f).IsValid);
    }

    /// <summary>Verifies that degrees other than 2 are refused with a message, and that the cube root states the reason.</summary>
    [Theory]
    [InlineData("<apply><root/><degree><cn>3</cn></degree><ci>x</ci></apply>", "cube root")]
    [InlineData("<apply><root/><degree><cn>4</cn></degree><ci>x</ci></apply>", "degree 4")]
    [InlineData("<apply><root/><degree><ci>y</ci></degree><ci>x</ci></apply>", "number")]
    [InlineData("<apply><csymbol cd=\"arith1\">root</csymbol><ci>x</ci><cn type=\"integer\">3</cn></apply>", "cube root")]
    [InlineData("<apply><csymbol cd=\"arith1\">root</csymbol><ci>x</ci></apply>", "degree")]
    public void OtherDegreesAreRefused(string body, string expectedText)
    {
        var failure = Assert.Throws<FormatException>(() => Element(body, 8f, 3f));
        Assert.Contains(expectedText, failure.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the logarithm without a base (10), with the bases 10, 2 and e in all forms, and the refusal of other bases.</summary>
    [Fact]
    public void LogarithmWithBaseTenTwoAndEImports()
    {
        AssertClose(3f, Element("<apply><log/><ci>x</ci></apply>", 1000f));
        AssertClose(3f, Element("<apply><log/><logbase><cn>10</cn></logbase><ci>x</ci></apply>", 1000f));
        AssertClose(3f, Element("<apply><log/><logbase><cn>2</cn></logbase><ci>x</ci></apply>", 8f));
        AssertClose(1f, Element("<apply><log/><logbase><exponentiale/></logbase><ci>x</ci></apply>", MathF.E));
        AssertClose(3f, Element($"<apply>{Cs("transc1", "log")}<cn type=\"integer\">10</cn><ci>x</ci></apply>", 1000f));
        AssertClose(3f, Element($"<apply>{Cs("transc1", "log")}<cn type=\"integer\">2</cn><ci>x</ci></apply>", 8f));
        AssertClose(1f, Element($"<apply>{Cs("transc1", "log")}{Cs("nums1", "e")}<ci>x</ci></apply>", MathF.E));
        AssertClose(3f, Om($"<OMA>{Oms("transc1", "log")}<OMI>10</OMI><OMV name=\"x\"/></OMA>", 1000f));
        AssertClose(3f, Om($"<OMA>{Oms("transc1", "log")}<OMI>2</OMI><OMV name=\"x\"/></OMA>", 8f));
        AssertClose(1f, Om($"<OMA>{Oms("transc1", "log")}{Oms("nums1", "e")}<OMV name=\"x\"/></OMA>", MathF.E));
        Assert.False(Element("<apply><log/><ci>x</ci></apply>", -1f).IsValid);
        foreach (var body in new[]
        {
            "<apply><log/><logbase><cn>3</cn></logbase><ci>x</ci></apply>",
            "<apply><log/><logbase><cn>2.718281828</cn></logbase><ci>x</ci></apply>",
            "<apply><log/><logbase><ci>y</ci></logbase><ci>x</ci></apply>",
            "<apply><csymbol cd=\"transc1\">log</csymbol><cn type=\"integer\">5</cn><ci>x</ci></apply>"
        })
        {
            var failure = Assert.Throws<FormatException>(() => Element(body, 8f, 3f));
            Assert.Contains("base", failure.Message, StringComparison.Ordinal);
        }
    }

    private static void AssertClose(float expected, MathBlockValue actual)
    {
        Assert.True(actual.IsValid);
        Assert.InRange(actual.AsScalar(), expected * 0.999999f, expected * 1.000001f);
    }

    /// <summary>Verifies the remainder: the sign of the dividend, a zero divisor, and the three forms.</summary>
    [Theory]
    [InlineData(7f, 3f, 1f)]
    [InlineData(-7f, 3f, -1f)]
    [InlineData(7f, -3f, 1f)]
    [InlineData(-7f, -3f, -1f)]
    [InlineData(6f, 3f, 0f)]
    public void RemainderHasTheSignOfTheDividend(float x, float y, float expected)
    {
        var result = Element("<apply><rem/><ci>x</ci><ci>y</ci></apply>", x, y);
        Assert.True(result.IsValid);
        Assert.Equal(expected, result.AsScalar());
        Assert.Equal(expected, Element($"<apply>{Cs("integer1", "remainder")}<ci>x</ci><ci>y</ci></apply>", x, y).AsScalar());
        Assert.Equal(expected, Om($"<OMA>{Oms("integer1", "remainder")}<OMV name=\"x\"/><OMV name=\"y\"/></OMA>", x, y).AsScalar());
    }

    /// <summary>Verifies that a zero divisor gives an invalid result.</summary>
    [Fact]
    public void RemainderByZeroIsInvalid()
    {
        Assert.False(Element("<apply><rem/><ci>x</ci><ci>y</ci></apply>", 7f, 0f).IsValid);
    }

    /// <summary>Verifies the factorial in the three forms and the domain 0 to 34.</summary>
    [Theory]
    [InlineData(0f, 1f)]
    [InlineData(1f, 1f)]
    [InlineData(5f, 120f)]
    [InlineData(10f, 3628800f)]
    public void FactorialImportsInAllThreeForms(float x, float expected)
    {
        AssertBits(expected, Element("<apply><factorial/><ci>x</ci></apply>", x));
        AssertBits(expected, Element($"<apply>{Cs("integer1", "factorial")}<ci>x</ci></apply>", x));
        AssertBits(expected, Om($"<OMA>{Oms("integer1", "factorial")}<OMV name=\"x\"/></OMA>", x));
    }

    /// <summary>Verifies that the result is finite up to 34 and invalid outside 0 to 34 and for a value that is not an integer.</summary>
    [Theory]
    [InlineData(34f, true)]
    [InlineData(35f, false)]
    [InlineData(-1f, false)]
    [InlineData(2.5f, false)]
    public void FactorialDomainIsZeroToThirtyFour(float x, bool valid)
    {
        var result = Element("<apply><factorial/><ci>x</ci></apply>", x);
        Assert.Equal(valid, result.IsValid);
        if (valid)
            Assert.True(float.IsFinite(result.AsScalar()));
    }

    /// <summary>Verifies that every new operator exports and imports again with the same program and the same bits, in both formats.</summary>
    [Theory]
    [InlineData("<apply><max/><ci>x</ci><ci>y</ci><ci>z</ci></apply>")]
    [InlineData("<apply><min/><ci>x</ci><ci>y</ci></apply>")]
    [InlineData("<apply><root/><ci>x</ci></apply>")]
    [InlineData("<apply><log/><ci>x</ci></apply>")]
    [InlineData("<apply><log/><logbase><cn>2</cn></logbase><ci>x</ci></apply>")]
    [InlineData("<apply><log/><logbase><exponentiale/></logbase><ci>x</ci></apply>")]
    [InlineData("<apply><rem/><ci>x</ci><ci>y</ci></apply>")]
    [InlineData("<apply><factorial/><ci>x</ci></apply>")]
    public void ExportAndImportAgainKeepsProgramAndBits(string body)
    {
        ArgumentNullException.ThrowIfNull(body);
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockType.Scalar(),
            ["y"] = MathBlockType.Scalar(),
            ["z"] = MathBlockType.Scalar()
        };
        var original = MathBlockFormulaInterchange.Import($"<math xmlns=\"{MathMl}\">{body}</math>", MathBlockFormulaFormat.ContentMathMl, bindings, "result");
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Scalar(7f),
            ["y"] = MathBlockValue.Scalar(3f),
            ["z"] = MathBlockValue.Scalar(5f)
        };
        var expected = original.Program.Evaluate(inputs.Where(pair => original.Program.Inputs.ContainsKey(pair.Key)).ToDictionary(pair => pair.Key, pair => pair.Value, StringComparer.Ordinal))["result"];
        foreach (var format in new[] { MathBlockFormulaFormat.OpenMath, MathBlockFormulaFormat.ContentMathMl })
        {
            var exported = MathBlockFormulaInterchange.Export(original.Program, "result", format);
            var again = MathBlockFormulaInterchange.Import(exported, format);
            Assert.Equal(original.Program.Fingerprint, again.Program.Fingerprint);
            var actual = again.Program.Evaluate(inputs.Where(pair => again.Program.Inputs.ContainsKey(pair.Key)).ToDictionary(pair => pair.Key, pair => pair.Value, StringComparer.Ordinal))["result"];
            Assert.Equal(expected.IsValid, actual.IsValid);
            if (expected.IsValid)
                Assert.Equal(BitConverter.SingleToInt32Bits(expected.AsScalar()), BitConverter.SingleToInt32Bits(actual.AsScalar()));
        }
    }
}
