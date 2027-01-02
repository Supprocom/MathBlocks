namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains robustness regression tests for OpenMath and formula exchange.</summary>
public sealed class MathBlockOpenMathRobustnessTests
{
    /// <summary>Verifies every character truncation fails safely.</summary>
    [Fact]
    public void EveryCharacterTruncationFailsSafely()
    {
        var text = MathBlockFormulaInterchange.Export(CreateSampleProgram("left-α"), MathBlockFormulaFormat.OpenMath);

        for (var length = 0; length < text.Length; length++)
        {
            Assert.False(MathBlockFormulaInterchange.TryImport(text[..length], out var program, out var diagnostic));
            Assert.Null(program);
            Assert.NotNull(diagnostic);
        }

        Assert.True(MathBlockFormulaInterchange.TryImport(text, out var valid, out var validDiagnostic));
        Assert.Null(validDiagnostic);
        Assert.NotNull(valid);
    }

    /// <summary>Verifies a unit exponent that leaves the int32 range in an operation is a format error.</summary>
    [Fact]
    public void UnitExponentOverflowInAnOperationIsAFormatError()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Scalar(new MathBlockUnit(new MathRational(2_000_000_000), default, default, default)));
        var y = builder.Input("y", MathBlockType.Scalar(new MathBlockUnit(new MathRational(-999_999_999), default, default, default)));
        var product = builder.Apply("scalar.multiply", inputs: [x, y]);
        var text = MathBlockFormulaInterchange.Export(builder.Output("result", product).Build(), MathBlockFormulaFormat.OpenMath);
        Assert.True(MathBlockFormulaInterchange.TryImport(text, out _, out _));
        var overflowing = text.Replace("-999999999", "999999999", StringComparison.Ordinal);

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(overflowing));
        Assert.False(MathBlockFormulaInterchange.TryImport(overflowing, out _, out _));
    }

    /// <summary>Verifies the value-element limit counts the vertices of a graph as well as its edges.</summary>
    [Fact]
    public void ValueElementLimitCountsTheVerticesOfAGraph()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var graph = builder.Constant(MathBlockValue.Graph(new MathBlockGraph(3, [new(0, 1, 1f), new(1, 2, 1f)])));
        var text = MathBlockFormulaInterchange.Export(builder.Output("result", graph).Build(), MathBlockFormulaFormat.OpenMath);

        Assert.True(MathBlockFormulaInterchange.TryImport(text, out _, out _, new MathBlockFormulaInterchangeOptions { MaximumValueElements = 5 }));
        Assert.False(MathBlockFormulaInterchange.TryImport(text, out _, out var diagnostic, new MathBlockFormulaInterchangeOptions { MaximumValueElements = 4 }));
        Assert.Equal(MathBlockFormulaDiagnosticCode.InvalidProgram, diagnostic.Code);
    }

    /// <summary>Verifies resource limits accept exact counts and reject one unit lower.</summary>
    [Fact]
    public void ResourceLimitsAcceptExactCountsAndRejectOneLess()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var a = builder.Input("a", MathBlockType.Scalar());
        var b = builder.Constant(MathBlockValue.Vector([1f, 2f, 3f]));
        var c = builder.Apply("scalar.negate", inputs: [a]);
        var program = builder.Output("neg", c).Output("vec", b).Build();
        var text = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);

        Assert.True(MathBlockFormulaInterchange.TryImport(text, out _, out _, new MathBlockFormulaInterchangeOptions
        {
            MaximumDocumentCharacters = text.Length,
            MaximumNodes = 3,
            MaximumOutputs = 2,
            MaximumValueElements = 3
        }));
        Assert.False(MathBlockFormulaInterchange.TryImport(text, out _, out _, new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = text.Length - 1 }));
        Assert.False(MathBlockFormulaInterchange.TryImport(text, out _, out _, new MathBlockFormulaInterchangeOptions { MaximumNodes = 2 }));
        Assert.False(MathBlockFormulaInterchange.TryImport(text, out _, out _, new MathBlockFormulaInterchangeOptions { MaximumOutputs = 1 }));
        Assert.False(MathBlockFormulaInterchange.TryImport(text, out _, out _, new MathBlockFormulaInterchangeOptions { MaximumValueElements = 2 }));
    }

    /// <summary>Verifies deep and deterministically mutated xml fails without implementation errors.</summary>
    [Fact]
    public void DeepAndDeterministicallyMutatedXMLFailsWithoutImplementationErrors()
    {
        var canonical = MathBlockFormulaInterchange.Export(CreateSampleProgram("left"), MathBlockFormulaFormat.OpenMath);
        var random = new Random(401);
        const string replacements = "<>/=!?x09 \t\n";
        for (var iteration = 0; iteration < 1_000; iteration++)
        {
            var characters = canonical.ToCharArray();
            var index = random.Next(characters.Length);
            characters[index] = replacements[random.Next(replacements.Length)];
            var succeeded = MathBlockFormulaInterchange.TryImport(new string(characters), out var program, out var diagnostic);
            Assert.Equal(succeeded, program is not null);
            Assert.Equal(succeeded, diagnostic is null);
        }

        var rootStart = canonical[..(canonical.IndexOf('>', StringComparison.Ordinal) + 1)];
        var deep = string.Concat(
            rootStart,
            string.Concat(Enumerable.Repeat("<OMA>", 4_096)),
            string.Concat(Enumerable.Repeat("</OMA>", 4_096)),
            "</OMOBJ>");
        Assert.False(MathBlockFormulaInterchange.TryImport(
            deep,
            out var deepProgram,
            out var deepDiagnostic,
            new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = deep.Length }));
        Assert.Null(deepProgram);
        Assert.NotNull(deepDiagnostic);
    }

    /// <summary>Verifies concurrent calls share no mutable notation state.</summary>
    [Fact]
    public async Task ConcurrentCallsShareNoMutableNotationStateAsync()
    {
        var program = CreateSampleProgram("left-α");
        var text = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
        var mathMl = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.ContentMathMl, "sum");

        await Task.WhenAll(Enumerable.Range(0, 64).Select(_ => Task.Run(() =>
        {
            Assert.Equal(text, MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath));
            Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(text).Fingerprint);
            Assert.Equal(mathMl, MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.ContentMathMl, "sum"));
            Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(mathMl).Fingerprint);
        })));
    }

    private static MathBlockProgram CreateSampleProgram(string inputName)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input(inputName, MathBlockType.Scalar());
        var right = builder.Constant(MathBlockValue.Scalar(2f));
        var sum = builder.Apply("scalar.add", inputs: [left, right]);
        return builder.Output("sum", sum).Build();
    }
}
