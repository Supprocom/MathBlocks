using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for Math Block Formula Interchange Tests.</summary>
public sealed class MathBlockFormulaInterchangeTests
{
    private static readonly MathBlockFormulaFormat[] Formats =
    [
        MathBlockFormulaFormat.OpenMath,
        MathBlockFormulaFormat.ContentMathMl
    ];

    /// <summary>Verifies every operation round trips through every supported format.</summary>
    [Fact]
    public void EveryOperationRoundTripsThroughEverySupportedFormat()
    {
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            var regression = operation.RegressionCases[0];
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var inputs = new int[regression.Inputs.Count];
            for (var index = 0; index < inputs.Length; index++)
                inputs[index] = builder.Constant(regression.Inputs[index]);
            var result = builder.Apply(operation.Identifier, operation.Version, inputs);
            var program = builder.Output("result", result).Build();
            var visibleOptions = new MathBlockFormulaInterchangeOptions
            {
                InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
                OutputName = "result"
            };

            foreach (var format in Formats)
            {
                var source = MathBlockFormulaInterchange.Export(program, format, "result");
                var imported = MathBlockFormulaInterchange.Import(source);
                var visibleImported = MathBlockFormulaInterchange.Import(source, visibleOptions);

                Assert.Equal(program.Fingerprint, imported.Fingerprint);
                Assert.Equal(program.Fingerprint, visibleImported.Fingerprint);
                Assert.Equal(
                    source,
                    MathBlockFormulaInterchange.Export(
                        imported,
                        format,
                        "result"));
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
        var options = new MathBlockFormulaInterchangeOptions
        {
            InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            OutputName = "result"
        };
        string Formula(string bits) => $"<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\"><OMF hex=\"{bits}\"/></OMOBJ>";

        _ = MathBlockFormulaInterchange.Import(Formula("3FF0000000000000"), options);
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(Formula(hexadecimal), options));
    }

    /// <summary>Verifies visible expression import accepts standard external formulas.</summary>
    [Fact]
    public void VisibleExpressionImportAcceptsStandardExternalFormulas()
    {
        const string mathMl =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/><ci>x</ci><cn type=\"real\">2</cn></apply></math>";
        const string openMath =
            "<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\"><OMA><OMS cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\" name=\"plus\"/><OMV name=\"x\"/><OMF dec=\"2.0\"/></OMA></OMOBJ>";
        var options = new MathBlockFormulaInterchangeOptions
        {
            InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
            {
                ["x"] = MathBlockType.Scalar()
            },
            OutputName = "result"
        };

        var fromMathMl = MathBlockFormulaInterchange.Import(mathMl, options);
        var fromOpenMath = MathBlockFormulaInterchange.Import(openMath, options);

        foreach (var imported in new[] { fromMathMl, fromOpenMath })
        {
            var result = imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["x"] = MathBlockValue.Scalar(3f)
            });
            Assert.Equal(5f, result["result"].AsScalar());
            Assert.Equal(
                "scalar.add@1",
                Assert.Single(imported.PlanNodes.Where(node => node.Kind == MathBlockProgramNodeKind.Operation)).OperationIdentity);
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
            new MathBlockFormulaInterchangeOptions
            {
                InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
                {
                    ["x"] = MathBlockType.Scalar()
                },
                OutputName = "result"
            });

        Assert.Equal(
            ["scalar.add@1", "scalar.add@1"],
            imported.PlanNodes
                .Where(node => node.Kind == MathBlockProgramNodeKind.Operation)
                .Select(node => node.OperationIdentity),
            StringComparer.Ordinal);
        var result = imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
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
        var options = new MathBlockFormulaInterchangeOptions
        {
            InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal)
            {
                ["input value"] = MathBlockType.Scalar()
            },
            OutputName = "external result"
        };

        foreach (var format in Formats)
        {
            var source = MathBlockFormulaInterchange.Export(program, format, "source");
            var imported = MathBlockFormulaInterchange.Import(source, options);

            Assert.Equal(["external result"], imported.Outputs.Keys, StringComparer.Ordinal);
            Assert.Equal(
                ["scalar.softplus@1", "scalar.add@1"],
                imported.PlanNodes
                    .Where(node => node.Kind == MathBlockProgramNodeKind.Operation)
                    .Select(node => node.OperationIdentity),
                StringComparer.Ordinal);
            Assert.Equal(3, imported.PlanNodes.Count);
            var expected = 2f * MathF.Log(2f);
            var result = imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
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
        var emptyVisible = new MathBlockFormulaInterchangeOptions
        {
            InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            OutputName = "result"
        };

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(missingBinding, emptyVisible));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(unknownSymbol, emptyVisible));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(mixedVocabulary, emptyVisible));

        var extensionBuilder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var value = extensionBuilder.Constant(MathBlockValue.Scalar(0f));
        var extension = extensionBuilder.Apply("scalar.softplus", inputs: [value]);
        var extensionProgram = extensionBuilder.Output("result", extension).Build();
        var extensionSource = MathBlockFormulaInterchange.Export(
            extensionProgram,
            MathBlockFormulaFormat.ContentMathMl,
            "result");
        var withoutDictionaryGroup = extensionSource.Replace(
            " cdgroup=\"https://raw.githubusercontent.com/Supprocom/MathBlocks/main/formula/v1/mathblocks_formula_profile1.cdg\"",
            string.Empty,
            StringComparison.Ordinal);
        var importedWithoutGroup = MathBlockFormulaInterchange.Import(withoutDictionaryGroup, emptyVisible);
        Assert.Equal(
            MathF.Log(2f),
            importedWithoutGroup.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar(),
            5);

        const string unknownDictionaryGroup =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\" cdgroup=\"https://example.com/unknown.cdg\"><apply><csymbol cd=\"arith1\">plus</csymbol><cn>1</cn><cn>2</cn></apply></math>";
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(unknownDictionaryGroup, emptyVisible));
    }

    /// <summary>Verifies visible expression import uses the official base for ungrouped mathml symbols.</summary>
    [Fact]
    public void VisibleExpressionImportUsesTheOfficialBaseForUngroupedMathmlSymbols()
    {
        const string source =
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><csymbol cd=\"arith1\">plus</csymbol><cn>1</cn><cn>2</cn></apply></math>";

        var imported = MathBlockFormulaInterchange.Import(source);

        Assert.Equal(
            3f,
            imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"]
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
        var emptyVisible = new MathBlockFormulaInterchangeOptions
        {
            InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            OutputName = "result"
        };

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(openMath, emptyVisible));
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(mathMl, emptyVisible));

        var openMathWithBase = openMath.Replace(
            "cd=\"arith1\"",
            "cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\"",
            StringComparison.Ordinal);
        var mathMlWithBase = mathMl.Replace(
            "cd=\"arith1\"",
            "cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\"",
            StringComparison.Ordinal);
        foreach (var source in new[] { openMathWithBase, mathMlWithBase })
        {
            var imported = MathBlockFormulaInterchange.Import(source, emptyVisible);
            Assert.Equal(
                3f,
                imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"]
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
        var emptyVisible = new MathBlockFormulaInterchangeOptions
        {
            InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            OutputName = "result"
        };
        var elementException = Assert.Throws<FormatException>(() =>
            MathBlockFormulaInterchange.Import(CreateWideFormula(format), emptyVisible));
        Assert.StartsWith(
            "The formula expression exceeds the element limit. At line ",
            elementException.Message,
            StringComparison.Ordinal);

        var nestingException = Assert.Throws<FormatException>(() =>
            MathBlockFormulaInterchange.Import(CreateDeepFormula(format), emptyVisible));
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
            MathBlockFormulaFormat.OpenMath,
            "result");
        var mathMl = MathBlockFormulaInterchange.Export(
            program,
            MathBlockFormulaFormat.ContentMathMl,
            "result");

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
            MathBlockFormulaFormat.OpenMath,
            "square");
        var mathMl = MathBlockFormulaInterchange.Export(
            program,
            MathBlockFormulaFormat.ContentMathMl,
            "square");
        var imported = MathBlockFormulaInterchange.Import(mathMl);

        Assert.Contains("<OMR href=\"#n2\"></OMR>", openMath, StringComparison.Ordinal);
        Assert.Contains("<share src=\"#n2\"></share>", mathMl, StringComparison.Ordinal);
        Assert.DoesNotContain("4058C00000000000", mathMl, StringComparison.Ordinal);
        Assert.Equal(4, imported.PlanNodes.Count);
        Assert.Equal(["square"], imported.Outputs.Keys, StringComparer.Ordinal);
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
                var source = MathBlockFormulaInterchange.Export(program, format, "value");
                var imported = MathBlockFormulaInterchange.Import(source);

                Assert.Equal(program.Fingerprint, imported.Fingerprint);
                Assert.Equal(source, MathBlockFormulaInterchange.Export(imported, format, "value"));
            }
        }

        var negativeZeroBuilder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var negativeZero = negativeZeroBuilder.Constant(MathBlockValue.Scalar(-0f, unit));
        var negativeZeroProgram = negativeZeroBuilder.Output("value", negativeZero).Build();
        var mathMl = MathBlockFormulaInterchange.Export(
            negativeZeroProgram,
            MathBlockFormulaFormat.ContentMathMl);
        Assert.Contains(
            "<cn id=\"n0\" type=\"hexdouble\">8000000000000000</cn>",
            mathMl,
            StringComparison.Ordinal);
    }

    /// <summary>Verifies import rejects visible annotation disagreement and dtds.</summary>
    [Fact]
    public void ImportRejectsVisibleAnnotationDisagreementAndDTDs()
    {
        var program = CreateSampleProgram();
        foreach (var format in Formats)
        {
            var source = MathBlockFormulaInterchange.Export(program, format, "square");
            var visibleTamper = format == MathBlockFormulaFormat.OpenMath
                ? ReplaceFirst(source, "name=\"plus\"", "name=\"times\"")
                : ReplaceFirst(source, ">plus</csymbol>", ">times</csymbol>");

            Assert.Throws<FormatException>(() =>
                MathBlockFormulaInterchange.Import(visibleTamper));
            Assert.False(MathBlockFormulaInterchange.TryImport(visibleTamper, out var failed, out var diagnostic));
            Assert.Null(failed);
            Assert.Equal(
                MathBlockFormulaDiagnosticCode.VisibleExpressionMismatch,
                diagnostic.Code);
            Assert.Throws<FormatException>(() =>
                MathBlockFormulaInterchange.Import(
                    string.Concat("<!DOCTYPE test [<!ENTITY x SYSTEM \"file:///not-read\">]>", source)));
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
                MathBlockFormulaFormat.OpenMath,
                "result"));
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
        var maximumElements = MathBlockFormulaInterchangeOptions.Default.MaximumExpressionElements;
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            result.Append("<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\"><OMA><OMS cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\" name=\"plus\"/>");
            for (var index = 0; index < maximumElements; index++)
                result.Append("<OMI>1</OMI>");
            return result.Append("</OMA></OMOBJ>").ToString();
        }

        result.Append("<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/>");
        for (var index = 0; index < maximumElements; index++)
            result.Append("<cn>1</cn>");
        return result.Append("</apply></math>").ToString();
    }

    private static string CreateDeepFormula(MathBlockFormulaFormat format)
    {
        var result = new StringBuilder();
        var levels = MathBlockFormulaInterchangeOptions.Default.MaximumExpressionDepth + 2;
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
