using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using System.Xml.Linq;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for full-program OpenMath exchange via MathBlockFormulaInterchange.</summary>
public sealed class MathBlockOpenMathTests
{
    private const string ContentDictionaryBase = "https://raw.githubusercontent.com/Supprocom/MathBlocks/main/openmath/v1";
    private const string ContentDictionaryGroup = ContentDictionaryBase + "/mathblocks_profile1.cdg";

    /// <summary>Verifies export and import preserve program topology and operation order.</summary>
    [Fact]
    public void ExportAndImportPreserveProgramTopologyAndOperationOrder()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var width = builder.Input("width", MathBlockType.Scalar(MathBlockUnit.Basis0));
        var height = builder.Input("height", MathBlockType.Scalar(MathBlockUnit.Basis0));
        var offset = builder.Constant(MathBlockValue.Scalar(2f, MathBlockUnit.Basis0));
        var adjustedWidth = builder.Apply("scalar.add", inputs: [width, offset]);
        var area = builder.Apply("scalar.multiply", inputs: [adjustedWidth, height]);
        var program = builder
            .Output("adjusted width", adjustedWidth)
            .Output("area", area)
            .Build();

        var source = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
        var imported = MathBlockFormulaInterchange.Import(source);
        var output = imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["width"] = MathBlockValue.Scalar(6f, MathBlockUnit.Basis0),
            ["height"] = MathBlockValue.Scalar(4f, MathBlockUnit.Basis0)
        });

        Assert.Equal(program.Fingerprint, imported.Fingerprint);
        Assert.Equal(source, MathBlockFormulaInterchange.Export(imported, MathBlockFormulaFormat.OpenMath));
        Assert.Equal(
            ["scalar.add@1", "scalar.multiply@1"],
            imported.PlanNodes
                .Where(node => node.Kind == MathBlockProgramNodeKind.Operation)
                .Select(node => node.OperationIdentity),
            StringComparer.Ordinal);
        Assert.Equal(8f, output["adjusted width"].AsScalar());
        Assert.Equal(32f, output["area"].AsScalar());
    }

    /// <summary>Verifies export and import cover every standard operation.</summary>
    [Fact]
    public void ExportAndImportCoverEveryStandardOperation()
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

            var source = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
            var imported = MathBlockFormulaInterchange.Import(source);

            Assert.Equal(program.Fingerprint, imported.Fingerprint);
            Assert.Equal(source, MathBlockFormulaInterchange.Export(imported, MathBlockFormulaFormat.OpenMath));
            var opNode = Assert.Single(imported.PlanNodes.Where(node => node.Kind == MathBlockProgramNodeKind.Operation));
            Assert.Equal(operation.Identity, opNode.OperationIdentity);
        }
    }

    /// <summary>Verifies export and import preserve every value kind and binary 64 bits.</summary>
    [Fact]
    public void ExportAndImportPreserveEveryValueKindAndBinary64Bits()
    {
        var unit = new MathBlockUnit(
            new MathRational(1, 2),
            new MathRational(-2, 3),
            new MathRational(5),
            new MathRational(-7, 11));
        MathBlockValue[] values =
        [
            MathBlockValue.Scalar(-0f, unit),
            MathBlockValue.Boolean(true),
            MathBlockValue.Complex(new MathBlockComplexValue(-0f, float.Epsilon), unit),
            MathBlockValue.Vector([1.5f, -0f, float.MaxValue], unit),
            MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, -2f, 3f, -0f]), unit),
            MathBlockValue.ComplexVector(
                [new MathBlockComplexValue(1f, -2f), new MathBlockComplexValue(-0f, 4f)],
                unit),
            MathBlockValue.ComplexMatrix(
                new MathBlockComplexMatrix(
                    1,
                    2,
                    [new MathBlockComplexValue(1f, 2f), new MathBlockComplexValue(-3f, -0f)]),
                unit),
            MathBlockValue.PointSet(
                new MathBlockPointSet([new MathBlockPoint(-0f, 2f), new MathBlockPoint(3f, -4f)]),
                unit),
            MathBlockValue.Graph(
                new MathBlockGraph(
                    3,
                    [new MathBlockGraphEdge(0, 1, -0f), new MathBlockGraphEdge(2, 0, 3.5f)]),
                unit),
            MathBlockValue.RunSet(
                new MathBlockRunSet([new MathBlockRun(0, 2, -0f), new MathBlockRun(4, 3, 7.25f)]),
                unit),
            MathBlockValue.BooleanVector([true, false, true])
        ];
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        for (var index = 0; index < values.Length; index++)
        {
            var node = builder.Constant(values[index]);
            builder.Output(string.Concat("value-", index), node);
        }
        var program = builder.Build();

        var source = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
        var imported = MathBlockFormulaInterchange.Import(source);

        Assert.Contains("hex=\"8000000000000000\"", source, StringComparison.Ordinal);
        Assert.Equal(program.Fingerprint, imported.Fingerprint);
        Assert.Equal(source, MathBlockFormulaInterchange.Export(imported, MathBlockFormulaFormat.OpenMath));
        Assert.Equal(values.Length, imported.PlanNodes.Count);
    }

    /// <summary>Verifies export rejects operations outside the standard profile.</summary>
    [Fact]
    public void ExportRejectsOperationsOutsideTheStandardProfile()
    {
        var operation = new MathBlockOperation(
            "7custom.identity",
            7,
            1,
            types => types[0],
            inputs => inputs[0],
            [new MathBlockRegressionCase(
                "identity",
                [MathBlockValue.Scalar(1f)],
                MathBlockValue.Scalar(1f))],
            new MathBlockPerformanceCase([MathBlockValue.Scalar(1f)]));
        var registry = new MathBlockRegistry([operation]);
        var builder = new MathBlockProgramBuilder(registry);
        var input = builder.Input("input", MathBlockType.Scalar());
        var result = builder.Apply(operation.Identifier, operation.Version, input);
        var program = builder.Output("result", result).Build();
        var exception = Assert.Throws<InvalidOperationException>(
            () => MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath));
        Assert.Equal(
            "The program contains operation '7custom.identity@7', which is outside MathBlocks OpenMath Profile 2, the highest supported profile.",
            exception.Message);
    }

    /// <summary>Verifies export rejects a custom operation with a standard identity.</summary>
    [Fact]
    public void ExportRejectsACustomOperationWithAStandardIdentity()
    {
        var operation = new MathBlockOperation(
            "scalar.add",
            1,
            2,
            types => types[0],
            inputs => inputs[0],
            [new MathBlockRegressionCase(
                "left",
                [MathBlockValue.Scalar(1f), MathBlockValue.Scalar(2f)],
                MathBlockValue.Scalar(1f))],
            new MathBlockPerformanceCase([MathBlockValue.Scalar(1f), MathBlockValue.Scalar(2f)]));
        var registry = new MathBlockRegistry([operation]);
        var builder = new MathBlockProgramBuilder(registry);
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var result = builder.Apply(operation.Identifier, operation.Version, left, right);
        var program = builder.Output("result", result).Build();

        var exception = Assert.Throws<InvalidOperationException>(
            () => MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath));

        Assert.Equal(
            "The program contains operation 'scalar.add@1', which is outside MathBlocks OpenMath Profile 2, the highest supported profile.",
            exception.Message);
    }

    /// <summary>Verifies import rejects nonprofile symbols and forward references.</summary>
    [Fact]
    public void ImportRejectsNonprofileSymbolsAndForwardReferences()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var sum = builder.Apply("scalar.add", inputs: [left, right]);
        var source = MathBlockFormulaInterchange.Export(builder.Output("sum", sum).Build(), MathBlockFormulaFormat.OpenMath);
        var foreignSymbol = source.Replace(
            "cd=\"mathblocks_operations1\" name=\"op.scalar.add.v1\"",
            "cd=\"arith1\" name=\"plus\"",
            StringComparison.Ordinal);
        var forwardReference = ReplaceFirst(
            source,
            "href=\"#n0\"",
            "href=\"#n2\"");

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(foreignSymbol));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(forwardReference));
    }

    /// <summary>Verifies import rejects dtds comments processing instructions and noncanonical floats.</summary>
    [Fact]
    public void ImportRejectsDTDsCommentsProcessingInstructionsAndNoncanonicalFloats()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var value = builder.Constant(MathBlockValue.Scalar(1.5f));
        var source = MathBlockFormulaInterchange.Export(builder.Output("value", value).Build(), MathBlockFormulaFormat.OpenMath);
        var dtd = string.Concat(
            "<!DOCTYPE OMOBJ [<!ENTITY external SYSTEM \"file:///not-read\">]>",
            source);
        var comment = ReplaceFirst(source, ">", "><!--comment-->");
        var processingInstruction = string.Concat("<?mathblocks test?>", source);
        var lowerCaseFloat = source.Replace("3FF8000000000000", "3ff8000000000000", StringComparison.Ordinal);
        var wrongGroup = source.Replace(
            ContentDictionaryGroup,
            string.Concat(ContentDictionaryBase, "/other.cdg"),
            StringComparison.Ordinal);

        var dtdException = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(dtd));
        Assert.Contains("unsupported content", dtdException.Message, StringComparison.Ordinal);
        Assert.Null(dtdException.InnerException);
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(comment));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(processingInstruction));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(lowerCaseFloat));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(wrongGroup));
    }

    /// <summary>Verifies import rejects a float that is not finite as a single.</summary>
    [Theory]
    [InlineData("7FF0000000000000")]
    [InlineData("FFF0000000000000")]
    [InlineData("7FF8000000000000")]
    [InlineData("47F0000000000000")]
    public void ImportRejectsAFloatThatIsNotFiniteAsASingle(string hexadecimal)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var value = builder.Constant(MathBlockValue.Scalar(1.5f));
        var source = MathBlockFormulaInterchange.Export(builder.Output("value", value).Build(), MathBlockFormulaFormat.OpenMath);
        var replaced = source.Replace("3FF8000000000000", hexadecimal, StringComparison.Ordinal);

        Assert.NotEqual(source, replaced, StringComparer.Ordinal);
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(replaced));
    }

    /// <summary>Verifies export is stable across repeated calls.</summary>
    [Fact]
    public void ExportIsStableAcrossRepeatedCalls()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var sum = builder.Apply("scalar.add", inputs: [left, right]);
        var square = builder.Apply("scalar.multiply", inputs: [sum, sum]);
        var program = builder.Output("sum", sum).Output("square", square).Build();
        var expected = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);

        Assert.Equal(
            "4EFA70505E04938DF3976754D1F00115362F39CCD1ED7FCB1D24E79DB1BE7E85",
            Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(expected))));
        for (var index = 0; index < 1_000; index++)
            Assert.Equal(expected, MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath));
    }

    /// <summary>Verifies export uses the canonical xml 11 lexical form.</summary>
    [Fact]
    public void ExportUsesTheCanonicalXML11LexicalForm()
    {
        var source = MathBlockFormulaInterchange.Export(CreateSampleProgram(), MathBlockFormulaFormat.OpenMath);
        var expectedRoot = string.Concat(
            "<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\" cdbase=\"",
            ContentDictionaryBase,
            "\" cdgroup=\"",
            ContentDictionaryGroup,
            "\" version=\"2.0\">");

        Assert.StartsWith(expectedRoot, source, StringComparison.Ordinal);
        Assert.DoesNotContain("/>", source, StringComparison.Ordinal);
        Assert.DoesNotContain('\r', source);
        Assert.EndsWith("</OMOBJ>", source, StringComparison.Ordinal);
    }

    /// <summary>Verifies import normalizes valid noncanonical xml.</summary>
    [Fact]
    public void ImportNormalizesValidNoncanonicalXML()
    {
        var canonical = MathBlockFormulaInterchange.Export(CreateSampleProgram(), MathBlockFormulaFormat.OpenMath);
        var canonicalRoot = string.Concat(
            "<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\" cdbase=\"",
            ContentDictionaryBase,
            "\" cdgroup=\"",
            ContentDictionaryGroup,
            "\" version=\"2.0\">");
        var noncanonicalRoot = string.Concat(
            "<OMOBJ version=\"2.0\" cdgroup=\"",
            ContentDictionaryGroup,
            "\" cdbase=\"",
            ContentDictionaryBase,
            "\" xmlns=\"http://www.openmath.org/OpenMath\">\n");
        var noncanonical = canonical
            .Replace(canonicalRoot, noncanonicalRoot, StringComparison.Ordinal)
            .Replace(
                "<OMS cd=\"mathblocks_program1\" name=\"program\"></OMS>",
                "<OMS name=\"program\" cd=\"mathblocks_program1\"/>",
                StringComparison.Ordinal);

        var imported = MathBlockFormulaInterchange.Import(noncanonical);

        Assert.NotEqual(canonical, noncanonical, StringComparer.Ordinal);
        Assert.Equal(canonical, MathBlockFormulaInterchange.Export(imported, MathBlockFormulaFormat.OpenMath));
    }

    /// <summary>Verifies import normalizes a fully namespace prefixed document.</summary>
    [Fact]
    public void ImportNormalizesAFullyNamespacePrefixedDocument()
    {
        var canonical = MathBlockFormulaInterchange.Export(CreateSampleProgram(), MathBlockFormulaFormat.OpenMath);
        var document = XDocument.Parse(canonical, LoadOptions.PreserveWhitespace);
        var root = Assert.IsType<XElement>(document.Root);
        root.Attribute("xmlns")?.Remove();
        root.Add(new XAttribute(XNamespace.Xmlns + "om", "http://www.openmath.org/OpenMath"));
        var prefixed = document.ToString(SaveOptions.DisableFormatting);
        var namespacedAttribute = ReplaceFirst(prefixed, " cd=", " om:cd=");
        var wrongElementNamespace = prefixed.Replace(
            "xmlns:om=\"http://www.openmath.org/OpenMath\"",
            "xmlns:om=\"urn:invalid\"",
            StringComparison.Ordinal);

        var imported = MathBlockFormulaInterchange.Import(prefixed);

        Assert.StartsWith("<om:OMOBJ", prefixed, StringComparison.Ordinal);
        Assert.DoesNotContain("<OM", prefixed, StringComparison.Ordinal);
        Assert.DoesNotContain("</OM", prefixed, StringComparison.Ordinal);
        Assert.Equal(canonical, MathBlockFormulaInterchange.Export(imported, MathBlockFormulaFormat.OpenMath));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(namespacedAttribute));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(wrongElementNamespace));
    }

    /// <summary>Verifies import rejects non xml whitespace in markup positions.</summary>
    [Fact]
    public void ImportRejectsNonXMLWhitespaceInMarkupPositions()
    {
        var canonical = MathBlockFormulaInterchange.Export(CreateSampleProgram(), MathBlockFormulaFormat.OpenMath);
        var betweenElements = ReplaceFirst(canonical, ">", ">\u00A0");
        var insideEmptyToken = ReplaceFirst(canonical, "></OMS>", ">\u00A0</OMS>");

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(betweenElements));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(insideEmptyToken));
    }

    /// <summary>Verifies import rejects a document above the configured character limit.</summary>
    [Fact]
    public void ImportRejectsADocumentAboveTheCharacterLimit()
    {
        var source = MathBlockFormulaInterchange.Export(CreateSampleProgram(), MathBlockFormulaFormat.OpenMath);
        var options = new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = source.Length - 1 };

        var exception = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(source, options));

        Assert.Equal("The formula source exceeds the character limit.", exception.Message);
    }

    /// <summary>Verifies export is independent of the current culture.</summary>
    [Fact]
    public void ExportIsIndependentOfTheCurrentCulture()
    {
        var program = CreateSampleProgram();
        var expected = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
        var originalCulture = CultureInfo.CurrentCulture;
        var originalUiCulture = CultureInfo.CurrentUICulture;
        try
        {
            foreach (var cultureName in new[] { "ar-SA", "fr-FR", "tr-TR" })
            {
                var culture = CultureInfo.GetCultureInfo(cultureName);
                CultureInfo.CurrentCulture = culture;
                CultureInfo.CurrentUICulture = culture;
                Assert.Equal(expected, MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath));
            }
        }
        finally
        {
            CultureInfo.CurrentCulture = originalCulture;
            CultureInfo.CurrentUICulture = originalUiCulture;
        }
    }

    private static MathBlockProgram CreateSampleProgram()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var sum = builder.Apply("scalar.add", inputs: [left, right]);
        var square = builder.Apply("scalar.multiply", inputs: [sum, sum]);
        return builder.Output("sum", sum).Output("square", square).Build();
    }

    private static string ReplaceFirst(string source, string oldValue, string newValue)
    {
        var index = source.IndexOf(oldValue, StringComparison.Ordinal);
        Assert.True(index >= 0);
        return string.Concat(source.AsSpan(0, index), newValue, source.AsSpan(index + oldValue.Length));
    }
}
