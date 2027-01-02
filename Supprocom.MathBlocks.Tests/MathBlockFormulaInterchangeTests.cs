using System.Buffers;
using System.Text;
using System.Xml.Linq;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for Math Block Formula Interchange Tests.</summary>
public sealed class MathBlockFormulaInterchangeTests
{
    private static readonly MathBlockFormulaFormat[] Formats =
    [
        MathBlockFormulaFormat.OpenMath,
        MathBlockFormulaFormat.ContentMathMl
    ];

    /// <summary>Verifies profile maps every operation without an unsupported class.</summary>
    [Fact]
    public void ProfileMapsEveryOperationWithoutAnUnsupportedClass()
    {
        var profile = MathBlockFormulaInterchange.Profile;

        Assert.Equal("2.0", profile.OpenMathVersion);
        Assert.Equal("3.0", profile.ContentMathMlVersion);
        Assert.Equal("1", profile.ProfileVersion);
        Assert.Equal(335, profile.Operations.Count);
        Assert.Equal(9, profile.Artifacts.Count);
        Assert.Equal(64, profile.Fingerprint.Length);
        Assert.Equal(
            38,
            profile.Operations.Count(mapping =>
                mapping.Kind == MathBlockFormulaMappingKind.OfficialContentDictionary));
        Assert.Equal(
            297,
            profile.Operations.Count(mapping =>
                mapping.Kind == MathBlockFormulaMappingKind.MathBlocksExtension));
        Assert.Equal(
            335,
            profile.Operations.Count(mapping =>
                mapping.Classification ==
                MathBlockFormulaMappingClassification.DirectMapping));
        Assert.DoesNotContain(
            profile.Operations,
            mapping => mapping.Classification is
                MathBlockFormulaMappingClassification.CanonicalPatternMapping or
                MathBlockFormulaMappingClassification.Unsupported);
        Assert.Equal(
            MathBlockOpenMath.Profile.Operations.Select(definition => definition.Identity),
            profile.Operations.Select(mapping => mapping.Identity), StringComparer.Ordinal);
        Assert.Equal(
            335,
            profile.Operations.Select(mapping => mapping.Symbol).Distinct().Count());

        foreach (var mapping in profile.Operations)
        {
            Assert.True(
                MathBlockFormulaInterchange.TryGetOperationMapping(
                    mapping.Operation,
                    out var resolvedMapping));
            Assert.Same(mapping, resolvedMapping);
            Assert.True(
                MathBlockFormulaInterchange.TryGetOperation(
                    mapping.Symbol,
                    out var resolvedOperation));
            Assert.Same(mapping.Operation, resolvedOperation);
        }

        foreach (var artifact in profile.Artifacts)
        {
            Assert.Equal(64, artifact.Sha256.Length);
            using var stream = artifact.OpenRead();
            Assert.Equal(artifact.Length, stream.Length);
            Assert.False(stream.CanWrite);
        }

        var manifest = profile.Artifacts.Single(artifact => string.Equals(artifact.Name, "mathblocks_formula_mappings1.xml", StringComparison.Ordinal));
        using (var stream = manifest.OpenRead())
        {
            var document = XDocument.Load(stream);
            var root = Assert.IsType<XElement>(document.Root);
            var entries = root.Elements().ToArray();
            Assert.Equal("337", root.Attribute("count")?.Value);
            Assert.Equal("2.0", root.Attribute("openmath")?.Value);
            Assert.Equal("3.0", root.Attribute("content-mathml")?.Value);
            Assert.Equal(
                "ACE8E3B8527B432BA4E6C8EB7BECE3C1CC2FF2E0F6C36873AF89D630627B73A6",
                root.Attribute("fingerprint")?.Value);
            Assert.Equal(337, entries.Length);
            Assert.Equal(
                profile.Operations.Select(mapping => mapping.Identity),
                entries
                    .Select(entry => entry.Attribute("identity")?.Value)
                    .Where(identity => identity is not ("statistics.pseudomedian@1" or "transport.minimum-assignment@1")),
                StringComparer.Ordinal);
            Assert.Contains(
                entries,
                entry => string.Equals(entry.Attribute("identity")?.Value, "statistics.pseudomedian@1", StringComparison.Ordinal));
            Assert.DoesNotContain(entries, entry => string.Equals(entry.Attribute("classification")?.Value, "unsupported", StringComparison.Ordinal));
            Assert.All(entries, entry => Assert.Equal(
                "direct-mapping",
                entry.Attribute("classification")?.Value));
        }

        var operationDictionary = profile.Artifacts.Single(artifact => string.Equals(artifact.Name, "mathblocks_formula_operations1.ocd", StringComparison.Ordinal));
        using (var stream = operationDictionary.OpenRead())
        {
            XNamespace contentDictionaryNamespace = "http://www.openmath.org/OpenMathCD";
            var document = XDocument.Load(stream);
            var names = document
                .Descendants(contentDictionaryNamespace + "CDDefinition")
                .Select(definition => definition.Element(contentDictionaryNamespace + "Name")?.Value)
                .ToArray();
            Assert.Equal(337, names.Length);
            Assert.Equal(
                profile.Operations
                    .Select(mapping => $"op.{mapping.Operation.Identifier}.v{mapping.Operation.Version}")
                    .Append("op.statistics.pseudomedian.v1")
                    .Append("op.transport.minimum-assignment.v1")
                    .Order(StringComparer.Ordinal),
                names, StringComparer.Ordinal);
        }

        var dictionaryGroup = profile.Artifacts.Single(artifact => string.Equals(artifact.Name, "mathblocks_formula_profile1.cdg", StringComparison.Ordinal));
        using (var stream = dictionaryGroup.OpenRead())
        {
            XNamespace groupNamespace = "http://www.openmath.org/OpenMathCDG";
            var document = XDocument.Load(stream);
            Assert.Equal(
                [
                    "mathblocks_formula1",
                    "mathblocks_formula_operations1",
                    "mathblocks_formula_values1",
                    "arith1",
                    "complex1",
                    "logic1",
                    "relation1",
                    "rounding1",
                    "transc1"
                ],
                document
                    .Descendants(groupNamespace + "CDGroupMember")
                    .Select(member => member.Element(groupNamespace + "CDName")?.Value), StringComparer.Ordinal);
        }
    }

    /// <summary>Verifies every operation round trips through every supported format.</summary>
    [Fact]
    public void EveryOperationRoundTripsThroughEverySupportedFormat()
    {
        Assert.Equal(MathBlockFormulaInterchange.Profile2.Operations.Count, MathBlockCatalog.Standard.Operations.Count);
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            var regression = operation.RegressionCases[0];
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var inputs = new int[regression.Inputs.Count];
            for (var index = 0; index < inputs.Length; index++)
                inputs[index] = builder.Constant(regression.Inputs[index]);
            var result = builder.Apply(operation.Identifier, operation.Version, inputs);
            var program = builder.Output("result", result).Build();

            foreach (var format in Formats)
            {
                var source = MathBlockFormulaInterchange.Export(program, "result", format);
                var imported = MathBlockFormulaInterchange.Import(source, format);
                var visibleImported = MathBlockFormulaInterchange.Import(
                    source,
                    format,
                    new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
                    "result");

                Assert.Equal(program.Fingerprint, imported.Program.Fingerprint);
                Assert.Equal(program.Fingerprint, visibleImported.Program.Fingerprint);
                Assert.Equal("result", imported.OutputName);
                Assert.Equal(format, imported.Format);
                Assert.Same(operation, Assert.Single(imported.Operations));
                Assert.Equal(
                    source,
                    MathBlockFormulaInterchange.Export(
                        imported.Program,
                        imported.OutputName,
                        format));
            }
        }
    }

    /// <summary>Verifies visible expression import rejects a float that is not finite as a single.</summary>
    [Theory]
    [InlineData("7FF0000000000000")]
    [InlineData("FFF0000000000000")]
    [InlineData("7FF8000000000000")]
    [InlineData("47F0000000000000")]
    public void VisibleExpressionImportRejectsAFloatThatIsNotFiniteAsASingle(string hexadecimal)
    {
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal);
        string Formula(string bits) => $"<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\"><OMF hex=\"{bits}\"/></OMOBJ>";

        MathBlockFormulaInterchange.Import(Formula("3FF0000000000000"), MathBlockFormulaFormat.OpenMath, bindings, "result");
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            Formula(hexadecimal),
            MathBlockFormulaFormat.OpenMath,
            bindings,
            "result"));
    }

    /// <summary>Verifies visible expression import accepts standard external formulas.</summary>
    [Fact]
    public void VisibleExpressionImportAcceptsStandardExternalFormulas()
    {
        const string mathMl =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/><ci>x</ci><cn type=\"real\">2</cn></apply></math>";
        const string openMath =
            "<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\"><OMA><OMS cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\" name=\"plus\"/><OMV name=\"x\"/><OMF dec=\"2.0\"/></OMA></OMOBJ>";
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockType.Scalar()
        };

        var fromMathMl = MathBlockFormulaInterchange.Import(
            mathMl,
            MathBlockFormulaFormat.ContentMathMl,
            bindings,
            "result");
        var fromOpenMath = MathBlockFormulaInterchange.Import(
            openMath,
            MathBlockFormulaFormat.OpenMath,
            bindings,
            "result");

        foreach (var imported in new[] { fromMathMl, fromOpenMath })
        {
            var result = imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["x"] = MathBlockValue.Scalar(3f)
            });
            Assert.Equal(5f, result["result"].AsScalar());
            Assert.Equal("scalar.add@1", Assert.Single(imported.Operations).Identity);
        }
    }

    /// <summary>Verifies visible expression import folds standard associative applications.</summary>
    [Fact]
    public void VisibleExpressionImportFoldsStandardAssociativeApplications()
    {
        const string mathMl =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/><ci>x</ci><cn type=\"integer\">2</cn><cn type=\"double\">4.0</cn></apply></math>";
        var imported = MathBlockFormulaInterchange.Import(
            mathMl,
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
            {
                ["x"] = MathBlockType.Scalar()
            },
            "result");

        Assert.Equal(
            ["scalar.add@1", "scalar.add@1"],
            imported.Operations.Select(operation => operation.Identity), StringComparer.Ordinal);
        var result = imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Scalar(3f)
        });
        Assert.Equal(9f, result["result"].AsScalar());
    }

    /// <summary>Verifies visible expression import accepts extensions sharing and encoded names.</summary>
    [Fact]
    public void VisibleExpressionImportAcceptsExtensionsSharingAndEncodedNames()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var value = builder.Input("input value", MathBlockType.Scalar());
        var stable = builder.Apply("scalar.softplus", inputs: [value]);
        var sum = builder.Apply("scalar.add", inputs: [stable, stable]);
        var program = builder.Output("source", sum).Build();
        var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
        {
            ["input value"] = MathBlockType.Scalar()
        };

        foreach (var format in Formats)
        {
            var source = MathBlockFormulaInterchange.Export(program, "source", format);
            var imported = MathBlockFormulaInterchange.Import(
                source,
                format,
                bindings,
                "external result");

            Assert.Equal("external result", imported.OutputName);
            Assert.Equal(
                ["scalar.softplus@1", "scalar.add@1"],
                imported.Operations.Select(operation => operation.Identity), StringComparer.Ordinal);
            Assert.Equal(3, imported.Program.PlanNodes.Count);
            var expected = 2f * MathF.Log(2f);
            var result = imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["input value"] = MathBlockValue.Scalar(0f)
            });
            Assert.Equal(expected, result["external result"].AsScalar(), 5);
        }
    }

    /// <summary>Verifies visible expression import rejects missing bindings unknown symbols and mixed vocabularies.</summary>
    [Fact]
    public void VisibleExpressionImportRejectsMissingBindingsUnknownSymbolsAndMixedVocabularies()
    {
        const string missingBinding =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><ci>x</ci></math>";
        const string unknownSymbol =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><csymbol cd=\"unknown\" cdbase=\"https://example.invalid\">unknown</csymbol><cn>1</cn></apply></math>";
        const string mixedVocabulary =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><OMF xmlns=\"http://www.openmath.org/OpenMath\" hex=\"3FF0000000000000\"/></math>";

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            missingBinding,
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result"));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            unknownSymbol,
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result"));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            mixedVocabulary,
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result"));

        var extensionBuilder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var value = extensionBuilder.Constant(MathBlockValue.Scalar(0f));
        var extension = extensionBuilder.Apply("scalar.softplus", inputs: [value]);
        var extensionProgram = extensionBuilder.Output("result", extension).Build();
        var extensionSource = MathBlockFormulaInterchange.Export(
            extensionProgram,
            "result",
            MathBlockFormulaFormat.ContentMathMl);
        var withoutDictionaryGroup = extensionSource.Replace(
            " cdgroup=\"https://raw.githubusercontent.com/Supprocom/MathBlocks/main/formula/v1/mathblocks_formula_profile1.cdg\"",
            string.Empty,
            StringComparison.Ordinal);
        var importedWithoutGroup = MathBlockFormulaInterchange.Import(
            withoutDictionaryGroup,
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result");
        Assert.Equal(
            MathF.Log(2f),
            importedWithoutGroup.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar(),
            5);

        const string unknownDictionaryGroup =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\" cdgroup=\"https://example.com/unknown.cdg\"><apply><csymbol cd=\"arith1\">plus</csymbol><cn>1</cn><cn>2</cn></apply></math>";
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            unknownDictionaryGroup,
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result"));
    }

    /// <summary>Verifies visible expression import uses the official base for ungrouped mathml symbols.</summary>
    [Fact]
    public void VisibleExpressionImportUsesTheOfficialBaseForUngroupedMathmlSymbols()
    {
        const string source =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><csymbol cd=\"arith1\">plus</csymbol><cn>1</cn><cn>2</cn></apply></math>";

        var imported = MathBlockFormulaInterchange.Import(
            source,
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result");

        Assert.Equal(
            3f,
            imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"]
                .AsScalar());
    }

    /// <summary>Verifies visible expression import rejects foreign dictionary groups without an accepted base.</summary>
    [Fact]
    public void VisibleExpressionImportRejectsForeignDictionaryGroupsWithoutAnAcceptedBase()
    {
        const string foreignGroup = "https://example.invalid/foreign.cdg";
        var openMath =
            $"<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\" cdgroup=\"{foreignGroup}\"><OMA><OMS cd=\"arith1\" name=\"plus\"/><OMI>1</OMI><OMI>2</OMI></OMA></OMOBJ>";
        var mathMl =
            $"<math xmlns=\"http://www.w3.org/1998/Math/MathML\" cdgroup=\"{foreignGroup}\"><apply><csymbol cd=\"arith1\">plus</csymbol><cn>1</cn><cn>2</cn></apply></math>";

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            openMath,
            MathBlockFormulaFormat.OpenMath,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result"));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            mathMl,
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result"));

        var openMathWithBase = openMath.Replace(
            "cd=\"arith1\"",
            "cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\"",
            StringComparison.Ordinal);
        var mathMlWithBase = mathMl.Replace(
            "cd=\"arith1\"",
            "cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\"",
            StringComparison.Ordinal);
        foreach (var item in new[]
                 {
                     (Source: openMathWithBase, Format: MathBlockFormulaFormat.OpenMath),
                     (Source: mathMlWithBase, Format: MathBlockFormulaFormat.ContentMathMl)
                 })
        {
            var imported = MathBlockFormulaInterchange.Import(
                item.Source,
                item.Format,
                new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
                "result");
            Assert.Equal(
                3f,
                imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"]
                    .AsScalar());
        }
    }

    /// <summary>Verifies visible expression import bounds element and nesting amplification.</summary>
    [Theory]
    [InlineData(MathBlockFormulaFormat.OpenMath)]
    [InlineData(MathBlockFormulaFormat.ContentMathMl)]
    public void VisibleExpressionImportBoundsElementAndNestingAmplification(
        MathBlockFormulaFormat format)
    {
        var elementException = Assert.Throws<FormatException>(() =>
            MathBlockFormulaInterchange.Import(
                CreateWideFormula(format),
                format,
                new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
                "result"));
        Assert.StartsWith(
            "The formula expression exceeds the element limit. At line ",
            elementException.Message,
            StringComparison.Ordinal);

        var nestingException = Assert.Throws<FormatException>(() =>
            MathBlockFormulaInterchange.Import(
                CreateDeepFormula(format),
                format,
                new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
                "result"));
        Assert.StartsWith(
            "The formula expression exceeds the nesting limit. At ",
            nestingException.Message,
            StringComparison.Ordinal);
    }

    /// <summary>Verifies official and extension symbols are visible in both vocabularies.</summary>
    [Fact]
    public void OfficialAndExtensionSymbolsAreVisibleInBothVocabularies()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var sum = builder.Apply("scalar.add", inputs: [left, right]);
        var stable = builder.Apply("scalar.softplus", inputs: [sum]);
        var program = builder.Output("result", stable).Build();

        var openMath = MathBlockFormulaInterchange.Export(
            program,
            "result",
            MathBlockFormulaFormat.OpenMath);
        var mathMl = MathBlockFormulaInterchange.Export(
            program,
            "result",
            MathBlockFormulaFormat.ContentMathMl);

        Assert.Contains(
            "cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\" name=\"plus\"",
            openMath,
            StringComparison.Ordinal);
        Assert.Contains(
            "cd=\"mathblocks_formula_operations1\" name=\"op.scalar.softplus.v1\"",
            openMath,
            StringComparison.Ordinal);
        Assert.Contains(
            "<csymbol cd=\"arith1\">plus</csymbol>",
            mathMl,
            StringComparison.Ordinal);
        Assert.Contains(
            "<csymbol cd=\"mathblocks_formula_operations1\">op.scalar.softplus.v1</csymbol>",
            mathMl,
            StringComparison.Ordinal);
        Assert.Contains(
            "cdgroup=\"https://raw.githubusercontent.com/Supprocom/MathBlocks/main/formula/v1/mathblocks_formula_profile1.cdg\"",
            mathMl,
            StringComparison.Ordinal);
    }

    /// <summary>Verifies selected output excludes unreachable nodes and preserves sharing.</summary>
    [Fact]
    public void SelectedOutputExcludesUnreachableNodesAndPreservesSharing()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        _ = builder.Constant(MathBlockValue.Scalar(99f));
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var sum = builder.Apply("scalar.add", inputs: [left, right]);
        var square = builder.Apply("scalar.multiply", inputs: [sum, sum]);
        var program = builder
            .Output("sum", sum)
            .Output("square", square)
            .Build();

        var openMath = MathBlockFormulaInterchange.Export(
            program,
            "square",
            MathBlockFormulaFormat.OpenMath);
        var mathMl = MathBlockFormulaInterchange.Export(
            program,
            "square",
            MathBlockFormulaFormat.ContentMathMl);
        var imported = MathBlockFormulaInterchange.Import(
            mathMl,
            MathBlockFormulaFormat.ContentMathMl);

        Assert.Contains("<OMR href=\"#n2\"></OMR>", openMath, StringComparison.Ordinal);
        Assert.Contains("<share src=\"#n2\"></share>", mathMl, StringComparison.Ordinal);
        Assert.DoesNotContain("4058C00000000000", mathMl, StringComparison.Ordinal);
        Assert.Equal(4, imported.Program.PlanNodes.Count);
        Assert.Equal(["square"], imported.Program.Outputs.Keys, StringComparer.Ordinal);
    }

    /// <summary>Verifies every value kind and binary 64 bits round trip in both formats.</summary>
    [Fact]
    public void EveryValueKindAndBinary64BitsRoundTripInBothFormats()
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

        for (var valueIndex = 0; valueIndex < values.Length; valueIndex++)
        {
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var constant = builder.Constant(values[valueIndex]);
            var program = builder.Output("value", constant).Build();
            foreach (var format in Formats)
            {
                var source = MathBlockFormulaInterchange.Export(program, "value", format);
                var imported = MathBlockFormulaInterchange.Import(source, format);

                Assert.Equal(program.Fingerprint, imported.Program.Fingerprint);
                Assert.Equal(source, MathBlockFormulaInterchange.Normalize(source, format));
            }
        }

        var negativeZeroBuilder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var negativeZero = negativeZeroBuilder.Constant(MathBlockValue.Scalar(-0f, unit));
        var negativeZeroProgram = negativeZeroBuilder.Output("value", negativeZero).Build();
        var mathMl = MathBlockFormulaInterchange.Export(
            negativeZeroProgram,
            "value",
            MathBlockFormulaFormat.ContentMathMl);
        Assert.Contains(
            "<cn id=\"n0\" type=\"hexdouble\">8000000000000000</cn>",
            mathMl,
            StringComparison.Ordinal);
    }

    /// <summary>Verifies utf 8 buffer stream and async apis return the canonical document async.</summary>
    [Fact]
    public async Task UTF8BufferStreamAndAsyncAPIsReturnTheCanonicalDocumentAsync()
    {
        var program = CreateSampleProgram();
        foreach (var format in Formats)
        {
            var source = MathBlockFormulaInterchange.Export(program, "square", format);
            var expected = Encoding.UTF8.GetBytes(source);
            Assert.Equal(expected, MathBlockFormulaInterchange.ExportUtf8(program, "square", format));
            Assert.Equal(expected.Length, MathBlockFormulaInterchange.GetUtf8ByteCount(
                program,
                "square",
                format));

            var destination = new byte[expected.Length];
            Assert.True(MathBlockFormulaInterchange.TryWriteUtf8(
                program,
                "square",
                format,
                destination,
                out var written));
            Assert.Equal(expected.Length, written);
            Assert.Equal(expected, destination);

            var segmented = new ReadOnlySequence<byte>(expected);
            Assert.Equal(
                program.Fingerprint,
                MathBlockFormulaInterchange.ImportUtf8(segmented, format).Program.Fingerprint);
            Assert.True(MathBlockFormulaInterchange.TryImport(source, format).Succeeded);
            Assert.True(MathBlockFormulaInterchange.TryImportUtf8(expected, format).Succeeded);
            Assert.True(MathBlockFormulaInterchange.Validate(source, format).IsValid);
            Assert.True(MathBlockFormulaInterchange.ValidateUtf8(expected, format).IsValid);
            Assert.True(MathBlockFormulaInterchange.ValidateProgram(
                program,
                "square",
                format).IsValid);
            Assert.Equal(expected, MathBlockFormulaInterchange.NormalizeUtf8(expected, format));

            using var reader = new StringReader(source);
            Assert.Equal(
                program.Fingerprint,
                MathBlockFormulaInterchange.Read(reader, format).Program.Fingerprint);
            using var asyncReader = new StringReader(source);
            Assert.Equal(
                program.Fingerprint,
                (await MathBlockFormulaInterchange.ReadAsync(asyncReader, format))
                    .Program.Fingerprint);
            using var input = new MemoryStream(expected, false);
            Assert.Equal(
                program.Fingerprint,
                MathBlockFormulaInterchange.ReadUtf8(input, format).Program.Fingerprint);
            await using var asyncInput = new MemoryStream(expected, false);
            Assert.Equal(
                program.Fingerprint,
                (await MathBlockFormulaInterchange.ReadUtf8Async(asyncInput, format))
                    .Program.Fingerprint);

            await using var stream = new MemoryStream();
            await MathBlockFormulaInterchange.WriteUtf8Async(
                program,
                "square",
                format,
                stream);
            Assert.Equal(expected, stream.ToArray());
        }
    }

    /// <summary>Verifies import rejects visible annotation disagreement and dtds.</summary>
    [Fact]
    public void ImportRejectsVisibleAnnotationDisagreementAndDTDs()
    {
        var program = CreateSampleProgram();
        foreach (var format in Formats)
        {
            var source = MathBlockFormulaInterchange.Export(program, "square", format);
            var visibleTamper = format == MathBlockFormulaFormat.OpenMath
                ? ReplaceFirst(source, "name=\"plus\"", "name=\"times\"")
                : ReplaceFirst(source, ">plus</csymbol>", ">times</csymbol>");

            Assert.Throws<FormatException>(() =>
                MathBlockFormulaInterchange.Import(visibleTamper, format));
            var attempt = MathBlockFormulaInterchange.TryImport(visibleTamper, format);
            Assert.False(attempt.Succeeded);
            Assert.Equal(
                MathBlockFormulaDiagnosticCode.VisibleExpressionMismatch,
                attempt.Diagnostic?.Code);
            Assert.Throws<FormatException>(() =>
                MathBlockFormulaInterchange.Import(
                    string.Concat("<!DOCTYPE test [<!ENTITY x SYSTEM \"file:///not-read\">]>", source),
                    format));
        }
    }

    /// <summary>Verifies export rejects custom operations even when the identity is copied.</summary>
    [Fact]
    public void ExportRejectsCustomOperationsEvenWhenTheIdentityIsCopied()
    {
        var operation = new MathBlockOperation(
            "scalar.add",
            1,
            2,
            types => types[0],
            inputs => inputs[0],
            [new MathBlockRegressionCase(
                "copied",
                [MathBlockValue.Scalar(1f), MathBlockValue.Scalar(2f)],
                MathBlockValue.Scalar(1f))],
            new MathBlockPerformanceCase([MathBlockValue.Scalar(1f), MathBlockValue.Scalar(2f)]));
        var registry = new MathBlockRegistry([operation]);
        var builder = new MathBlockProgramBuilder(registry);
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var result = builder.Apply("scalar.add", inputs: [left, right]);
        var program = builder.Output("result", result).Build();

        Assert.Throws<InvalidOperationException>(() =>
            MathBlockFormulaInterchange.Export(
                program,
                "result",
                MathBlockFormulaFormat.OpenMath));
        var validation = MathBlockFormulaInterchange.ValidateProgram(
            program,
            "result",
            MathBlockFormulaFormat.OpenMath);
        Assert.False(validation.IsValid);
        Assert.Equal(
            MathBlockFormulaDiagnosticCode.OperationOutsideProfile,
            validation.Diagnostic?.Code);
    }

    private static MathBlockProgram CreateSampleProgram()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var sum = builder.Apply("scalar.add", inputs: [left, right]);
        var square = builder.Apply("scalar.multiply", inputs: [sum, sum]);
        return builder.Output("square", square).Build();
    }

    private static string CreateWideFormula(MathBlockFormulaFormat format)
    {
        var result = new StringBuilder();
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            result.Append("<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\"><OMA><OMS cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\" name=\"plus\"/>");
            for (var index = 0; index < MathBlockFormulaInterchange.MaximumExpressionElements;
                 index++)
            {
                result.Append("<OMI>1</OMI>");
            }
            return result.Append("</OMA></OMOBJ>").ToString();
        }

        result.Append("<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/>");
        for (var index = 0; index < MathBlockFormulaInterchange.MaximumExpressionElements;
             index++)
        {
            result.Append("<cn>1</cn>");
        }
        return result.Append("</apply></math>").ToString();
    }

    private static string CreateDeepFormula(MathBlockFormulaFormat format)
    {
        var result = new StringBuilder();
        var levels = MathBlockFormulaInterchange.MaximumExpressionDepth + 2;
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            result.Append("<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\">");
            for (var index = 0; index < levels; index++)
            {
                result.Append("<OMA><OMS cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\" name=\"plus\"/>");
            }
            result.Append("<OMI>1</OMI>");
            for (var index = 0; index < levels; index++)
                result.Append("<OMI>1</OMI></OMA>");
            return result.Append("</OMOBJ>").ToString();
        }

        result.Append("<math xmlns=\"http://www.w3.org/1998/Math/MathML\">");
        for (var index = 0; index < levels; index++)
            result.Append("<apply><plus/>");
        result.Append("<cn>1</cn>");
        for (var index = 0; index < levels; index++)
            result.Append("<cn>1</cn></apply>");
        return result.Append("</math>").ToString();
    }

    private static string ReplaceFirst(string source, string oldValue, string newValue)
    {
        var index = source.IndexOf(oldValue, StringComparison.Ordinal);
        Assert.True(index >= 0);
        return string.Concat(source.AsSpan(0, index), newValue, source.AsSpan(index + oldValue.Length));
    }
}
